//
//  UnitHeader.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//


import SwiftUI

struct UnitHeader: View {
    let unit: Unit

    var body: some View {
        VStack(spacing: 5) {
            Text("\(unit.number) SKYRIUS")
                .font(.caption.bold())
                .tracking(2)
                .foregroundStyle(AppPalette.accent)

            Text(unit.title)
                .font(.title3.bold())

            Text(unit.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .multilineTextAlignment(.center)
        .padding(.bottom, 6)
    }
}
