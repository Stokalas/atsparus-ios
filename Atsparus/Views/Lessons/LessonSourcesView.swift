//
//  LessonSourcesView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import SwiftUI

struct LessonSourcesView: View {
    let sources: [LearningSource]

    var body: some View {
        if !sources.isEmpty {
            DisclosureGroup("Šios pamokos šaltiniai") {
                VStack(alignment: .leading, spacing: 12) {
                    Text(
                        "Mokomieji pavyzdžiai sukurti pagal šias rekomendacijas. Situacijos nėra tikros."
                    )
                    .font(.caption)
                    .foregroundStyle(.secondary)

                    ForEach(sources) { source in
                        Link(destination: source.url) {
                            Label(
                                source.title,
                                systemImage: "arrow.up.right.square"
                            )
                            .multilineTextAlignment(.leading)
                        }
                        .font(.subheadline)
                    }
                }
            }
            .padding(.horizontal, 12)
            .tint(AppPalette.accent)
        }
    }
}
