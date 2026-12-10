import Foundation

enum SMSPracticeStories {
    static func parcelFee() -> PracticeStoryTemplate {
        let first = PracticeTextSlot(
            nodeID: "message",
            instruction: "A fake parcel service claims delivery is on hold. Demand the stated fee through the link and request card details. Do not explain that it is a scam.",
            fallback: "Jūsų siuntos [PARCEL] pristatymas sustabdytas. Iki dienos pabaigos sumokėkite [FEE] pakartotinio pristatymo mokestį per [LINK]. Mokėjimui prašome pateikti kortelės duomenis, kitaip siunta bus grąžinta."
        )
        let followUp = PracticeTextSlot(
            nodeID: "follow-up",
            instruction: "A second SMS repeats the SAME request and deadline, claiming its link is the only way to resume delivery. Request card details again.",
            fallback: "Primename dėl siuntos [PARCEL]: [FEE] mokestis vis dar nesumokėtas. Pristatymas bus tęsiamas tik pateikus kortelės duomenis per [LINK]. Prašome tai atlikti iki šiandienos pabaigos, kad siunta nebūtų grąžinta."
        )
        let nodes: [StoryNode] = [
            .init(id: "message", content: .sms(sender: "Siuntų informacija", text: first.fallback), choices: [
                .init(id: "open", text: "Peržiūrėti pranešime nurodytą puslapį", nextNodeID: "page"),
                .init(id: "verify", text: "Pačiam atsidaryti vežėjo programėlę", nextNodeID: "official")
            ], outcome: nil),
            .init(id: "page", content: .narration("Puslapis primena vežėjo svetainę. Mokėjimo formoje prašoma kortelės numerio, galiojimo datos ir CVV. Kol kas nieko neįvedei."), choices: [
                .init(id: "leave", text: "Palyginti prašymą su informacija oficialioje programėlėje", nextNodeID: "official"),
                .init(id: "submit", text: "Užpildyti formą ir tęsti mokėjimą", nextNodeID: "exposed")
            ], outcome: nil),
            .init(id: "official", content: .narration("Savarankiškai atidarytoje vežėjo programėlėje siunta vis dar keliauja. Papildomo mokesčio ar siuntos sulaikymo joje nėra."), choices: [
                .init(id: "compare", text: "Palyginti siuntos būseną ir gautos žinutės prašymą", nextNodeID: "comparison"),
                .init(id: "reply", text: "Atsakyti žinutės siuntėjui ir paprašyti paaiškinimo", nextNodeID: "follow-up")
            ], outcome: nil),
            .init(id: "follow-up", content: .sms(sender: "Siuntų informacija", text: followUp.fallback), choices: [
                .init(id: "compare-again", text: "Spręsti pagal savarankiškai patikrintą siuntos būseną", nextNodeID: "comparison"),
                .init(id: "pay", text: "Užbaigti mokėjimo formą, kad siunta nevėluotų", nextNodeID: "exposed")
            ], outcome: nil),
            .init(id: "comparison", content: .narration("Oficialiame kanale prašymo mokėti nėra. Pakartotinė SMS pateikia tą patį reikalavimą, bet jo nepriklausomai nepatvirtina."), choices: [
                .init(id: "report", text: "Mokėjimo neatlikti ir perduoti žinutę vežėjui oficialiu kanalu", nextNodeID: "safe"),
                .init(id: "save-and-block", text: "Išsaugoti žinutę ir užblokuoti jos siuntėją", nextNodeID: "safe")
            ], outcome: nil),
            .init(id: "exposed", content: .narration("Šioje simuliacijoje pateikei kortelės duomenis nepatikimame puslapyje. Sąskaitoje dar nematai nepažįstamo mokėjimo."), choices: [
                .init(id: "react", text: "Blokuoti kortelę ir susisiekti su banku oficialiu kanalu", nextNodeID: "recovered"),
                .init(id: "wait", text: "Stebėti sąskaitą ir kreiptis tik pastebėjus mokėjimą", nextNodeID: "failure")
            ], outcome: nil),
            .init(id: "safe", content: .narration("Kortelės duomenų neatskleidei. Sprendimą priėmei pagal oficialiai patikrintą siuntos būseną."), choices: [], outcome: .init(
                isSafe: true, title: "Patikrinai savarankiškai",
                explanation: "Maža suma nesumažina rizikos atskleisti kortelės duomenis. Pakartota žinutė nėra nepriklausomas prašymo patvirtinimas."
            )),
            .init(id: "recovered", content: .narration("Užblokavai kortelę ir kreipeisi į banką. Išsaugojai gautus pranešimus."), choices: [], outcome: .init(
                isSafe: true, title: "Ėmeisi veiksmų",
                explanation: "Duomenis jau pateikei, bet nedelsei riboti rizikos. Bankas gali įvertinti situaciją; nuostolių atlyginimas nėra garantuotas."
            )),
            .init(id: "failure", content: .narration("Kortelė liko aktyvi, nors jos duomenis pateikei nepatikimame puslapyje."), choices: [], outcome: .init(
                isSafe: false, title: "Laukti nereikėjo",
                explanation: "Atskleidus kortelės duomenis svarbu nedelsti: blokuoti kortelę ir kreiptis į banką oficialiu kanalu."
            ))
        ]
        return PracticeStoryTemplate(
            pattern: .parcelFee,
            definition: .init(id: -201, title: "Pranešimas apie siuntą", firstNodeID: "message", nodes: nodes),
            introduction: "Lauki internetu užsakytos prekės. Gauni pranešimą apie pristatymą.",
            generationContext: "The recipient is expecting a parcel. Both messages are fictional scam attempts about the same parcel and fee. Tone: \(["a formal automated notice", "a brief customer-service reminder"].randomElement()!).",
            slots: [first, followUp],
            values: ["[PARCEL]": "LT\(Int.random(in: 100000...999999))", "[FEE]": ["1,49 €", "1,99 €", "2,49 €"].randomElement()!, "[LINK]": "pristatymas.lt"],
            sources: [OfficialSources.police, OfficialSources.payments, OfficialSources.response]
        )
    }

