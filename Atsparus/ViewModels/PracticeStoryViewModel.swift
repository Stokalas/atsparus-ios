import Foundation
import Observation

enum PracticeMode {
    case automatic
    case prepared
}

@MainActor
@Observable
final class PracticeStoryViewModel {
    let template: PracticeStoryTemplate
    private(set) var story: StoryDefinition?
    private(set) var storyCaption = ""
    private(set) var isPreparing = false
    private(set) var errorMessage: String?

    @ObservationIgnored private let history: PracticeHistory
    @ObservationIgnored private var hasStarted = false
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var requestID = UUID()

    init(template: PracticeStoryTemplate, history: PracticeHistory) {
        self.template = template
        self.history = history
    }

    func start(mode: PracticeMode, hasNetworkConnection: Bool) {
        guard !hasStarted else { return }
        hasStarted = true
        if mode == .prepared {
            usePreparedStory()
        } else {
            prepare(hasNetworkConnection: hasNetworkConnection)
        }
    }

    func prepare(hasNetworkConnection: Bool) {
        guard !isPreparing, story == nil else { return }
        isPreparing = true
        errorMessage = nil
        let id = UUID()
        requestID = id
        let template = self.template

        task = Task { [weak self] in
            do {
                let text: String?
                let caption: String
                if hasNetworkConnection {
                    text = try await CloudStoryGenerator.generate(for: template.pattern)
                    caption = "DI · OPENAI"
                } else {
                    text = try await LocalStoryGenerator.shared.generate(prompt: template.prompt).text
                    caption = "DI · ĮRENGINYJE"
                }
                try Task.checkCancellation()
                guard let self, self.requestID == id else { return }
                guard let text else {
                    self.errorMessage = "Prisijunk prie paskyros, kad galėtum kurti situacijas internetu, arba rinkis paruoštą situaciją."
                    self.finish()
                    return
                }
                self.show(try template.generatedStory(from: text), caption: caption)
            } catch {
                guard let self, self.requestID == id, !Task.isCancelled else { return }
                switch error as? GeneratorError {
                case .notDownloaded:
                    self.errorMessage = "Vietinis modelis neatsiųstas. Atsisiųsk jį skiltyje „Nustatymai“ → „DI modelis įrenginyje“, kai turėsi interneto ryšį."
                case .simulator:
                    self.usePreparedStory()
                    return
                default:
                    self.errorMessage = hasNetworkConnection
                        ? "Nepavyko sukurti situacijos internetu."
                        : "Nepavyko sukurti situacijos įrenginyje."
                }
                self.finish()
            }
        }
    }

    func usePreparedStory() {
        guard story == nil else { return }
        cancel()
        errorMessage = nil
        show(template.preparedStory, caption: "PARUOŠTA SITUACIJA")
    }

    func cancel() {
        guard isPreparing else { return }
        requestID = UUID()
        task?.cancel()
        finish()
        errorMessage = "Ruošimas atšauktas. Gali bandyti dar kartą."
    }

    private func show(_ story: StoryDefinition, caption: String) {
        storyCaption = caption
        self.story = story.shufflingChoices()
        history.recordPlayed(template.pattern)
        finish()
    }

    private func finish() {
        isPreparing = false
        task = nil
    }
}
