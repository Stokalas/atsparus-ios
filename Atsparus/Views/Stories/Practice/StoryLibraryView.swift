import SwiftUI

private struct PracticeSession: Identifiable {
    let id = UUID()
    let template: PracticeStoryTemplate
    let mode: PracticeMode
}

struct StoryLibraryView: View {
    @Environment(ProgressStore.self) private var progressStore
    @State private var history = PracticeHistory()
    @State private var session: PracticeSession?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Image(systemName: "bubble.left.and.text.bubble.right")
                        .font(.system(size: 48))
                        .foregroundStyle(AppPalette.accent)

                    Text("Kaip pasielgtum tu?").font(.largeTitle.bold())

                    Text("Trumpi pokalbiai ir el. laiškai, kuriuose spręsi, ką patikrinti ir kaip reaguoti.")
                        .font(.title3)

                    Text("Prisijungus prie paskyros ir interneto, žinutes paruoš DI internetu. Modelį, skirtą naudoti be interneto, gali atsisiųsti nustatymuose.")
                        .foregroundStyle(.secondary)

                    Button("Pradėti situaciją") { open(mode: .automatic) }
                        .buttonStyle(LessonContinueButtonStyle())

                    Button("Išbandyti paruoštą situaciją") { open(mode: .prepared) }
                        .buttonStyle(StoryChoiceButtonStyle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
            }
            .background(AppPalette.background)
            .navigationTitle("Situacijos")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(AppPalette.accent)
        .fullScreenCover(item: $session) { request in
            PracticeStoryView(
                template: request.template,
                history: history,
                mode: request.mode,
                onCompletion: {
                    progressStore.completePracticeStory(runID: request.id)
                }
            ) {
                session = nil
            }
            .id(request.id)
        }
    }

    private func open(mode: PracticeMode) {
        let pattern = history.nextPattern()
        session = PracticeSession(
            template: PracticeCatalog.makeTemplate(for: pattern),
            mode: mode
        )
    }
}
