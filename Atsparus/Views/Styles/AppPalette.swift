//
//  AppPalette.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

enum AppPalette {
    static let primaryText = Color(uiColor: .label)
    static let background = Color(uiColor: .systemGroupedBackground)
    static let surface = Color(uiColor: .secondarySystemGroupedBackground)
    static let messageBubble = Color(uiColor: .tertiarySystemGroupedBackground)
    static let border = Color(uiColor: .separator)

    static let accent = Color(uiColor: .systemIndigo)
    static let success = Color(uiColor: .systemGreen)
    static let warning = Color(uiColor: .systemOrange)
    static let locked = Color(uiColor: .systemGray4)
    
    static let progressTrack = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor.white.withAlphaComponent(0.28)
                : UIColor.systemIndigo.withAlphaComponent(0.14)
        }
    )
    
    static let storyIncomingSMS = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? .systemGray5
                : .systemGray4
        }
    )

    static let storyOutgoingSMS = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.19, green: 0.78, blue: 0.35, alpha: 1)
                : UIColor(red: 0.10, green: 0.52, blue: 0.27, alpha: 1)
        }
    )

    static let storyOutgoingSMSText = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark ? .black : .white
        }
    )
    
    static let completedLesson = Color(
        uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(
                    red: 1.00,
                    green: 0.80,
                    blue: 0.28,
                    alpha: 1
                )
                : UIColor(
                    red: 0.92,
                    green: 0.67,
                    blue: 0.13,
                    alpha: 1
                )
        }
    )

    static let completedLessonForeground = Color.black.opacity(0.85)
}
