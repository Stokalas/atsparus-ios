//
//  Lesson.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import Foundation

enum LessonKind {
    case lesson
    case story
}

struct Lesson: Identifiable {
    let id: Int
    let title: String
    let symbol: String
    let kind: LessonKind
    var progress: Double
    var isLocked: Bool
    let horizontalOffset: CGFloat

    var isComplete: Bool {
        progress >= 1
    }
}
