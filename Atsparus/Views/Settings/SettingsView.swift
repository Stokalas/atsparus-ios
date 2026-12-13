//
//  SettingsView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//

import SwiftUI
import FirebaseAuth

struct SettingsView: View {
    @AppStorage("appearancePreference")
    private var appearanceRawValue = AppearancePreference.system.rawValue
    
    @State private var showsAuthentication = false
    @Environment(AuthSession.self) private var session
    @Environment(ProgressStore.self) private var progressStore
    @Environment(LearningReminderStore.self) private var reminderStore
    @State private var confirmsAccountDeletion = false
    @State private var accountDeleted = false
    @State private var deletionCleanupIncomplete = false
    @State private var accountError: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Paskyra") {
                    if session.isRestoring {
                        ProgressView("Tikrinama paskyra…")
                    } else if session.isSignedIn {
                        Text(session.user?.email ?? "Prisijungta")

                        Button("Atsijungti", role: .destructive) {
                            accountError = nil

                            do {
                                try session.signOut()
                            } catch {
                                accountError = AuthSession.message(for: error)
                            }
                        }
                        if session.isDeletingAccount {
                            ProgressView("Trinama paskyra…")
                        } else {
                            Button("Ištrinti paskyrą", role: .destructive) {
                                accountError = nil
                                confirmsAccountDeletion = true
                            }
                            .disabled(!progressStore.hasNetworkConnection)
                        }
                    } else {
                        Button {
                            showsAuthentication = true
                        } label: {
                            Label(
                                "Prisijungti arba registruotis",
                                systemImage: "person.crop.circle"
                            )
                        }
                    }

                    if let accountError {
                        Text(accountError)
                            .font(.subheadline)
                            .foregroundStyle(AppPalette.warning)
                    }
                }
                
                LearningReminderSettingsSection()

                Section("Progresas") {
                    ProgressSyncView()
                }

                #if !targetEnvironment(simulator)
                OfflineModelSettingsSection()
                #endif

                Section {
                    Picker("Spalvų režimas", selection: $appearanceRawValue) {
                        ForEach(AppearancePreference.allCases) { option in
                            Text(option.title)
                                .tag(option.rawValue)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Išvaizda")
                } footer: {
                    Text("Pasirinkus „Sistemos“, programa naudos telefono išvaizdos nustatymą.")
                }

                #if DEBUG
                Section("Diagnostika") {
                    Button("Sukelti bandomąją strigtį", role: .destructive) {
                        fatalError("Atsparus: intentional Crashlytics test crash")
                    }
                }
                #endif
            }
            .navigationTitle("Nustatymai")
            .alert("Ištrinti paskyrą?", isPresented: $confirmsAccountDeletion) {
                Button("Atšaukti", role: .cancel) {}
                Button("Ištrinti paskyrą", role: .destructive) {
                    Task { await deleteAccount() }
                }
            } message: {
                Text("Paskyra, mokymosi progresas ir priminimų nuostatos bus ištrinti visam laikui.")
            }
            .alert("Paskyra ištrinta", isPresented: $accountDeleted) {
                Button("Gerai", role: .cancel) {}
            } message: {
                if deletionCleanupIncomplete {
                    Text("Paskyra ištrinta, tačiau nepavyko pašalinti visų vietinių duomenų.")
                }
            }
            .sheet(isPresented: $showsAuthentication) {
                AuthenticationView()
            }
        }
    }

    private func deleteAccount() async {
        do {
            let clearedLocally = try await session.deleteAccount(
                progress: progressStore,
                reminders: reminderStore
            )
            deletionCleanupIncomplete = !clearedLocally
            accountDeleted = true
        } catch {
            accountError = AuthSession.accountDeletionMessage(for: error)
        }
    }
}
