import Foundation

enum MarketplaceStory {
    static let definition = StoryDefinition(
        id: 6, title: "Sandoris skelbimų portale", firstNodeID: "buyer",
        nodes: [
            .init(id: "buyer", content: .sms(sender: "Pirkėjas", text: "Prekę imu. Užsakysiu pristatymą ir apmokėsiu dabar. Mokėjimo patvirtinimą atsiųsiu el. paštu, o tada galėsite atiduoti prekę kurjeriui."), choices: [
                .init(id: "receipt", text: "Peržiūrėti atsiųstą mokėjimo patvirtinimą", nextNodeID: "email"),
                .init(id: "balance", text: "Pačiam patikrinti, ar mokėjimas gautas", nextNodeID: "account")
            ], outcome: nil),
            .init(id: "email", content: .email(sender: "Mokėjimų informacija <patvirtinimai@mokejimo-patvirtinimas.lt>", subject: "Mokėjimas laukia patvirtinimo", text: "Pirkėjo mokėjimas rezervuotas. Kad pinigai būtų įskaityti, atidarykite patvirtinimo formą ir pateikite kortelės numerį, galiojimo datą bei CVV. Po patvirtinimo bus galima išsiųsti prekę."), choices: [
                .init(id: "check", text: "Patikrinti pinigų gavimą savo banko programėlėje", nextNodeID: "account"),
                .init(id: "form", text: "Pateikti prašomus kortelės duomenis formoje", nextNodeID: "exposed")
            ], outcome: nil),
            .init(id: "account", content: .narration("Pats atidarai banko programėlę. Mokėjimo nėra. Pirkėjas rašo, kad pavedimas jau padarytas, ir ragina prekę perduoti nelaukiant."), choices: [
                .init(id: "wait", text: "Prekę perduoti tik nepriklausomai patvirtinus apmokėjimą", nextNodeID: "safe"),
                .init(id: "send", text: "Perduoti prekę pagal atsiųstą patvirtinimą", nextNodeID: "lost-item")
            ], outcome: nil),
            .init(id: "exposed", content: .narration("Šioje simuliacijoje pateikei kortelės duomenis. Pinigų gavimas vis dar nepatvirtintas."), choices: [
                .init(id: "block", text: "Blokuoti kortelę ir susisiekti su banku", nextNodeID: "recovered"),
                .init(id: "continue", text: "Toliau vykdyti siuntėjo nurodymus", nextNodeID: "unsafe")
            ], outcome: nil),
            .init(id: "safe", content: .narration("Prekės neatidavei, kortelės duomenų neatskleidei. Pinigų gavimą tikrinai savo paskyroje."), choices: [], outcome: .init(
                isSafe: true, title: "Patikrinai apmokėjimą",
                explanation: "Laiškas ar mokėjimo ekrano kopija neįrodo, kad pinigai gauti. Siuntėjo pateiktoje formoje neatskleisk kortelės duomenų tariamam pinigų gavimui patvirtinti."
            )),
            .init(id: "recovered", content: .narration("Užblokavai kortelę ir apie situaciją informavai banką. Išsaugojai susirašinėjimą."), choices: [], outcome: .init(
                isSafe: true, title: "Sureagavai į duomenų atskleidimą",
                explanation: "Kortelės duomenys jau atskleisti, tačiau nedelsei riboti rizikos. Pranešk ir policijai; galimų nuostolių atlyginimas nėra garantuotas."
            )),
            .init(id: "lost-item", content: .narration("Prekę perdavei, nors mokėjimo savo sąskaitoje nepatvirtinai."), choices: [], outcome: .init(
                isSafe: false, title: "Patvirtinimo paveikslėlio nepakako",
                explanation: "Prieš perduodamas prekę nepriklausomai patikrink apmokėjimą. Išsaugok susirašinėjimą ir pranešk apie įtartiną sandorį platformai bei policijai."
            )),
            .init(id: "unsafe", content: .narration("Kortelės duomenys pateikti nepatikimam siuntėjui, o mokėjimas vis dar nepatvirtintas."), choices: [], outcome: .init(
                isSafe: false, title: "Svarbu sustoti ir kreiptis į banką",
                explanation: "Nutrauk bendravimą, blokuok kortelę ir susisiek su banku oficialiu kanalu. Siuntėjo pažadas įskaityti pinigus nepatvirtina jo tapatybės."
            ))
        ]
    )
}
