import Foundation

enum PracticeFamily: String, Codable {
    case sms
    case email
}

enum PracticePattern: String, CaseIterable, Identifiable, Codable {
    case parcelFee
    case acquaintanceTransfer
    case jobDeposit
    case accountNotice

    var id: String { rawValue }

    var family: PracticeFamily {
        switch self {
        case .parcelFee, .acquaintanceTransfer: .sms
        case .jobDeposit, .accountNotice: .email
        }
    }
}
