import Foundation

@MainActor
final class PracticeHistory {
    private struct State: Codable {
        var remaining: [PracticePattern] = PracticePattern.allCases
        var lastFamily: PracticeFamily?
        var recent: [PracticePattern] = []
    }

    private let defaults: UserDefaults
    private let key = "practiceRotation.v1"
    private var state: State

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        state = defaults.data(forKey: key)
            .flatMap { try? JSONDecoder().decode(State.self, from: $0) }
            ?? State()
    }

    func nextPattern() -> PracticePattern {
        let available = state.remaining.isEmpty
            ? PracticePattern.allCases
            : state.remaining
        let differentFormat = available.filter { $0.family != state.lastFamily }
        let candidates = differentFormat.isEmpty ? available : differentFormat
        // Avoid repeating the immediately previous pattern across cycle boundaries too.
        let differentPattern = candidates.filter { $0 != state.recent.last }
        return (differentPattern.isEmpty ? candidates : differentPattern).randomElement()!
    }

    func recordPlayed(_ pattern: PracticePattern) {
        if state.remaining.isEmpty { state.remaining = PracticePattern.allCases }
        state.remaining.removeAll { $0 == pattern }
        state.lastFamily = pattern.family
        state.recent = Array((state.recent + [pattern]).suffix(4))
        if let data = try? JSONEncoder().encode(state) {
            defaults.set(data, forKey: key)
        }
    }
}
