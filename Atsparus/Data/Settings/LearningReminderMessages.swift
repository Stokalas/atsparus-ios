enum LearningReminderMessages {
    static let title = "Atsparus"

    // One message per weekday, starting on Sunday. Edit or reorder these freely.
    static let bodies = [
        "Sukčiai repetuoja. Gal ir tu? Užteks vienos pamokos.",
        "Trys minutės šiandien gali sutaupyti daug nervų rytoj.",
        "Tavo vidinis detektyvas kviečia į trumpą treniruotę.",
        "Ne kiekviena žinutė verta paspaudimo. Šita kviečia pasimokyti.",
        "Skamba per gerai, kad būtų tiesa? Pasitreniruok atskirti.",
        "Siunta nesulaikyta. Tiesiog metas trumpai pamokai.",
        "Smegenims irgi reikia treniruotės. Pradedam nuo vienos situacijos?"
    ]

    static func body(for weekday: Int) -> String {
        guard !bodies.isEmpty else { return "Skirk kelias minutes mokymuisi." }
        return bodies[(weekday - 1) % bodies.count]
    }
}
