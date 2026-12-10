//
//  AtsparusApp.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import FirebaseCore
import FirebaseAuth
import SwiftUI
import GoogleSignIn

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions:
            [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct AtsparusApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @State private var session = AuthSession()
    @State private var progressStore = ProgressStore()
    @State private var reminderStore = LearningReminderStore()
    @Environment(\.scenePhase) private var scenePhase

    @AppStorage("appearancePreference")
    private var appearanceRawValue = AppearancePreference.system.rawValue

    private var preferredScheme: ColorScheme? {
        AppearancePreference(rawValue: appearanceRawValue)?.colorScheme
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(session)
                .environment(progressStore)
                .environment(reminderStore)
                .preferredColorScheme(preferredScheme)
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
                .task {
                    await session.observe()
                }
                .onChange(of: session.user?.uid, initial: true) { _, userID in
                    progressStore.start(for: userID)
                    if !session.isRestoring { reminderStore.start(for: userID) }
                }
                .onChange(of: session.isRestoring, initial: true) { _, isRestoring in
                    if !isRestoring { reminderStore.start(for: session.user?.uid) }
                }
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        reminderStore.refreshSchedule()
                        reminderStore.retrySync()
                    }
                }
                .onChange(of: progressStore.hasNetworkConnection) { _, connected in
                    if connected { reminderStore.retrySync() }
                }
        }
    }
}
