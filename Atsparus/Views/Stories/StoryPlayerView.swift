//
//  StoryPlayerView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import SwiftUI

private struct StoryTurn: Identifiable {
    let id = UUID()
    let node: StoryNode
    var selectedChoice: StoryChoice? = nil
}

struct StoryPlayerView: View {
    private static let introductionAnchor = "scenario-introduction"

    let story: StoryDefinition
    let sources: [LearningSource]
    let caption: String
    let introduction: String?
    let onCompletion: (() -> Void)?
    let onClose: (() -> Void)?
    
    init(
        story: StoryDefinition,
        sources: [LearningSource] = [],
        caption: String = "ISTORIJA",
        introduction: String? = nil,
        onCompletion: (() -> Void)? = nil,
        onClose: (() -> Void)? = nil
    ) {
        self.story = story
        self.sources = sources
        self.caption = caption
        self.introduction = introduction
        self.onCompletion = onCompletion
        self.onClose = onClose
    }
    
    @Environment(\.dismiss) private var dismiss
    @State private var turns: [StoryTurn] = []
    
    var body: some View {
        VStack(spacing: 0) {
            header
            
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        if let introduction {
                            StoryMessageView(content: .narration(introduction))
                                .id(Self.introductionAnchor)
                        }

                        ForEach(turns) { turn in
                            StoryMessageView(content: turn.node.content)
                                .id(turn.id)
                            
                            if let choice = turn.selectedChoice {
                                HStack {
                                    Spacer(minLength: 40)
                                    
                                    Text(choice.text)
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 12)
                                        .background(AppPalette.accent)
                                        .clipShape(RoundedRectangle(cornerRadius: 18))
                                }
                            }
                            
                            if let outcome = turn.node.outcome {
                                StoryOutcomeCard(outcome: outcome, sources: sources)
                            }
                        }
                        
                    }
                    .padding(20)
                }
                .onChange(of: turns.count) { _, count in
                    withAnimation(.easeOut(duration: 0.25)) {
                        if count == 1, introduction != nil {
                            proxy.scrollTo(Self.introductionAnchor, anchor: .top)
                        } else if let id = turns.last?.id {
                            proxy.scrollTo(id, anchor: .top)
                        }
                    }
                }
                .onAppear {
                    LessonFeedbackPlayer.shared.prepare()
                    
                    guard turns.isEmpty,
                          let first = story.node(for: story.firstNodeID) else {
                        return
                    }
                    turns = [StoryTurn(node: first)]
                }
            }
            
            footer
        }
        .background(AppPalette.background)
    }
    
    private var header: some View {
        HStack {
            Button {
                closeStory()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Uždaryti istoriją")
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(caption)
                    .font(.caption2.bold())
                    .tracking(2)
                    .foregroundStyle(.secondary)
                
                Text(story.title)
                    .font(.headline)
            }
            
            Spacer()
            
            Color.clear
                .frame(width: 44, height: 44)
        }
        .foregroundStyle(.primary)
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(AppPalette.surface)
    }
    
    @ViewBuilder
    private var footer: some View {
        if let node = turns.last?.node {
            VStack(spacing: 12) {
                if let outcome = node.outcome {
                    if outcome.isSafe {
                        Button("BAIGTI") {
                            closeStory()
                        }
                        .buttonStyle(LessonContinueButtonStyle())
                    } else {
                        Button("BANDYTI DAR KARTĄ") {
                            retryStory()
                        }
                        .buttonStyle(LessonContinueButtonStyle())
                        
                        Button("UŽDARYTI") {
                            closeStory()
                        }
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .buttonStyle(.plain)
                    }
                } else {
                    ForEach(node.choices) { choice in
                        Button(choice.text) {
                            choose(choice)
                        }
                        .buttonStyle(StoryChoiceButtonStyle())
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity)
            .background(AppPalette.surface)
        }
    }
    
    private func choose(_ choice: StoryChoice) {
        guard let index = turns.indices.last,
              turns[index].selectedChoice == nil,
              turns[index].node.choices.contains(where: {
                  $0.id == choice.id && $0.nextNodeID == choice.nextNodeID
              }),
              let nextNode = story.node(for: choice.nextNodeID) else {
            return
        }
        
        turns[index].selectedChoice = choice
        turns.append(StoryTurn(node: nextNode))
        
        if nextNode.outcome?.isSafe == true {
            onCompletion?()
            LessonFeedbackPlayer.shared.playCompletion()
        }
    }
    
    private func retryStory() {
        guard let first = story.node(for: story.firstNodeID) else {
            return
        }
        
        turns = [StoryTurn(node: first)]
    }
    
    private func closeStory() {
        if let onClose {
            onClose()
        } else {
            dismiss()
        }
    }
}
