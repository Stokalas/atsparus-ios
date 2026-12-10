import Foundation

enum EmailPracticeStories {
    static func jobDeposit() -> PracticeStoryTemplate {
        let officialDomain = "darbostudija.lt"
        let senderDomain = "darbostudija-atranka.lt"
        let sender = "Atrankos skyrius <atranka@\(senderDomain)>"
        let first = PracticeTextSlot(
            nodeID: "email",
            instruction: "A fake recruiter offers ROLE work and requests FEE as an equipment deposit via LINK before a contract is signed. Use a professional tone. Do not include actual company names.",
            fallback: "Siūlome [ROLE] pareigas nuotoliniu būdu. Prieš pasirašant sutartį reikia sumokėti [FEE] įrangos užstatą per [LINK]. Taip rezervuosime darbo priemones, o pirmą darbo dieną užstatas bus grąžintas."
        )
        let followUp = PracticeTextSlot(
            nodeID: "follow-up",
            instruction: "Follow up on the same ROLE and FEE. Claim a professional-looking draft contract proves the offer, and repeat LINK for the equipment deposit before signing. No additional amounts or guarantees beyond the claimed refund.",
            fallback: "Dėl [ROLE] pozicijos atsiuntėme sutarties projektą. Kad galėtume paruošti įrangą, [FEE] užstatą sumokėkite per [LINK] dar prieš pasirašymą. Dokumente pateikta užstato grąžinimo tvarka, todėl kviečiame neatidėlioti kito žingsnio."
        )
        let nodes: [StoryNode] = [
            .init(id: "email", content: .email(sender: sender, subject: "Pasiūlymas dirbti nuotoliniu būdu", text: first.fallback), choices: [
                .init(id: "documents", text: "Paprašyti sutarties projekto ir užstato sąlygų", nextNodeID: "follow-up"),
                .init(id: "independent", text: "Rasti įmonės kontaktus savarankiškai ir patikrinti atranką", nextNodeID: "official")
            ], outcome: nil),
            .init(id: "follow-up", content: .email(sender: sender, subject: "Kitas atrankos žingsnis", text: followUp.fallback), choices: [
                .init(id: "read", text: "Palyginti siuntėjo adresą su domenu \(officialDomain)", nextNodeID: "terms"),
                .init(id: "contact", text: "Patikrinti pasiūlymą per savarankiškai rastus kontaktus", nextNodeID: "official")
            ], outcome: nil),
            .init(id: "terms", content: .narration("Siuntėjo adresas baigiasi @\(senderDomain), o tau žinomas įmonės domenas yra \(officialDomain). Sutarties projektą su logotipu pateikė tas pats siuntėjas. Panašus domenas gali klaidinti; neatitikimą reikia patikrinti nepriklausomai."), choices: [
                .init(id: "pay", text: "Sumokėti užstatą pagal atsiųstą projektą", nextNodeID: "paid"),
                .init(id: "verify", text: "Prieš mokėjimą patikrinti, ar įmonė tikrai vykdo šią atranką", nextNodeID: "official")
            ], outcome: nil),
            .init(id: "official", content: .narration("Per savarankiškai rastą oficialų kontaktą įmonė patvirtina: šios atrankos nevykdo ir užstato už įrangą neprašo. Gauto laiško siuntėjas jai neatstovauja."), choices: [
                .init(id: "compare", text: "Palyginti patvirtintą informaciją su laiško reikalavimais", nextNodeID: "comparison"),
                .init(id: "trust-document", text: "Sumokėti užstatą, nes sutarties projektas atrodo oficialus", nextNodeID: "paid")
            ], outcome: nil),
            .init(id: "comparison", content: .narration("Nepriklausomai gauta informacija prieštarauja laiškui. Dokumento išvaizda siuntėjo įgaliojimų nepatvirtino."), choices: [
                .init(id: "report", text: "Atsisakyti mokėjimo ir pranešti apie apsimetimą", nextNodeID: "safe"),
                .init(id: "stop", text: "Nutraukti bendravimą ir išsaugoti pasiūlymo kopiją", nextNodeID: "safe")
            ], outcome: nil),
            .init(id: "paid", content: .narration("Šioje simuliacijoje sumokėjai užstatą. Įmonė patvirtino, kad pasiūlymas ne jos. Laiško siuntėjas dabar siūlo pinigus grąžinti tik po papildomo mokėjimo."), choices: [
                .init(id: "bank", text: "Daugiau nemokėti ir nedelsiant kreiptis į banką", nextNodeID: "recovered"),
                .init(id: "another-fee", text: "Atlikti siuntėjo siūlomą papildomą mokėjimą", nextNodeID: "failure")
            ], outcome: nil),
            .init(id: "safe", content: .narration("Užstato nesumokėjai. Pasiūlymą patikrinai per kontaktą, kurio nepateikė pats laiško siuntėjas."), choices: [], outcome: .init(
                isSafe: true, title: "Patikrinai pasiūlymo kilmę",
                explanation: "Siuntėjo pavadinimą galima nukopijuoti. Domenas \(senderDomain) skiriasi nuo \(officialDomain). Tai buvo priežastis patikrinti pasiūlymą, o ne vienintelė išvada: siuntėjo įgaliojimus patikrinai nepriklausomu kanalu."
            )),
            .init(id: "recovered", content: .narration("Nutraukei mokėjimus, kreipeisi į banką ir išsaugojai susirašinėjimą pranešimui policijai."), choices: [], outcome: .init(
                isSafe: true, title: "Sustojai po pirmojo mokėjimo",
                explanation: "Pinigus jau pervedei, bet nepasidavei naujam reikalavimui. Bankas gali įvertinti mokėjimo sustabdymo ar lėšų susigrąžinimo galimybes; grąžinimas nėra garantuotas."
            )),
            .init(id: "failure", content: .narration("Atlikai dar vieną mokėjimą tam pačiam nepatvirtintam siuntėjui. Jo pažadas grąžinti užstatą liko nepatikrintas."), choices: [], outcome: .init(
                isSafe: false, title: "Papildomas mokėjimas nepatvirtina grąžinimo",
                explanation: "Nustok mokėti ir kreipkis į banką oficialiu kanalu. Išsaugok susirašinėjimą bei mokėjimų informaciją ir pranešk policijai."
            ))
        ]
        return PracticeStoryTemplate(
            pattern: .jobDeposit,
            definition: .init(id: -203, title: "Darbo pasiūlymas", firstNodeID: "email", nodes: nodes),
            introduction: "Ieškai darbo nuotoliniu būdu. Įmonę „Darbo studija“ jau buvai radęs adresu \(officialDomain). Dabar gauni laišką apie atranką ir pasiūlymo sąlygas.",
            generationContext: "Both emails are a fictional recruitment scam requesting the same equipment deposit before signing. Tone: \(["polite and administrative", "encouraging but insistent"].randomElement()!). Keep the deposit purpose consistent.",
            slots: [first, followUp],
            values: ["[ROLE]": ["turinio administratoriaus", "klientų konsultanto", "duomenų tvarkytojo"].randomElement()!, "[FEE]": ["45 €", "60 €", "75 €"].randomElement()!, "[LINK]": "atranka.lt"],
            sources: [OfficialSources.police, OfficialSources.payments, OfficialSources.response]
        )
    }

