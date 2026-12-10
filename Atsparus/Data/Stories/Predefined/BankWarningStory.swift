//
//  BankWarningStory.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import Foundation

enum BankWarningStory {
    static let definition = StoryDefinition(
        id: 4,
        title: "Netikras banko įspėjimas",
        firstNodeID: "start",
        nodes: [
            StoryNode(
                id: "start",
                content: .email(
                    sender: "Banko apsauga <apsauga@banko-pagalba.lt>",
                    subject: "Įtartinas prisijungimas prie jūsų paskyros",
                    text: """
                    Pastebėjome prisijungimą iš naujo įrenginio. Jei tai buvote ne jūs, per 15 minučių patvirtinkite savo tapatybę paspaudę šiame laiške esančią nuorodą. Kitu atveju prieiga prie paskyros gali būti apribota.
                    """
                ),
                choices: [
                    StoryChoice(
                        id: "open-email-link",
                        text: "Atidaryti laiško nuorodą",
                        nextNodeID: "fake-page"
                    ),
                    StoryChoice(
                        id: "open-bank-app",
                        text: "Pačiam atidaryti banko programėlę",
                        nextNodeID: "follow-up-email"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "fake-page",
                content: .narration(
                    """
                    Atsivėręs puslapis panašus į banko prisijungimo langą. Jame prašoma prisijungimo duomenų ir vienkartinio patvirtinimo kodo.
                    """
                ),
                choices: [
                    StoryChoice(
                        id: "enter-details",
                        text: "Suvesti prašomus duomenis",
                        nextNodeID: "unsafe-ending"
                    ),
                    StoryChoice(
                        id: "leave-page",
                        text: "Uždaryti puslapį ir tikrinti programėlėje",
                        nextNodeID: "safe-ending"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "follow-up-email",
                content: .email(
                    sender: "Banko apsauga <apsauga@banko-pagalba.lt>",
                    subject: "Paskutinis priminimas: patvirtinkite paskyrą",
                    text: """
                    Jūsų paskyra vis dar nepatvirtinta. Kad išvengtumėte apribojimų, nedelsdami naudokite šiame laiške pateiktą patvirtinimo nuorodą.
                    """
                ),
                choices: [
                    StoryChoice(
                        id: "open-second-link",
                        text: "Šį kartą paspausti nuorodą",
                        nextNodeID: "fake-page"
                    ),
                    StoryChoice(
                        id: "contact-bank",
                        text: "Susisiekti su banku oficialiu kanalu",
                        nextNodeID: "safe-ending"
                    )
                ],
                outcome: nil
            ),

            StoryNode(
                id: "safe-ending",
                content: .narration(
                    """
                    Banko programėlėje nėra prašymo patvirtinti prisijungimą. Įtartinas laiškas neprivertė jūsų atskleisti duomenų.
                    """
                ),
                choices: [],
                outcome: StoryOutcome(
                    isSafe: true,
                    title: "Saugus sprendimas",
                    explanation: "Net jei laiškas atrodo skubus, banko informaciją tikrinkite patys atidarę oficialią programėlę arba susisiekę su banku žinomu numeriu."
                )
            ),

            StoryNode(
                id: "unsafe-ending",
                content: .narration(
                    """
                    Tai buvo netikras banko puslapis. Įvesti prisijungimo duomenys ir kodas galėjo patekti sukčiams.
                    """
                ),
                choices: [],
                outcome: StoryOutcome(
                    isSafe: false,
                    title: "Duomenys atskleisti",
                    explanation: "Bankas neprašo el. laišku pateikti prisijungimo duomenų. Jei tai nutiktų iš tikrųjų, nedelsdami susisiekite su banku oficialiu kanalu."
                )
            )
        ]
    )
}