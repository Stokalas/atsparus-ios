import Foundation
import Testing
@testable import Atsparus

@MainActor
struct ProgressTests {
    @Test
    func pendingCompletionSurvivesCacheUntilServerConfirmation() {
        let local = ProgressCompletion.curriculum(11)
        let remote = ProgressCompletion.curriculum(12)
        var record = ProgressRecord()
        record.complete(local, requiresSync: true)

        record.merge(remote: [remote], confirmed: [])
        #expect(record.completed == [local, remote])
        #expect(record.pending == [local])

        record.merge(remote: [local, remote], confirmed: [])
        #expect(record.pending == [local])

        record.merge(remote: [local, remote], confirmed: [local, remote])
        #expect(record.completed == [local, remote])
        #expect(record.pending.isEmpty)
    }

    @Test
    func cachedPendingWriteIsRecoveredWithoutRequeuingKnownCompletion() {
        let known = ProgressCompletion.curriculum(11)
        let recovered = ProgressCompletion.curriculum(12)
        var record = ProgressRecord(completed: [known])

        record.merge(remote: [known, recovered], confirmed: [], unconfirmed: [known, recovered])

        #expect(record.completed == [known, recovered])
        #expect(record.pending == [recovered])
    }

    @Test
    func repeatedPracticeCompletionCountsOnlyOnce() {
        let practice = ProgressCompletion.practice(UUID())
        var record = ProgressRecord(completed: [.curriculum(11)])
        record.complete(practice, requiresSync: false)
        record.complete(practice, requiresSync: false)

        #expect(record.curriculumIDs == [11])
        #expect(record.completedPracticeStories == 1)
        #expect(record.pending.isEmpty)
    }

    @Test
    func savedProgressRestoresCompletionsAndPendingWrites() throws {
        let suiteName = "AtsparusTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let curriculum = ProgressCompletion.curriculum(11)
        let practice = ProgressCompletion.practice(UUID())
        let record = ProgressRecord(completed: [curriculum, practice], pending: [practice])
        LocalProgressCache(defaults: defaults).save(record, for: "account-a")

        let restored = LocalProgressCache(defaults: defaults).load(for: "account-a")
        #expect(restored.completed == [curriculum, practice])
        #expect(restored.pending == [practice])
    }

    @Test
    func guestProgressTransfersToTheFirstAccountOnly() throws {
        let suiteName = "AtsparusTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        let cache = LocalProgressCache(defaults: defaults)
        let guest = ProgressCompletion.curriculum(11)
        let existing = ProgressCompletion.curriculum(12)
        cache.save(ProgressRecord(completed: [guest]), for: nil)
        cache.save(ProgressRecord(completed: [existing]), for: "account-a")

        let first = cache.claimGuestProgress(for: "account-a")
        let second = cache.claimGuestProgress(for: "account-b")

        #expect(first.completed == [guest, existing])
        #expect(first.pending == [guest])
        #expect(cache.load(for: nil).completed.isEmpty)
        #expect(second.completed.isEmpty)
    }
}
