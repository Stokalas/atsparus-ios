//
//  LessonPlayerView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 03/10/2026.
//


import SwiftUI

struct LessonPlayerView: View {
    let lesson: LessonDefinition

    @Environment(\.dismiss) private var dismiss
    @Environment(ProgressStore.self) private var progressStore

    @State private var stepIndex = 0
    @State private var wrongAnswers: Set<Int> = []
    @State private var correctAnswers: Set<Int> = []
    @State private var selectedAnswers: Set<Int> = []
    @State private var explanation: String?
    @State private var isFinished = false

    private var currentStep: LessonStep? {
        guard lesson.steps.indices.contains(stepIndex) else { return nil }
        return lesson.steps[stepIndex]
    }

    private var progress: Double {
        if isFinished { return 1 }
        return Double(stepIndex) / Double(max(lesson.steps.count, 1))
    }

    private var warningSignsQuestion: LessonQuestion? {
        guard case .question(let question) = currentStep,
              question.selectsAllWarningSigns else { return nil }
        return question
    }

    private var canContinue: Bool {
        if isFinished { return true }

        guard let currentStep else { return true }

        switch currentStep {
        case .information:
            return true
        case .question(let question):
            if question.selectsAllWarningSigns {
                return !correctAnswers.isEmpty && wrongAnswers.isEmpty
                    && correctAnswers == question.correctAnswerIndices
            }
            return !correctAnswers.isEmpty
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            LessonHeaderView(
                title: lesson.title,
                progress: progress,
                onClose: { dismiss() }
            )

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if isFinished {
                        LessonCompletionView()
                    } else if let currentStep {
                        Text("Žingsnis \(stepIndex + 1) iš \(lesson.steps.count)")
                            .font(.subheadline.bold())
                            .foregroundStyle(AppPalette.accent)

                        stepContent(currentStep)

                        if let explanation {
                            Label(
                                explanation,
                                systemImage: !canContinue
                                    ? "info.circle.fill"
                                    : "checkmark.circle.fill"
                            )
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(
                                canContinue ? AppPalette.success : AppPalette.warning
                            )
                        }
                    } else {
                        Text("Ši pamoka kol kas tuščia.")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(24)
                
                LessonSourcesView(sources: lesson.sources)
            }

            if canContinue || warningSignsQuestion != nil {
                let title = isFinished ? "Baigti" : canContinue ? "Tęsti" : "Patikrinti"
                let isEnabled = canContinue || (!selectedAnswers.isEmpty && explanation == nil)
                Button(title) {
                    if canContinue {
                        continueLesson()
                    } else if let question = warningSignsQuestion {
                        checkWarningSigns(for: question)
                    }
                }
                .buttonStyle(LessonContinueButtonStyle())
                .disabled(!isEnabled)
                .opacity(isEnabled ? 1 : 0.55)
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 24)
                .background(AppPalette.surface)
            }
        }
        .background(AppPalette.background)
        .onAppear {
            LessonFeedbackPlayer.shared.prepare()
        }
    }

    @ViewBuilder
    private func stepContent(_ step: LessonStep) -> some View {
        switch step {
        case .information(let title, let text, let tip):
            LessonInformationView(
                title: title,
                text: text,
                tip: tip
            )

        case .question(let question):
            LessonQuestionView(
                question: question,
                wrongAnswers: wrongAnswers,
                correctAnswers: correctAnswers,
                selectedAnswers: selectedAnswers,
                isAnswered: canContinue,
                onSelect: { index in
                    selectAnswer(index, for: question)
                }
            )
        }
    }

    private func selectAnswer(_ index: Int, for question: LessonQuestion) {
        guard question.answers.indices.contains(index), !canContinue else { return }
        if question.selectsAllWarningSigns {
            if selectedAnswers.contains(index) {
                selectedAnswers.remove(index)
            } else {
                selectedAnswers.insert(index)
            }
            correctAnswers = []
            wrongAnswers = []
            explanation = nil
            return
        }

        guard !wrongAnswers.contains(index) else { return }
        let answer = question.answers[index]
        explanation = answer.explanation

        if answer.isCorrect {
            correctAnswers = [index]
            LessonFeedbackPlayer.shared.playCorrect()
        } else {
            wrongAnswers.insert(index)
        }
    }

    private func checkWarningSigns(for question: LessonQuestion) {
        let expected = question.correctAnswerIndices
        correctAnswers = selectedAnswers.intersection(expected)
        wrongAnswers = selectedAnswers.subtracting(expected)
        let missed = expected.subtracting(selectedAnswers).count

        var feedback = selectedAnswers.sorted().map { question.answers[$0].explanation }
        if missed > 0 {
            feedback.append("Dar nepažymėtų įspėjamųjų ženklų: \(missed).")
        }
        if !wrongAnswers.isEmpty {
            feedback.append("Atžymėk dalis su kryželiu.")
        }
        explanation = feedback.joined(separator: "\n")

        if canContinue { LessonFeedbackPlayer.shared.playCorrect() }
    }

    private func continueLesson() {
        if isFinished || currentStep == nil {
            dismiss()
            return
        }

        wrongAnswers = []
        correctAnswers = []
        selectedAnswers = []
        explanation = nil

        if stepIndex + 1 < lesson.steps.count {
            stepIndex += 1
        } else {
            isFinished = true
            progressStore.complete(lesson.id)
            LessonFeedbackPlayer.shared.playCompletion()
        }
    }
}
