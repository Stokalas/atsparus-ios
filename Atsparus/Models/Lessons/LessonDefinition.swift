//
//  LessonDefinition.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 03/10/2026.
//


import Foundation

struct LessonDefinition: Identifiable {
    let id: Int
    let title: String
    let steps: [LessonStep]
    let sources: [LearningSource]

    init(
        id: Int,
        title: String,
        steps: [LessonStep],
        sources: [LearningSource] = []
    ) {
        self.id = id
        self.title = title
        self.steps = steps
        self.sources = sources
    }
}
