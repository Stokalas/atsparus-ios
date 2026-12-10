import Foundation

nonisolated struct LocalStoryResult: Sendable {
    let text: String
    let generationSeconds: TimeInterval
}
