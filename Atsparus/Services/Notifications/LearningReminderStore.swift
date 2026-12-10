import FirebaseFirestore
import Foundation
import Observation

@MainActor
@Observable
final class LearningReminderStore {
    private(set) var isEnabled = false
    private(set) var authorization: LearningReminderScheduler.Authorization = .unknown
    private(set) var schedulingError: String?
    private(set) var syncFailed = false

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private var started = false
    @ObservationIgnored private var userID: String?
    @ObservationIgnored private var listener: ListenerRegistration?
    @ObservationIgnored private var listenerID = UUID()
    @ObservationIgnored private var uploadID: UUID?
    @ObservationIgnored private var scheduleTask: Task<Void, Never>?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    deinit {
        listener?.remove()
        scheduleTask?.cancel()
    }

    func start(for userID: String?) {
        guard !started || self.userID != userID else { return }
        started = true
        listener?.remove()
        listener = nil
        listenerID = UUID()
        uploadID = nil
        self.userID = userID
        isEnabled = defaults.bool(forKey: preferenceKey)
        syncFailed = false
        refreshSchedule()
        retrySync()
    }

    func removeLocalAccount(_ userID: String) {
        if self.userID == userID { start(for: nil) }
        let key = preferenceKey(for: userID)
        defaults.removeObject(forKey: key)
        defaults.removeObject(forKey: key + ".pending")
    }

    func setEnabled(_ enabled: Bool) {
        guard started, enabled != isEnabled else { return }
        isEnabled = enabled
        defaults.set(enabled, forKey: preferenceKey)
        if userID != nil {
            defaults.set(true, forKey: pendingKey)
            uploadPreference()
        }
        refreshSchedule(askPermission: enabled)
    }

    func requestPermission() {
        refreshSchedule(askPermission: true)
    }

    func refreshSchedule(askPermission: Bool = false) {
        guard started else { return }
        let previous = scheduleTask
        previous?.cancel()
        scheduleTask = Task { [weak self] in
            // Finish any in-flight add before a newer task can clear or replace requests.
            await previous?.value
            guard let self, !Task.isCancelled else { return }
            self.schedulingError = nil

            if !self.isEnabled { LearningReminderScheduler.cancel() }
            var authorization = await LearningReminderScheduler.authorization()
            guard !Task.isCancelled else { return }
            if askPermission, self.isEnabled, authorization == .notDetermined {
                do {
                    try await LearningReminderScheduler.requestAuthorization()
                } catch {
                    guard !Task.isCancelled else { return }
                    self.schedulingError = "Nepavyko paprašyti leidimo siųsti pranešimus."
                }
                authorization = await LearningReminderScheduler.authorization()
            }
            guard !Task.isCancelled else { return }
            self.authorization = authorization
            guard self.isEnabled, authorization == .allowed else {
                LearningReminderScheduler.cancel()
                return
            }

            do {
                try await LearningReminderScheduler.schedule()
            } catch {
                guard !Task.isCancelled else { return }
                LearningReminderScheduler.cancel()
                self.schedulingError = "Nepavyko nustatyti priminimų. Bandyk dar kartą."
            }
        }
    }

    func retrySync() {
        guard let userID else { return }
        if listener == nil { listen(for: userID) }
        if uploadID == nil, defaults.bool(forKey: pendingKey) { uploadPreference() }
    }

    private var preferenceKey: String { preferenceKey(for: userID) }

    private func preferenceKey(for userID: String?) -> String {
        "learningReminder.enabled." + (userID.map { "user.\($0)" } ?? "guest")
    }

    private var pendingKey: String { preferenceKey + ".pending" }

    private func document(for userID: String) -> DocumentReference {
        Firestore.firestore().collection("users").document(userID)
            .collection("preferences").document("learningReminder")
    }

    private func listen(for userID: String) {
        listener?.remove()
        let id = UUID()
        listenerID = id
        listener = document(for: userID).addSnapshotListener(includeMetadataChanges: true) { [weak self] snapshot, error in
            let failed = error != nil
            let confirmed = snapshot.map { !$0.metadata.isFromCache && !$0.metadata.hasPendingWrites } ?? false
            let enabled = snapshot?.data()?["enabled"] as? Bool ?? false
            Task { @MainActor [weak self] in
                guard let self, self.listenerID == id else { return }
                if failed {
                    self.listener?.remove()
                    self.listener = nil
                    self.syncFailed = true
                    return
                }

                // A cached or stale value must never undo an unsent opt-out.
                guard confirmed, !self.defaults.bool(forKey: self.pendingKey) else { return }
                self.syncFailed = false
                self.defaults.set(enabled, forKey: self.preferenceKey)
                if self.isEnabled != enabled {
                    self.isEnabled = enabled
                    self.refreshSchedule()
                }
            }
        }
    }

    private func uploadPreference() {
        guard let userID else { return }
        let id = UUID()
        uploadID = id
        document(for: userID).setData(["enabled": isEnabled]) { [weak self] error in
            let failed = error != nil
            Task { @MainActor [weak self] in
                guard let self, self.uploadID == id else { return }
                self.uploadID = nil
                self.syncFailed = failed
                guard !failed else { return }
                self.defaults.removeObject(forKey: self.pendingKey)
                // Reconcile any server changes skipped while the local write was pending.
                self.listen(for: userID)
            }
        }
    }
}
