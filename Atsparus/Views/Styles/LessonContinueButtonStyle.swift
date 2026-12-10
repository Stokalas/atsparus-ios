//
//  LessonContinueButtonStyle.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

struct LessonContinueButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 18, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 64)
            .background {
                RoundedRectangle(cornerRadius: 16)
                    .fill(AppPalette.accent)
                    .shadow(
                        color: AppPalette.accent.opacity(0.45),
                        radius: 0,
                        x: 0,
                        y: configuration.isPressed ? 0 : 4
                    )
            }
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}