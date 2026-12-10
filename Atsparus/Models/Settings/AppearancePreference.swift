//
//  AppearancePreference.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

enum AppearancePreference: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .system: "Sistemos"
        case .light: "Šviesi"
        case .dark: "Tamsi"
        }
    }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}