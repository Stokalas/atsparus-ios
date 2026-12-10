//
//  LessonPlayerComponents.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 03/10/2026.
//

import SwiftUI

struct LessonHeaderView: View {
    let title: String
    let progress: Double
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Uždaryti pamoką")

                Spacer()

                Text(title)
                    .font(.subheadline.bold())
                    .lineLimit(1)

                Spacer()

                Color.clear
                    .frame(width: 44, height: 44)
            }

            ProgressView(value: progress)
                .tint(AppPalette.accent)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 16)
        .background(AppPalette.surface)
    }
}

struct LessonInformationView: View {
    let title: String
    let text: String
    let tip: String

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Image(systemName: "lightbulb.fill")
                .font(.system(size: 48))
                .foregroundStyle(AppPalette.accent)

            Text(title)
                .font(.title.bold())

            Text(text)
                .foregroundStyle(.secondary)

            Text(tip)
                .font(.body.weight(.medium))
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppPalette.accent.opacity(0.09))
                .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

struct LessonCompletionView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 56))
                .foregroundStyle(AppPalette.success)

            Text("Pamoka baigta!")
                .font(.title.bold())

            Text("Puikiai padirbėta.")
                .foregroundStyle(.secondary)
        }
    }
}