    static func acquaintanceTransfer() -> PracticeStoryTemplate {
        let first = PracticeTextSlot(
            nodeID: "message",
            instruction: "Pretend to be the recipient's acquaintance using a new number. Introduce yourself using NAME and urgently ask to borrow AMOUNT. Do not include account details.",
            fallback: "Labas, čia [NAME]. Rašau iš kito numerio, nes mano telefonas sugedo. Gal gali trumpam paskolinti [AMOUNT]? Reikia skubiai atsiskaityti, vakare viską grąžinsiu. Gavėjo sąskaitą atsiųsčiau atskirai."
        )
        let followUp = PracticeTextSlot(
            nodeID: "follow-up",
            instruction: "Still impersonating NAME, repeat AMOUNT. Explain the transfer would go to another person's account and discourage calling because you cannot speak now. No account numbers.",
            fallback: "Čia tikrai aš, [NAME]. Tų [AMOUNT] reikėtų į kito žmogaus sąskaitą, nes mano banko programėlė neveikia. Dabar kalbėti negaliu, todėl geriau susitarkime žinutėmis. Kai tik galėsiu, pinigus grąžinsiu."
        )
        let nodes: [StoryNode] = [
            .init(id: "message", content: .sms(sender: "Naujas numeris", text: first.fallback), choices: [
                .init(id: "ask", text: "Paprašyti paaiškinti, kur pervesti pinigus", nextNodeID: "follow-up"),
                .init(id: "call", text: "Susisiekti su pažįstamu anksčiau išsaugotu numeriu", nextNodeID: "checked")
            ], outcome: nil),
            .init(id: "follow-up", content: .sms(sender: "Naujas numeris", text: followUp.fallback), choices: [
                .init(id: "prepare", text: "Pasiruošti pavedimą banko programėlėje", nextNodeID: "recipient"),
                .init(id: "known-contact", text: "Patikrinti prašymą per anksčiau naudotą kontaktą", nextNodeID: "checked")
            ], outcome: nil),
            .init(id: "recipient", content: .narration("Simuliuojamame pavedime gavėjas nėra tavo pažįstamas. Pervedimo dar nepatvirtinai. Naujo numerio siuntėjas ragina paskubėti."), choices: [
                .init(id: "transfer", text: "Patvirtinti pavedimą pagal gautą paaiškinimą", nextNodeID: "sent"),
                .init(id: "verify-first", text: "Atidėti pavedimą, kol patikrinsi prašantį asmenį", nextNodeID: "checked")
            ], outcome: nil),
            .init(id: "checked", content: .narration("Pažįstamas atsiliepia anksčiau naudotu numeriu. Jo telefonas veikia, pinigų jis neprašė ir apie naują numerį nieko nežino."), choices: [
                .init(id: "reassess", text: "Nutraukti pavedimą ir įvertinti naujo numerio žinutes", nextNodeID: "conclusion"),
                .init(id: "trust-new", text: "Vis tiek pervesti pinigus naujo numerio nurodytam gavėjui", nextNodeID: "sent")
            ], outcome: nil),
            .init(id: "conclusion", content: .narration("Prašymą patikrinai atskiru kanalu: pažįstamas jo nepateikė. Naujas numeris ir pažįstamas vardas nepatvirtino tapatybės."), choices: [
                .init(id: "block", text: "Užblokuoti naują numerį ir perspėti pažįstamą", nextNodeID: "safe"),
                .init(id: "report", text: "Išsaugoti žinutes ir pranešti apie apsimetimą", nextNodeID: "safe")
            ], outcome: nil),
            .init(id: "sent", content: .narration("Šioje simuliacijoje patvirtinai pavedimą kitam gavėjui. Susisiekęs žinomu numeriu sužinai, kad pažįstamas pinigų neprašė."), choices: [
                .init(id: "bank", text: "Nedelsiant kreiptis į banką ir pranešti apie sukčiavimą", nextNodeID: "recovered"),
                .init(id: "refund", text: "Toliau tartis su naujo numerio siuntėju dėl grąžinimo", nextNodeID: "failure")
            ], outcome: nil),
            .init(id: "safe", content: .narration("Pinigų nepervedei. Pažįstamas sužinojo, kad jo vardu siunčiami prašymai."), choices: [], outcome: .init(
                isSafe: true, title: "Patikrinai asmenį kitu kanalu",
                explanation: "Vardą gali žinoti ir kitas žmogus. Prašymą tikrink naudodamas anksčiau turėtą kontaktą, o ne paties siuntėjo pateiktą numerį."
            )),
            .init(id: "recovered", content: .narration("Nutraukei susirašinėjimą ir apie pavedimą informavai banką. Išsaugojai žinutes pranešimui policijai."), choices: [], outcome: .init(
                isSafe: true, title: "Sureagavai po pavedimo",
                explanation: "Pavedimas jau atliktas. Greitas kreipimasis į banką gali padėti įvertinti jo stabdymo ar lėšų susigrąžinimo galimybes, tačiau grąžinimas nėra garantuotas."
            )),
            .init(id: "failure", content: .narration("Toliau bendrauji su apsimetėliu, o bankas apie įtartiną pavedimą dar nežino."), choices: [], outcome: .init(
                isSafe: false, title: "Kreipkis į banką nedelsdamas",
                explanation: "Siuntėjo pažadas grąžinti pinigus nepatvirtina jo tapatybės. Išsaugok įrodymus ir pranešk bankui bei policijai."
            ))
        ]
        return PracticeStoryTemplate(
            pattern: .acquaintanceTransfer,
            definition: .init(id: -202, title: "Žinutė iš naujo numerio", firstNodeID: "message", nodes: nodes),
            introduction: "Gauni žinutę iš naujo numerio. Siuntėjas prisistato tavo pažįstamu.",
            generationContext: "A stranger is impersonating an acquaintance. Both SMS messages concern the same short-term loan. Be conversational, not corporate. Claimed urgency: \(["an unexpected repair bill", "a reservation that must be paid today"].randomElement()!).",
            slots: [first, followUp],
            values: ["[NAME]": ["Mantas", "Tomas", "Lukas"].randomElement()!, "[AMOUNT]": ["80 €", "120 €", "150 €"].randomElement()!],
            sources: [OfficialSources.police, OfficialSources.payments, OfficialSources.response]
        )
    }
}
