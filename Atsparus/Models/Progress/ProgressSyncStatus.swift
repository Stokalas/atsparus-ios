import Foundation

enum ProgressSyncStatus {
    case localOnly, offline, connecting, syncing, synced, failed

    var title: String {
        switch self {
        case .localOnly: "Išsaugota įrenginyje"
        case .offline: "Nėra interneto ryšio"
        case .connecting: "Laukiama ryšio su serveriu"
        case .syncing: "Sinchronizuojama…"
        case .synced: "Progresas sinchronizuotas"
        case .failed: "Sinchronizuoti nepavyko"
        }
    }

    var symbol: String {
        switch self {
        case .localOnly: "iphone"
        case .offline: "wifi.slash"
        case .connecting, .syncing: "arrow.triangle.2.circlepath"
        case .synced: "checkmark.icloud"
        case .failed: "exclamationmark.icloud"
        }
    }
}
