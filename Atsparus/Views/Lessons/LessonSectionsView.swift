//
//  LessonSectionsView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import SwiftUI

struct LessonSectionsView: View {
    let course: LessonCourse

    @Environment(\.dismiss) private var dismiss
    @Environment(ProgressStore.self) private var progressStore

    @State private var selectedSection: LessonDefinition?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(course.title)
                        .font(.title.bold())

                    Text(
                        "Baigta dalių: \(course.completedSectionCount(in: progressStore.completedIDs)) iš \(course.sections.count)"
                    )
                    .foregroundStyle(.secondary)

                    ProgressView(
                        value: course.progress(
                            in: progressStore.completedIDs
                        )
                    )
                    .tint(AppPalette.accent)

                    Text(
                        "Užbaik dalį, kad atrakintum kitą. Baigtas dalis gali kartoti."
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                    ForEach(
                        Array(course.sections.enumerated()),
                        id: \.element.id
                    ) { index, section in
                        sectionButton(section, index: index)
                    }

                    if let error = progressStore.errorMessage {
                        Text(error)
                            .font(.subheadline)
                            .foregroundStyle(AppPalette.warning)
                    }
                }
                .padding(24)
            }
            .background(AppPalette.background)
            .navigationTitle("Pamokos dalys")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Uždaryti") {
                        dismiss()
                    }
                }
            }
            .sheet(item: $selectedSection) { section in
                LessonPlayerView(lesson: section)
            }
        }
        .tint(AppPalette.accent)
    }

    private func sectionButton(
        _ section: LessonDefinition,
        index: Int
    ) -> some View {
        let unlocked = course.isUnlocked(
            section.id,
            completedIDs: progressStore.completedIDs
        )

        let completed = progressStore.completedIDs.contains(
            section.id
        )

        return Button {
            selectedSection = section
        } label: {
            HStack(spacing: 16) {
                Image(
                    systemName: completed
                        ? "checkmark.circle.fill"
                        : unlocked
                        ? "play.circle.fill"
                        : "lock.fill"
                )
                .font(.title2)
                .foregroundStyle(
                    completed
                        ? AppPalette.success
                        : AppPalette.accent
                )

                VStack(alignment: .leading, spacing: 6) {
                    Text("\(index + 1) dalis · \(section.title)")
                        .font(.headline)

                    Text(
                        completed
                            ? "Baigta · kartoti"
                            : unlocked
                            ? "Trumpas paaiškinimas ir 2 užduotys"
                            : "Pirmiausia užbaik ankstesnę dalį"
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }
            .foregroundStyle(.primary)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                AppPalette.surface,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .opacity(unlocked ? 1 : 0.55)
        }
        .buttonStyle(.plain)
        .disabled(!unlocked)
    }
}