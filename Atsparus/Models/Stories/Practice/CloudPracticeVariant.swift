// The online function uses these IDs to keep generated messages consistent
// with the facts learners discover through independent verification.
struct CloudPracticeVariant {
    let id: String
    let verificationNode: String
    let verification: String

    static func options(for pattern: PracticePattern) -> [CloudPracticeVariant] {
        switch pattern {
        case .parcelFee:
            [
                .init(
                    id: "inTransit",
                    verificationNode: "official",
                    verification: "Savarankiškai atidarytoje vežėjo programėlėje matai, kad siunta dar kelyje. Pristatymas nesustabdytas, papildomo mokesčio nėra."
                ),
                .init(
                    id: "pickupReady",
                    verificationNode: "official",
                    verification: "Savarankiškai atidarytoje vežėjo programėlėje matai, kad siunta jau paštomate. Ją gali atsiimti įprastai, papildomo mokesčio nėra."
                ),
                .init(
                    id: "unknownReference",
                    verificationNode: "official",
                    verification: "Vežėjo programėlė žinutėje nurodyto siuntos numerio neranda. Savo užsakymą randi pagal kitą numerį iš užsakymo patvirtinimo. Papildomo mokesčio jame nėra."
                )
            ]
        case .acquaintanceTransfer:
            [
                .init(
                    id: "numberUnchanged",
                    verificationNode: "checked",
                    verification: "Paskambini anksčiau išsaugotu numeriu. Pažįstamas atsiliepia ir patvirtina, kad numerio nekeitė ir pinigų neprašė."
                ),
                .init(
                    id: "sharedDetail",
                    verificationNode: "checked",
                    verification: "Pažįstamas atsiliepia išsaugotu numeriu. Žinutėje minima tikra aplinkybė iš jūsų ankstesnio pokalbio, bet jis patvirtina, kad pinigų neprašė."
                )
            ]
        case .jobDeposit:
            [
                .init(
                    id: "noListing",
                    verificationNode: "official",
                    verification: "Savarankiškai rastais įmonės kontaktais sužinai, kad tokia atranka nevyksta. Įmonė laiško nesiuntė ir užstato neprašo."
                ),
                .init(
                    id: "realListing",
                    verificationNode: "official",
                    verification: "Oficialiame įmonės puslapyje randi tikrą skelbimą apie tas pareigas. Susisiekęs su įmone sužinai, kad laiško ji nesiuntė, o atrankoje jokio užstato nėra."
                )
            ]
        case .accountNotice:
            [
                .init(
                    id: "newBrowser",
                    verificationNode: "activity",
                    verification: "Atidarai paskyros aktyvumą savarankiškai. Nauja sesija pradėta tuo metu, kai pirmą kartą šią paslaugą atidarei kitoje savo kompiuterio naršyklėje."
                ),
                .init(
                    id: "returningBrowser",
                    verificationNode: "activity",
                    verification: "Atidarai paskyros aktyvumą savarankiškai. Nauja sesija pradėta tavo įprastoje naršyklėje, kai šiandien į paskyrą prisijungei po ankstesnio atsijungimo."
                )
            ]
        }
    }
}
