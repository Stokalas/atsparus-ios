//
//  StoryDefinition.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import Foundation

struct StoryDefinition {
    let id: Int
    let title: String
    let firstNodeID: String
    let nodes: [StoryNode]

    func node(for id: String) -> StoryNode? {
        nodes.first { $0.id == id }
    }
}

struct StoryNode: Identifiable {
    let id: String
    let content: StoryContent
    let choices: [StoryChoice]
    let outcome: StoryOutcome?
}

enum StoryContent {
    case sms(sender: String, text: String)
    case email(sender: String, subject: String, text: String)
    case narration(String)
}

struct StoryChoice: Identifiable {
    let id: String
    let text: String
    let nextNodeID: String
}

struct StoryOutcome {
    let isSafe: Bool
    let title: String
    let explanation: String
}