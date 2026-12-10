import SwiftUI
import UIKit

struct LearningReminderSettingsSection: View {
    @Environment(AuthSession.self) private var session
    @Environment(LearningReminderStore.self) private var reminders
    @Environment(\.openURL) private var openURL

    var body: some View {
        Section {
            Toggle("Kasdienis priminimas", isOn: Binding(
                get: { reminders.isEnabled },
                set: { reminders.setEnabled($0) }
            ))
            .disabled(session.isRestoring)

            if reminders.isEnabled {
                if reminders.authorization == .denied {
                    Button("Įjungti pranešimus „iOS“ nustatymuose") {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) {
                            openURL(url)
                        }
                    }
                } else if reminders.authorization == .notDetermined {
                    Button("Leisti pranešimus šiame įrenginyje") {
                        reminders.requestPermission()
                    }
                }

                if let error = reminders.schedulingError {
                    Text(error).foregroundStyle(AppPalette.warning)
                    Button("Bandyti dar kartą") {
                        reminders.requestPermission()
                    }
                }
            }

            if reminders.syncFailed {
                Text("Priminimo nuostata išsaugota įrenginyje. Nepavyko jos sinchronizuoti.")
                    .foregroundStyle(AppPalette.warning)
                Button("Bandyti sinchronizuoti dar kartą") {
                    reminders.retrySync()
                }
            }
        } header: {
            Text("Pranešimai")
        } footer: {
            Text("Trumpas kvietimas pasimokyti kasdien 19:00 vietos laiku.")
        }
    }
}
