//
//  StoryMessageView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import SwiftUI

struct StoryMessageView: View {
    let content: StoryContent

    var body: some View {
        switch content {
        case let .sms(sender, text):
            VStack(alignment: .leading, spacing: 8) {
                Text(sender)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(AppPalette.primaryText)

                SMSBubbleView(bubbleColor: AppPalette.storyIncomingSMS) {
                    Text(text)
                        .foregroundStyle(AppPalette.primaryText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

        case let .email(sender, subject, text):
            EmailCardView(sender: sender, subject: subject) {
                Text(text)
                    .foregroundStyle(AppPalette.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

        case let .narration(text):
            Text(text)
                .font(.body)
                .foregroundStyle(AppPalette.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(18)
                .background(AppPalette.surface)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }
}
