//
//  EmailQuestionView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

struct EmailQuestionView<Parts: View>: View {
    let sender: String
    let subject: String
    @ViewBuilder let parts: Parts

    var body: some View {
        EmailCardView(sender: sender, subject: subject) {
            VStack(alignment: .leading, spacing: 12) {
                parts
            }
        }
    }
}
