import Foundation

enum PracticeCatalog {
    static func makeTemplate(for pattern: PracticePattern) -> PracticeStoryTemplate {
        switch pattern {
        case .parcelFee: SMSPracticeStories.parcelFee()
        case .acquaintanceTransfer: SMSPracticeStories.acquaintanceTransfer()
        case .jobDeposit: EmailPracticeStories.jobDeposit()
        case .accountNotice: EmailPracticeStories.accountNotice()
        }
    }
}
