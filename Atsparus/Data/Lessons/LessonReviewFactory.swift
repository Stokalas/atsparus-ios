//
//  LessonReviewFactory.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import Foundation

enum LessonReviewFactory {
    static func make(
        id: Int,
        lessons: [LessonDefinition]
    ) -> LessonDefinition {
        let questions = lessons.flatMap(\.steps).filter { step in
            if case .question = step {
                return true
            }

            return false
        }

        var sourceURLs: Set<URL> = []

        let sources = lessons.flatMap(\.sources).filter {
            sourceURLs.insert($0.url).inserted
        }

        return LessonDefinition(
            id: id,
            title: "Pakartojimas",
            steps: questions,
            sources: sources
        )
    }
}