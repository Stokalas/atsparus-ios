//
//  EmailCardView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 10/10/2026.
//


import SwiftUI

struct EmailCardView<Content: View>: View {
    let sender: String
    let subject: String
    @ViewBuilder let content: Content

    private var senderDetails: EmailSenderDetails {
        EmailSenderDetails(sender)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Image(systemName: "chevron.left")
                Text("Gautieji")
                Spacer()
                Image(systemName: "archivebox")
            }
            .font(.subheadline)
            .foregroundStyle(AppPalette.accent)
            .padding(16)

            Divider()

            VStack(alignment: .leading, spacing: 18) {
                Text(subject)
                    .font(.title3.bold())
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "person.crop.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(.secondary)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(verbatim: senderDetails.name)
                                .font(.subheadline.bold())
                                .fixedSize(horizontal: false, vertical: true)
                            Text("Kam: jums")
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        Text("10:42")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    if let address = senderDetails.address {
                        Text(verbatim: address)
                            .font(.subheadline)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityLabel("Siuntėjo adresas: \(address)")
                    }
                }

                Divider()
                content
            }
            .padding(18)
        }
        .foregroundStyle(AppPalette.primaryText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.surface)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(AppPalette.border)
        }
    }
}
