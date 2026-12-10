//
//  SampleStories.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import Foundation

enum SampleStories {
    static var availableStories: [StoryDefinition] {
        [parcelDelivery, BankWarningStory.definition, MarketplaceStory.definition]
    }

    static func story(for id: Int) -> StoryDefinition? {
        availableStories.first { $0.id == id }
    }

    static func sources(for id: Int) -> [LearningSource] {
        switch id {
        case 2: [OfficialSources.police, OfficialSources.response]
        case 4: [OfficialSources.police, OfficialSources.compromisedSender]
        case 6: [OfficialSources.police, OfficialSources.payments, OfficialSources.response]
        default: []
        }
    }

    static let parcelDelivery = StoryDefinition(
        id: 2,
        title: "Siuntos pristatymas",
        firstNodeID: "start",
        nodes: [
            StoryNode(
                id: "start",
                content: .sms(
                    sender: "Siuntų tarnyba",
                    text: "Jūsų siunta sulaikyta. Sumokėkite 1,29 € pristatymo mokestį, kitaip siunta bus grąžinta. Mokėjimo nuoroda pateikta šioje žinutėje."
                ),
                choices: [
                    StoryChoice(
                        id: "open-link",
                        text: "Atidaryti žinutės nuorodą",
                        nextNodeID: "payment"
                    ),
                    StoryChoice(
                        id: "wait-and-check",
                        text: "Neskubėti ir patikrinti siuntą",
                        nextNodeID: "follow-up-email"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "payment",
                content: .narration(
                    "Atsivėręs puslapis atrodo panašus į siuntų tarnybos svetainę. Jame prašoma kortelės numerio, galiojimo datos ir CVV kodo."
                ),
                choices: [
                    StoryChoice(
                        id: "enter-card",
                        text: "Įvesti kortelės duomenis",
                        nextNodeID: "unsafe-ending"
                    ),
                    StoryChoice(
                        id: "close-page",
                        text: "Uždaryti puslapį ir tikrinti oficialiai",
                        nextNodeID: "safe-ending"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "follow-up-email",
                content: .email(
                    sender: "Siuntų tarnyba <pristatymas@siuntos-mokestis.lt>",
                    subject: "Paskutinis priminimas dėl siuntos",
                    text: "Jei šiandien nesumokėsite pristatymo mokesčio, siunta bus grąžinta. Mokėjimą atlikite paspaudę šiame laiške esančią nuorodą."
                ),
                choices: [
                    StoryChoice(
                        id: "email-link",
                        text: "Spausti laiške esančią nuorodą",
                        nextNodeID: "payment"
                    ),
                    StoryChoice(
                        id: "official-app",
                        text: "Patikrinti oficialioje programėlėje",
                        nextNodeID: "safe-ending"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "safe-ending",
                content: .narration(
                    "Oficialioje siuntų tarnybos programėlėje matote, kad siunta vis dar keliauja. Jokio papildomo mokėjimo nereikia."
                ),
                choices: [],
                outcome: StoryOutcome(
                    isSafe: true,
                    title: "Saugus sprendimas",
                    explanation: "Informaciją patikrinote patys atidarę oficialų kanalą, o ne naudodami žinutėje ar laiške pateiktą nuorodą."
                )
            ),

            StoryNode(
                id: "unsafe-ending",
                content: .narration(
                    "Tai buvo sukčių siunčiamas prašymas. Nuoroda vedė į netikrą mokėjimo puslapį."
                ),
                choices: [],
                outcome: StoryOutcome(
                    isSafe: false,
                    title: "Įspėjamasis ženklas",
                    explanation: "Skubus prašymas sumokėti mažą mokestį ir pateikti kortelės duomenis yra priežastis sustoti. Siuntos būseną tikrinkite oficialiame kanale."
                )
            )
        ]
    )
}
