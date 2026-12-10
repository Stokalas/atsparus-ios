//
//  LessonNode.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import SwiftUI

struct LessonNode: View {
    let lesson: Lesson
    var progressLabel: String? = nil
    let action: () -> Void

    private var isGold: Bool {
        lesson.isComplete && !lesson.isLocked
    }

    private var nodeColor: Color {
        if lesson.isLocked {
            return AppPalette.locked
        }

        return isGold
            ? AppPalette.completedLesson
            : AppPalette.accent
    }

    private var iconColor: Color {
        if lesson.isLocked {
            return .gray
        }

        return isGold
            ? AppPalette.completedLessonForeground
            : .white
    }

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    if lesson.kind == .lesson {
                        Circle()
                            .stroke(
                                AppPalette.progressTrack,
                                lineWidth: 6
                            )

                        Circle()
                            .trim(
                                from: 0,
                                to: min(max(lesson.progress, 0), 1)
                            )
                            .stroke(
                                nodeColor,
                                style: StrokeStyle(
                                    lineWidth: 6,
                                    lineCap: .round
                                )
                            )
                            .rotationEffect(.degrees(-90))
                    }

                    Circle()
                        .fill(nodeColor)
                        .padding(lesson.kind == .lesson ? 8 : 0)

                    Image(
                        systemName: lesson.isComplete
                            ? "checkmark"
                            : lesson.symbol
                    )
                    .font(.system(size: 27, weight: .bold))
                    .foregroundStyle(iconColor)
                }
                .frame(width: 86, height: 86)

                Text(lesson.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(
                        lesson.isLocked ? .secondary : .primary
                    )
                    .multilineTextAlignment(.center)
                    .frame(width: 145)

                if lesson.kind == .story {
                    Text("ISTORIJA")
                        .font(.caption2.bold())
                        .tracking(1)
                        .foregroundStyle(AppPalette.accent)
                } else if let progressLabel {
                    Text(progressLabel)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(lesson.isLocked)
        .accessibilityLabel(
            "\(lesson.title), \(lesson.kind == .story ? "istorija" : "pamoka")"
        )
        .accessibilityValue(progressLabel ?? "")
    }
}
