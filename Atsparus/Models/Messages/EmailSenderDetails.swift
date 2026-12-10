import Foundation

struct EmailSenderDetails {
    let name: String
    let address: String?

    init(_ sender: String) {
        let value = sender.trimmingCharacters(in: .whitespacesAndNewlines)
        if let opening = value.lastIndex(of: "<"),
           let closing = value.lastIndex(of: ">"), opening < closing {
            let candidate = String(value[value.index(after: opening)..<closing])
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if Self.isAddress(candidate) {
                let label = String(value[..<opening])
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                name = label.isEmpty ? "Siuntėjas" : label
                address = candidate
                return
            }
        }
        if Self.isAddress(value) {
            name = "Siuntėjas"
            address = value
        } else {
            name = value
            address = nil
        }
    }

    var domain: String? {
        address?.split(separator: "@").last.map { String($0).lowercased() }
    }

    private static func isAddress(_ value: String) -> Bool {
        let parts = value.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2
            && parts.allSatisfy { !$0.isEmpty }
            && !value.contains(where: { $0.isWhitespace || $0 == "<" || $0 == ">" })
    }
}
