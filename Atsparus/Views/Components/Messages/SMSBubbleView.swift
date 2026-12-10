//
//  SMSBubbleView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import SwiftUI

struct SMSBubbleView<Content: View>: View {
    let bubbleColor: Color
    let content: Content

    init(
        bubbleColor: Color = AppPalette.messageBubble,
        @ViewBuilder content: () -> Content
    ) {
        self.bubbleColor = bubbleColor
        self.content = content()
    }

    var body: some View {
        HStack(alignment: .bottom) {
            content
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(bubbleColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))

            Spacer(minLength: 35)
        }
    }
}
