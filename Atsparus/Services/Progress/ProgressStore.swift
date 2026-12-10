import FirebaseFirestore
import Foundation
import Network
import Observation

@MainActor
@Observable
final class ProgressStore {
    static let practiceStoryGoal = 10

    private var record: ProgressRecord
    private(set) var errorMessage: String?
    private(set) var isSignedIn = false
    private(set) var hasNetworkConnection = true
    private var hasServerSnapshot = false
    private var hasFirestorePendingWrites = false

    var completedIDs: Set<Int> { record.curriculumIDs }
    var completedPracticeStories: Int { record.completedPracticeStories }
    var pendingCount: Int { record.pending.count }

    var syncStatus: ProgressSyncStatus {
        if !isSignedIn { return .localOnly }
        if errorMessage != nil { return .failed }
        if !hasNetworkConnection { return .offline }
        if pendingCount > 0 || hasFirestorePendingWrites { return .syncing }
        return hasServerSnapshot ? .synced : .connecting
    }

    @ObservationIgnored private var userID: String?
    @ObservationIgnored private var sessionID = UUID()
    @ObservationIgnored private var listener: ListenerRegistration?
    @ObservationIgnored private var listenerID = UUID()
    @ObservationIgnored private var inFlight: Set<ProgressCompletion> = []
    @ObservationIgnored private let cache: LocalProgressCache
    @ObservationIgnored private let networkMonitor = NWPathMonitor()

