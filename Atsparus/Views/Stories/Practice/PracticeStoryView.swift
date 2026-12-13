import SwiftUI

struct PracticeStoryView: View {
    @State private var model: PracticeStoryViewModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ProgressStore.self) private var progressStore
    let mode: PracticeMode
    let onCompletion: () -> Void
    let onClose: () -> Void

    init(
        template: PracticeStoryTemplate,
        history: PracticeHistory,
        mode: PracticeMode,
        onCompletion: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        _model = State(initialValue: PracticeStoryViewModel(template: template, history: history))
        self.mode = mode
        self.onCompletion = onCompletion
        self.onClose = onClose
    }

    var body: some View {
        Group {
            if let story = model.story {
                StoryPlayerView(
                    story: story,
                    sources: model.template.sources,
                    caption: model.storyCaption,
                    introduction: model.storyIntroduction,
                    onCompletion: onCompletion,
                    onClose: close
                )
            } else {
                preparation
            }
        }
        .background(AppPalette.background)
        .tint(AppPalette.accent)
        .task {
            model.start(mode: mode, hasNetworkConnection: progressStore.hasNetworkConnection)
        }
        .onDisappear { model.cancel() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .background { model.cancel() }
        }
    }

    private var preparation: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: close) {
                    Image(systemName: "xmark").font(.headline)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Uždaryti situaciją")
                Spacer()
                Text("Situacija").font(.headline)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }
            .foregroundStyle(.primary)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(AppPalette.surface)

            if model.isPreparing {
                VStack(spacing: 16) {
                    ProgressView()
                        .accessibilityHidden(true)
                    Text("Ruošiama situacija…")
                        .multilineTextAlignment(.center)
                    Button("Atšaukti") { model.cancel() }
                        .buttonStyle(StoryChoiceButtonStyle())
                        .fixedSize(horizontal: true, vertical: false)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        Text(model.template.definition.title).font(.largeTitle.bold())
                        Text(model.template.introduction).font(.title3)
                        Text("Tai išgalvota situacija. Tikrų duomenų pateikti nereikės.")
                            .font(.subheadline).foregroundStyle(.secondary)

                        if let error = model.errorMessage {
                            Text(error).font(.callout).foregroundStyle(AppPalette.warning)
                        }
                        Button("Bandyti dar kartą") {
                            model.prepare(hasNetworkConnection: progressStore.hasNetworkConnection)
                        }
                        .buttonStyle(LessonContinueButtonStyle())

                        Button("Naudoti paruoštą situaciją") { model.usePreparedStory() }
                            .buttonStyle(StoryChoiceButtonStyle())
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
                }
            }
        }
    }

    private func close() {
        model.cancel()
        onClose()
    }
}
