import Foundation

nonisolated enum ProgressCompletion: Hashable, Sendable {
    case curriculum(Int)
    case practice(UUID)

    init?(documentID: String) {
        if let id = Int(documentID) {
            self = .curriculum(id)
        } else if documentID.hasPrefix("practice-"),
                  let runID = UUID(uuidString: String(documentID.dropFirst("practice-".count))) {
            self = .practice(runID)
        } else {
            return nil
        }
    }

    var documentID: String {
        switch self {
        case .curriculum(let id): String(id)
        case .practice(let runID): "practice-\(runID.uuidString.lowercased())"
        }
    }
}

/// Completions only grow. A pending completion is removed only after server confirmation.
struct ProgressRecord {
    private(set) var completed: Set<ProgressCompletion>
    private(set) var pending: Set<ProgressCompletion>

    var curriculumIDs: Set<Int> {
        Set(completed.compactMap { completion in
            guard case .curriculum(let id) = completion else { return nil }
            return id
        })
    }

    var completedPracticeStories: Int {
        completed.count - curriculumIDs.count
    }

    init(completed: Set<ProgressCompletion> = [], pending: Set<ProgressCompletion> = []) {
        self.completed = completed.union(pending)
        self.pending = pending
    }

    mutating func complete(_ completion: ProgressCompletion, requiresSync: Bool) {
        guard completed.insert(completion).inserted else { return }
        if requiresSync { pending.insert(completion) }
    }

    mutating func merge(
        remote: Set<ProgressCompletion>,
        confirmed: Set<ProgressCompletion>,
        unconfirmed: Set<ProgressCompletion> = []
    ) {
        // Recover writes queued in Firestore without requeuing acknowledged completions.
        pending.formUnion(unconfirmed.intersection(remote).subtracting(completed))
        // A cached or partial snapshot must never erase local completions.
        completed.formUnion(remote)
        pending.subtract(confirmed.intersection(remote))
    }

    mutating func confirm(_ completion: ProgressCompletion) {
        pending.remove(completion)
    }
}
