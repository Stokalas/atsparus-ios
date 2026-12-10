//
//  LessonStep.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


enum LessonStep {
    case information(title: String, text: String, tip: String)
    case question(LessonQuestion)
}

struct LessonQuestion {
    let prompt: String
    let answers: [LessonAnswer]
    let style: QuestionStyle
    var selectsAllWarningSigns = false

    var correctAnswerIndices: Set<Int> {
        Set(answers.indices.filter { answers[$0].isCorrect })
    }
}

struct LessonAnswer {
    let text: String
    let explanation: String
    let isCorrect: Bool
}

enum QuestionStyle {
    case standard
    case sms(sender: String)
    case email(sender: String, subject: String)
}