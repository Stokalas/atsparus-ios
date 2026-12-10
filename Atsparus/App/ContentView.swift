//
//  ContentView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import SwiftUI

private enum MainTab: Hashable {
    case learn
    case play
    case profile
    case settings
}

struct ContentView: View {
    @State private var selectedTab: MainTab = .learn
    @Environment(AuthSession.self) private var session

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Mokytis", systemImage: "map.fill")
                }
                .tag(MainTab.learn)

            StoryLibraryView()
                .tabItem {
                    Label("Situacijos", systemImage: "book")
                }
                .tag(MainTab.play)
            
            if session.isSignedIn {
                NavigationStack {
                    ProfileView()
                }
                .tabItem {
                    Label("Profilis", systemImage: "person.crop.circle")
                }
                .tag(MainTab.profile)
            }

            SettingsView()
                .tabItem {
                    Label("Nustatymai", systemImage: "gearshape")
                }
                .tag(MainTab.settings)
        }
        .disabled(session.isDeletingAccount)
        .tint(AppPalette.accent)
        .onChange(of: session.isSignedIn) { _, isSignedIn in
            if !isSignedIn && selectedTab == .profile {
                selectedTab = .learn
            }
        }
    }
}

#Preview {
    ContentView()
        .environment(AuthSession())
        .environment(ProgressStore())
        .environment(LearningReminderStore())
}
