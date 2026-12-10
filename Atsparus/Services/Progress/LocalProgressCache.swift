import Foundation

/// A small per-account copy, independent of Firestore's evictable read cache.
final class LocalProgressCache {
    private let defaults: UserDefaults
    private let storageKey = "learningProgressByAccount.v1"
    private let legacyGuestKey = "guestCompletedSectionIDs.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if defaults.object(forKey: storageKey) == nil {
            let ids = defaults.array(forKey: legacyGuestKey) as? [Int] ?? []
            let completions = Set(ids.map(ProgressCompletion.curriculum))
            save(ProgressRecord(completed: completions), for: nil)
        }
    }

    func load(for userID: String?) -> ProgressRecord {
        decode(records[key(for: userID)])
    }

    func save(_ record: ProgressRecord, for userID: String?) {
        var updated = records
        updated[key(for: userID)] = encode(record)
        defaults.set(updated, forKey: storageKey)
    }

    func remove(for userID: String) {
        var updated = records
        updated.removeValue(forKey: key(for: userID))
        defaults.set(updated, forKey: storageKey)
    }

    /// Claim this device's guest work once; never copy another account's work.
    func claimGuestProgress(for userID: String) -> ProgressRecord {
        var updated = records
        var account = decode(updated[key(for: userID)])
        let guest = decode(updated[key(for: nil)])
        for completion in guest.completed {
            account.complete(completion, requiresSync: true)
        }
        updated[key(for: userID)] = encode(account)
        updated[key(for: nil)] = encode(ProgressRecord())
        // Account update and guest clearing are stored together.
        defaults.set(updated, forKey: storageKey)
        return account
    }

    private var records: [String: [String: Any]] {
        defaults.dictionary(forKey: storageKey) as? [String: [String: Any]] ?? [:]
    }

    private func key(for userID: String?) -> String {
        userID.map { "user:\($0)" } ?? "guest"
    }

    private func decode(_ value: [String: Any]?) -> ProgressRecord {
        ProgressRecord(
            completed: decodeCompletions(value?["completed"]),
            pending: decodeCompletions(value?["pending"])
        )
    }

    private func decodeCompletions(_ value: Any?) -> Set<ProgressCompletion> {
        if let documentIDs = value as? [String] {
            return Set(documentIDs.compactMap(ProgressCompletion.init(documentID:)))
        }
        // Previous versions saved numeric curriculum IDs in UserDefaults.
        return Set((value as? [Int] ?? []).map(ProgressCompletion.curriculum))
    }

    private func encode(_ record: ProgressRecord) -> [String: [String]] {
        [
            "completed": record.completed.map(\.documentID).sorted(),
            "pending": record.pending.map(\.documentID).sorted()
        ]
    }
}