    static func accountNotice() -> PracticeStoryTemplate {
        let service = [
            (name: "Mokymosi erdvė", domain: "mokymosi-erdve.lt"),
            (name: "Skaitymo klubas", domain: "skaitymo-klubas.lt")
        ].randomElement()!
        let sender = "Paskyros pranešimai <pranesimai@\(service.domain)>"
        let forbidden = ["slaptažod", "kortel", "kodą", "nuorod", "sumok", "skub", "garantuot"]
        let first = PracticeTextSlot(
            nodeID: "email",
            instruction: "This is a genuine routine sign-in notification for SERVICE from DEVICE. It reports a sign-in only. Do not ask for action, personal data, codes, passwords, or payments; do not include links or urgency. Do not announce that the email is trustworthy.",
            fallback: "Jūsų paskyroje [SERVICE] užfiksuotas prisijungimas naudojant [DEVICE]. Šis pranešimas automatiškai siunčiamas paskyros savininkui apie naują naršyklės sesiją. Pranešime pateikiama prisijungimo informacija, atskiro atsakymo į laišką nereikia.",
            forbiddenFragments: forbidden
        )
        let followUp = PracticeTextSlot(
            nodeID: "follow-up",
            instruction: "An automatic reply repeats the same sign-in information for SERVICE and DEVICE and says replies are not monitored. It provides no new independent verification. No links, requests, instructions, secrets, payments, urgency, or statements about trustworthiness.",
            fallback: "Tai automatinis atsakymas į laišką apie [SERVICE] paskyros prisijungimą. Pranešime nurodyta naršyklės sesija: [DEVICE]. Šio pašto dėžutės atsakymai nėra stebimi, todėl atskiro darbuotojo atsakymo į šį susirašinėjimą nebus.",
            forbiddenFragments: forbidden
        )
        let nodes: [StoryNode] = [
            .init(id: "email", content: .email(sender: sender, subject: "Naujas prisijungimas", text: first.fallback), choices: [
                .init(id: "activity", text: "Pačiam atidaryti paskyrą ir patikrinti prisijungimų istoriją", nextNodeID: "activity"),
                .init(id: "reply", text: "Atsakyti į laišką ir paklausti, ar jis tikras", nextNodeID: "follow-up")
            ], outcome: nil),
            .init(id: "follow-up", content: .email(sender: sender, subject: "Automatinis atsakymas", text: followUp.fallback), choices: [
                .init(id: "check", text: "Patikrinti paskyros aktyvumą savarankiškai", nextNodeID: "activity"),
                .init(id: "appearance", text: "Spręsti apie laišką vien pagal jo išvaizdą ir atsakymą", nextNodeID: "unverified")
            ], outcome: nil),
            .init(id: "unverified", content: .narration("Automatinis atsakymas tik pakartojo laiško informaciją. Paskyros prisijungimų istorijos dar nepatikrinai."), choices: [
                .init(id: "verify-now", text: "Pačiam atidaryti paskyros aktyvumo nustatymus", nextNodeID: "activity"),
                .init(id: "assume", text: "Laiško tikrumą laikyti įrodytu vien dėl gauto atsakymo", nextNodeID: "unverified-ending")
            ], outcome: nil),
            .init(id: "activity", content: .narration("Savarankiškai atidarai paskyros nustatymus. Aktyvumo sąraše yra prisijungimas iš tavo ką tik naudoto kompiuterio ir naršyklės."), choices: [
                .init(id: "compare", text: "Palyginti prisijungimo laiką ir įrenginį su savo veiksmais", nextNodeID: "matched"),
                .init(id: "sessions", text: "Patikrinti, ar sąraše yra kitų neatpažįstamų sesijų", nextNodeID: "matched")
            ], outcome: nil),
            .init(id: "matched", content: .narration("Laikas ir įrenginys sutampa su tavo prisijungimu. Kitų neatpažįstamų sesijų nėra. Laiškas neprašė nieko pateikti ar sumokėti."), choices: [
                .init(id: "keep", text: "Atpažinti savo prisijungimą ir palikti saugumo pranešimus įjungtus", nextNodeID: "safe"),
                .init(id: "disable", text: "Išjungti visus saugumo pranešimus, nes tokie laiškai visada yra apgaulė", nextNodeID: "overreaction")
            ], outcome: nil),
            .init(id: "safe", content: .narration("Šį kartą gavai tikrą pranešimą apie savo prisijungimą. Jį įvertinai pagal paskyros aktyvumą, o ne vien laiško išvaizdą."), choices: [], outcome: .init(
                isSafe: true, title: "Įvertinai aplinkybes",
                explanation: "Ne kiekvienas saugumo pranešimas yra sukčiavimas. Siuntėjo domenas sutampa su žinomu paslaugos domenu, bet vien jo nepakanka: informaciją patvirtinai pats atidaręs paskyrą ir palyginęs ją su savo veiksmais."
            )),
            .init(id: "unverified-ending", content: .narration("Šioje situacijoje pranešimas buvo tikras, bet pasirinktas patikrinimo būdas jo kilmės neįrodė. Duomenų neatskleidei."), choices: [], outcome: .init(
                isSafe: false, title: "Atsakymas nėra nepriklausomas patvirtinimas",
                explanation: "Svarbus ir pats patikrinimo būdas: kitą kartą panašiai atsakyti galėtų ir apsimetėlis. Paskyros aktyvumą tikrink savarankiškai atidaręs paslaugą."
            )),
            .init(id: "overreaction", content: .narration("Pranešimas atitiko tavo tikrą prisijungimą. Išjungęs visus įspėjimus ateityje galėtum nepastebėti svarbaus paskyros aktyvumo."), choices: [], outcome: .init(
                isSafe: false, title: "Saugumo pranešimai gali būti naudingi",
                explanation: "Įvertink pranešimą pagal faktus ir prašomus veiksmus. Vien saugumo tema nereiškia, kad laiškas yra sukčiavimas."
            ))
        ]
        return PracticeStoryTemplate(
            pattern: .accountNotice,
            definition: .init(id: -204, title: "Pranešimas apie paskyrą", firstNodeID: "email", nodes: nodes),
            introduction: "Prieš kelias minutes prisijungei prie paslaugos „\(service.name)“ savo kompiuteryje. Žinomas paslaugos adresas: \(service.domain). Dabar gauni el. laišką apie paskyros aktyvumą.",
            generationContext: "Both emails are GENUINE routine notifications, not scams. The user has just signed in on their own computer. Describe only that event. Keep the tone neutral and informational.",
            slots: [first, followUp],
            values: ["[SERVICE]": service.name, "[DEVICE]": ["Chrome / macOS", "Safari / macOS", "Edge / Windows"].randomElement()!],
            sources: [OfficialSources.police, OfficialSources.compromisedSender]
        )
    }
}
