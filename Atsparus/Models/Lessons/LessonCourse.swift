//
//  LessonCourse.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import Foundation

struct LessonCourse: Identifiable {
    let id: Int
    let title: String
    let sections: [LessonDefinition]
    let reviewLessonID: Int?

    init(
        id: Int,
        title: String,
        sections: [LessonDefinition],
        reviewLessonID: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.sections = sections
        self.reviewLessonID = reviewLessonID
    }

    func completedSectionCount(in completedIDs: Set<Int>) -> Int {
        sections.filter {
            completedIDs.contains($0.id)
        }.count
    }

    func progress(in completedIDs: Set<Int>) -> Double {
        guard !sections.isEmpty else { return 0 }

        return Double(completedSectionCount(in: completedIDs))
            / Double(sections.count)
    }

    func lessonToOpen(
        completedIDs: Set<Int>
    ) -> LessonDefinition? {
        if let next = sections.first(where: {
            !completedIDs.contains($0.id)
        }) {
            return next
        }

        guard let reviewLessonID else { return nil }

        return sections.first {
            $0.id == reviewLessonID
        }
    }

    func isUnlocked(
        _ sectionID: Int,
        completedIDs: Set<Int>
    ) -> Bool {
        guard let index = sections.firstIndex(where: {
            $0.id == sectionID
        }) else {
            return false
        }

        return sections[..<index].allSatisfy {
            completedIDs.contains($0.id)
        }
    }
}
