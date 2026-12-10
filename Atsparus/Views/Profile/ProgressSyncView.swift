import SwiftUI

struct ProgressSyncView: View {
    @Environment(ProgressStore.self) private var progressStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(progressStore.syncStatus.title, systemImage: progressStore.syncStatus.symbol)
                .font(.headline)
            if progressStore.isSignedIn {
                if progressStore.pendingCount > 0 {
                    Text("Įrenginyje išsaugoti ir sinchronizavimo laukiantys įrašai: \(progressStore.pendingCount).")
                        .font(.subheadline)
                }
                Text("Mokytis gali ir be interneto. Progresas bus automatiškai sinchronizuotas, kai programa turės ryšį su serveriu.")
                    .font(.subheadline)
                if let error = progressStore.errorMessage {
                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(AppPalette.warning)
                    Button("Bandyti sinchronizuoti dar kartą") {
                        progressStore.retrySync()
                    }
                }
            } else {
                Text("Progresas saugomas šiame įrenginyje. Prisijungus jis bus perkeltas į tavo paskyrą ir sinchronizuotas.")
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }
}
