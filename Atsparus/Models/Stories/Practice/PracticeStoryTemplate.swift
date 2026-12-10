import Foundation

struct PracticeTextSlot {
    let nodeID: String
    let instruction: String
    let fallback: String
    var forbiddenFragments: [String] = []
}

struct PracticeStoryTemplate {
    let pattern: PracticePattern
    let definition: StoryDefinition
    let introduction: String
    let generationContext: String
    let slots: [PracticeTextSlot]
    let values: [String: String]
    let sources: [LearningSource]

    var prompt: String {
        let example = Dictionary(uniqueKeysWithValues: slots.map { ($0.nodeID, $0.fallback) })
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        // A dictionary of strings has no custom encoding that can fail.
        let json = String(decoding: try! encoder.encode(example), as: UTF8.self)
        let rules = slots.map { "- \($0.nodeID): \($0.instruction)" }.joined(separator: "\n")

        return """
        Write fictional incoming messages for a Lithuanian cybersecurity training game.
        Return ONLY one JSON object with exactly these keys: \(slots.map(\.nodeID).joined(separator: ", ")).
        Each value must be a string in natural Lithuanian, 25–40 words long.

        Scenario facts and tone:
        \(generationContext)

        Message requirements:
        \(rules)

        EACH message must include ALL these literal placeholders unchanged:
        \(values.keys.sorted().joined(separator: ", "))
        The app replaces them later. Do not invent additional facts, numbers, companies,
        URLs, addresses, payment details, or phone numbers.
        Do not include choices, an educational explanation, Markdown, or extra keys.
        Preserve the facts and sequence. Vary sentence structure and wording.

        Example of the required JSON shape and Lithuanian style:
        \(json)
        """
    }

    var preparedStory: StoryDefinition {
        applying(Dictionary(uniqueKeysWithValues: slots.map { ($0.nodeID, $0.fallback) }))
    }

    func generatedStory(from response: String) throws -> StoryDefinition {
        var text = response.trimmingCharacters(in: .whitespacesAndNewlines)
        for prefix in ["```json\n", "```\n"] {
            if text.hasPrefix(prefix), text.hasSuffix("```") {
                text = String(text.dropFirst(prefix.count).dropLast(3))
                break
            }
        }

        guard text.count <= 5_000,
              let data = text.data(using: .utf8),
              let messages = try? JSONDecoder().decode([String: String].self, from: data),
              Set(messages.keys) == Set(slots.map(\.nodeID)) else {
            throw PracticeGenerationError.invalidOutput
        }

        let links = try NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        for slot in slots {
            guard let message = messages[slot.nodeID],
                  (40...650).contains(message.count),
                  values.keys.allSatisfy({ message.contains($0) }) else {
                throw PracticeGenerationError.invalidOutput
            }

            let lower = message.lowercased()
            guard !lower.contains("http"), !lower.contains("www."),
                  !lower.contains("<think"), !message.contains("@"),
                  slot.forbiddenFragments.allSatisfy({ !lower.contains($0.lowercased()) }),
                  links.firstMatch(in: message, range: NSRange(message.startIndex..., in: message)) == nil else {
                throw PracticeGenerationError.invalidOutput
            }

            let rendered = render(message)
            guard !rendered.contains("["), !rendered.contains("]") else {
                throw PracticeGenerationError.invalidOutput
            }
        }

        return applying(messages)
    }

    private func render(_ text: String) -> String {
        values.reduce(text) { result, item in
            result.replacingOccurrences(of: item.key, with: item.value)
        }
    }

    private func applying(_ messages: [String: String]) -> StoryDefinition {
        let nodes = definition.nodes.map { node -> StoryNode in
            guard let message = messages[node.id] else { return node }
            let content: StoryContent
            let text = render(message)
            switch node.content {
            case .sms(let sender, _): content = .sms(sender: sender, text: text)
            case .email(let sender, let subject, _): content = .email(sender: sender, subject: subject, text: text)
            case .narration: content = .narration(text)
            }
            return StoryNode(id: node.id, content: content, choices: node.choices, outcome: node.outcome)
        }
        return StoryDefinition(id: definition.id, title: definition.title, firstNodeID: definition.firstNodeID, nodes: nodes)
    }
}

nonisolated enum PracticeGenerationError: LocalizedError {
    case invalidOutput

    var errorDescription: String? {
        "Nepavyko paruošti tinkamo situacijos varianto. Bandyk dar kartą arba naudok paruoštą versiją."
    }
}

extension StoryDefinition {
    func shufflingChoices() -> StoryDefinition {
        StoryDefinition(
            id: id, title: title, firstNodeID: firstNodeID,
            nodes: nodes.map {
                StoryNode(id: $0.id, content: $0.content, choices: $0.choices.shuffled(), outcome: $0.outcome)
            }
        )
    }
}
