import SwiftUI

struct OfflineModelSettingsSection: View {
    @Environment(ProgressStore.self) private var progressStore
    @State private var status: OfflineModelStatus?
    @State private var downloadTask: Task<Void, Never>?
    @State private var downloadProgress = 0.0
    @State private var confirmsRemoval = false
    @State private var isRemoving = false
    @State private var errorMessage: String?

    var body: some View {
        Section {
            if downloadTask != nil {
                ProgressView("Atsiunčiamas modelis…", value: downloadProgress)
                Button("Atšaukti atsisiuntimą", role: .cancel) {
                    downloadTask?.cancel()
                }
            } else if let status {
                if status == .ready {
                    Label("Paruoštas naudoti be interneto", systemImage: "checkmark.circle")
                } else {
                    Button("Atsisiųsti modelį") { downloadModel() }
                        .disabled(!progressStore.hasNetworkConnection || isRemoving)

                    if !progressStore.hasNetworkConnection {
                        Text("Atsisiuntimui reikalingas interneto ryšys.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }

                if status != .missing {
                    Button("Ištrinti vietinį modelį", role: .destructive) {
                        confirmsRemoval = true
                    }
                    .disabled(isRemoving)
                }
            } else {
                ProgressView()
            }

            if let errorMessage {
                Text(errorMessage)
                    .font(.subheadline)
                    .foregroundStyle(AppPalette.warning)
            }
        } header: {
            Text("DI modelis įrenginyje")
        } footer: {
            if status != .ready {
                Text("Apie 1,75 GB. Atsisiuntus situacijas galėsi kurti be interneto.")
            }
        }
        .task { await refreshStatus() }
        .onDisappear { downloadTask?.cancel() }
        .confirmationDialog("Ištrinti vietinį modelį?", isPresented: $confirmsRemoval, titleVisibility: .visible) {
            Button("Ištrinti modelį", role: .destructive) {
                Task { await removeModel() }
            }
        } message: {
            Text("Vėliau galėsi jį atsisiųsti iš naujo.")
        }
    }

    private func refreshStatus() async {
        status = await LocalStoryGenerator.shared.offlineModelStatus()
    }

    private func downloadModel() {
        guard downloadTask == nil, progressStore.hasNetworkConnection else { return }
        errorMessage = nil
        downloadProgress = 0
        downloadTask = Task {
            do {
                try await LocalStoryGenerator.shared.downloadModel { fraction in
                    Task { @MainActor in
                        guard downloadTask != nil else { return }
                        downloadProgress = max(downloadProgress, fraction)
                    }
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = "Nepavyko atsisiųsti modelio. Patikrink interneto ryšį ir laisvą vietą įrenginyje."
                }
            }
            await refreshStatus()
            downloadTask = nil
        }
    }

    private func removeModel() async {
        isRemoving = true
        errorMessage = nil
        defer { isRemoving = false }

        do {
            try await LocalStoryGenerator.shared.removeDownloadedModel()
        } catch {
            errorMessage = "Nepavyko ištrinti modelio. Bandyk dar kartą."
        }
        await refreshStatus()
    }
}
