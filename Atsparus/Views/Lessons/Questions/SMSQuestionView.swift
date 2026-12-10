//
//  SMSQuestionView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 08/10/2026.
//


import SwiftUI

struct SMSQuestionView<Parts: View>: View {
    let sender: String
    @ViewBuilder let parts: Parts

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Image(systemName: "chevron.left")
                    .foregroundStyle(AppPalette.accent)

                Spacer()

                VStack(spacing: 4) {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(.gray)

                    Text(sender)
                        .font(.caption.weight(.medium))
                }

                Spacer()

                Image(systemName: "phone")
                    .foregroundStyle(AppPalette.accent)
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)

            Divider()

            Text("Šiandien 10:42")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .padding(.top, 18)
                .padding(.bottom, 12)

            SMSBubbleView {
                VStack(alignment: .leading, spacing: 0) {
                    parts
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity)
        .background(AppPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(AppPalette.border)
        }
    }
}
