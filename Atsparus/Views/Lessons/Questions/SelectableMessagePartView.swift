//
//  SelectableMessagePartView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

struct SelectableMessagePartView: View {
    let text: String
    let isWrong: Bool
    let isCorrect: Bool
    let isEnabled: Bool
    let isSelected: Bool
    let showsSelection: Bool
    let onSelect: () -> Void

    private var highlightColor: Color {
        if isWrong {
            return AppPalette.warning.opacity(0.18)
        }

        if isCorrect {
            return AppPalette.success.opacity(0.22)
        }

        return isSelected ? AppPalette.accent.opacity(0.16) : .clear
    }

    private var selectionIcon: String {
        if isWrong { return "xmark.circle.fill" }
        return isSelected ? "checkmark.circle.fill" : "circle"
    }

    private var selectionFeedback: String {
        guard showsSelection else { return "" }
        if isWrong { return "Čia nėra įspėjamojo ženklo" }
        if isCorrect { return "Įspėjamasis ženklas" }
        return ""
    }

    var body: some View {
        Button(action: onSelect) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if showsSelection {
                    Image(systemName: selectionIcon)
                        .foregroundStyle(isWrong ? AppPalette.warning : isCorrect ? AppPalette.success : AppPalette.accent)
                        .accessibilityHidden(true)
                }

                Text(text)
                    .font(.body)
                    .foregroundStyle(isWrong ? .secondary : .primary)
                    .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 4)
            .padding(.vertical, 5)
            .background(highlightColor)
            .clipShape(RoundedRectangle(cornerRadius: 5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityValue(selectionFeedback)
    }
}