    init(defaults: UserDefaults = .standard) {
        let cache = LocalProgressCache(defaults: defaults)
        self.cache = cache
        record = cache.load(for: nil)

        networkMonitor.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            Task { @MainActor [weak self] in
                guard let self else { return }
                let reconnected = !self.hasNetworkConnection && connected
                self.hasNetworkConnection = connected
                if reconnected { self.retrySync() }
            }
        }
        networkMonitor.start(queue: DispatchQueue(label: "lt.atsparus.progress.network"))
    }

    deinit {
        listener?.remove()
        networkMonitor.cancel()
    }

    func start(for userID: String?) {
        guard self.userID != userID else { return }
        listener?.remove()
        listener = nil
        sessionID = UUID()
        inFlight = []
        self.userID = userID
        isSignedIn = userID != nil
        errorMessage = nil
        hasServerSnapshot = false
        hasFirestorePendingWrites = false
        record = userID.map { cache.claimGuestProgress(for: $0) } ?? cache.load(for: nil)
        guard userID != nil else { return }
        attachListener()
        uploadPendingCompletions()
    }

    func removeLocalAccount(_ userID: String) {
        if self.userID == userID { start(for: nil) }
        cache.remove(for: userID)
    }

    func retrySync() {
        guard isSignedIn else { return }
        errorMessage = nil
        // Terminal listener errors (for example, permissions) require a new listener.
        attachListener()
        uploadPendingCompletions()
    }

    private func attachListener() {
        guard let userID else { return }
        listener?.remove()
        hasServerSnapshot = false
        let currentSession = sessionID
        listenerID = UUID()
        let currentListener = listenerID
        listener = completions(for: userID)
            .addSnapshotListener(includeMetadataChanges: true) { [weak self] snapshot, error in
                let failed = error != nil
                let receivedSnapshot = snapshot != nil
                let fromCache = snapshot?.metadata.isFromCache ?? true
                let hasPendingWrites = snapshot?.metadata.hasPendingWrites ?? false
                let remote = Set(snapshot?.documents.compactMap { document -> ProgressCompletion? in
                    guard document.data()["completed"] as? Bool == true else { return nil }
                    return ProgressCompletion(documentID: document.documentID)
                } ?? [])
                let unconfirmed = Set(snapshot?.documents.compactMap { document -> ProgressCompletion? in
                    guard document.metadata.hasPendingWrites,
                          document.data()["completed"] as? Bool == true else { return nil }
                    return ProgressCompletion(documentID: document.documentID)
                } ?? [])
                let confirmed = Set(snapshot?.documents.compactMap { document -> ProgressCompletion? in
                    guard !fromCache,
                          !document.metadata.hasPendingWrites,
                          document.data()["completed"] as? Bool == true else { return nil }
                    return ProgressCompletion(documentID: document.documentID)
                } ?? [])

                Task { @MainActor [weak self] in
                    guard let self, self.sessionID == currentSession,
                          self.listenerID == currentListener else { return }
                    if failed {
                        self.errorMessage = "Progresas išsaugotas įrenginyje, bet nepavyko jo sinchronizuoti. Bandyk dar kartą."
                        return
                    }
                    guard receivedSnapshot else { return }
                    let previousPending = self.record.pending
                    self.record.merge(
                        remote: remote,
                        confirmed: confirmed,
                        unconfirmed: unconfirmed
                    )
                    self.cache.save(self.record, for: userID)
                    self.hasServerSnapshot = !fromCache
                    self.hasFirestorePendingWrites = hasPendingWrites
                    if !self.record.pending.subtracting(previousPending).isEmpty {
                        self.uploadPendingCompletions()
                    }
                }
            }
    }

    private func uploadPendingCompletions() {
        guard let userID else { return }
        let currentSession = sessionID
        for id in record.pending.subtracting(inFlight) {
            inFlight.insert(id)
            // Firestore persists these writes and automatically retries while offline.
            completions(for: userID).document(id.documentID)
                .setData(["completed": true], merge: true) { [weak self] error in
                    let failed = error != nil
                    Task { @MainActor [weak self] in
                        guard let self, self.sessionID == currentSession else { return }
                        self.inFlight.remove(id)
                        if failed {
                            self.errorMessage = "Progresas išsaugotas įrenginyje, bet nepavyko jo sinchronizuoti. Bandyk dar kartą."
                        } else {
                            // The completion callback runs after the backend accepts the write.
                            self.record.confirm(id)
                            self.cache.save(self.record, for: userID)
                        }
                    }
                }
        }
    }

    private func completions(for userID: String) -> CollectionReference {
        Firestore.firestore().collection("users").document(userID).collection("completions")
    }

    func complete(_ sectionID: Int) {
        guard !completedIDs.contains(sectionID),
              let course = Lessons.course(containing: sectionID),
              isNodeUnlocked(course.id),
              course.isUnlocked(sectionID, completedIDs: completedIDs) else { return }
        saveCompletion(.curriculum(sectionID))
    }

    func completeStory(_ storyID: Int) {
        guard SampleStories.story(for: storyID) != nil,
              isNodeUnlocked(storyID),
              !completedIDs.contains(storyID) else { return }
        saveCompletion(.curriculum(storyID))
    }

    func completePracticeStory(runID: UUID) {
        guard completedPracticeStories < Self.practiceStoryGoal else { return }
        saveCompletion(.practice(runID))
    }

    private func saveCompletion(_ completion: ProgressCompletion) {
        guard !record.completed.contains(completion) else { return }
        record.complete(completion, requiresSync: isSignedIn)
        // Persist locally before submitting any network work or unlocking the next lesson.
        cache.save(record, for: userID)
        uploadPendingCompletions()
    }

    func applying(to lesson: Lesson) -> Lesson {
        var result = lesson
        result.isLocked = !isNodeUnlocked(lesson.id)
        result.progress = lesson.kind == .story
            ? (completedIDs.contains(lesson.id) ? 1 : 0)
            : (Lessons.course(for: lesson.id)?.progress(in: completedIDs) ?? 0)
        return result
    }

    func isNodeUnlocked(_ nodeID: Int) -> Bool {
        let nodes = Curriculum.units.flatMap(\.lessons)
        guard let index = nodes.firstIndex(where: { $0.id == nodeID }) else { return false }
        if let course = Lessons.course(for: nodeID),
           course.progress(in: completedIDs) == 1 { return true }
        // Stories remain optional; completed lesson circles open their review.
        return nodes[..<index].filter { $0.kind == .lesson }.allSatisfy { node in
            Lessons.course(for: node.id)?.progress(in: completedIDs) == 1
        }
    }
}
