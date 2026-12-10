//
//  LessonQuestionView 2.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 03/10/2026.
//


import SwiftUI

struct LessonQuestionView: View {
    let question: LessonQuestion
    let wrongAnswers: Set<Int>
    let correctAnswers: Set<Int>
    let selectedAnswers: Set<Int>
    let isAnswered: Bool
    let onSelect: (Int) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(question.prompt)
                .font(.title2.bold())
            
            switch question.style {
            case .standard:
                standardAnswers
                
            case .sms(let sender):
                SMSQuestionView(sender: sender) {
                    messageParts
                }
                
            case .email(let sender, let subject):
                EmailQuestionView(sender: sender, subject: subject) {
                    messageParts
                }
            }
        }
    }
    
    private var messageParts: some View {
        ForEach(question.answers.indices, id: \.self) { index in
            let isWrong = wrongAnswers.contains(index)
            SelectableMessagePartView(
                text: question.answers[index].text,
                isWrong: isWrong,
                isCorrect: correctAnswers.contains(index),
                isEnabled: !isAnswered && (question.selectsAllWarningSigns || !isWrong),
                isSelected: selectedAnswers.contains(index),
                showsSelection: question.selectsAllWarningSigns,
                onSelect: { onSelect(index) }
            )
        }
    }

    private var standardAnswers: some View {
        VStack(spacing: 12) {
            ForEach(question.answers.indices, id: \.self) { index in
                let isWrong = wrongAnswers.contains(index)
                let isCorrect = correctAnswers.contains(index)
                let isSelected = selectedAnswers.contains(index)
                
                Button {
                    onSelect(index)
                } label: {
                    Text(question.answers[index].text)
                        .font(.body.weight(.medium))
                        .foregroundStyle(isWrong ? .secondary : .primary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(
                            isWrong
                            ? AppPalette.warning.opacity(0.12)
                            : isCorrect
                            ? AppPalette.success.opacity(0.12)
                            : isSelected
                            ? AppPalette.accent.opacity(0.12)
                            : AppPalette.surface
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    isWrong
                                    ? AppPalette.warning
                                    : isCorrect
                                    ? AppPalette.success
                                    : isSelected
                                    ? AppPalette.accent
                                    : AppPalette.border,
                                    lineWidth: 1.5
                                )
                        }
                }
                .buttonStyle(.plain)
                .disabled(isAnswered || (isWrong && !question.selectsAllWarningSigns))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}
