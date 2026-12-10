import SwiftUI

struct HomeStatusBar: View {
    let completedSections: Int
    let completedStories: Int

    var body: some View {
        ZStack {
            Text("Atsparus")
                .font(.title2.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(AppPalette.accent)

            HStack {
                Label("\(completedSections)", systemImage: "book.closed.fill")
                    .foregroundStyle(AppPalette.warning)
                    .accessibilityLabel("Baigtos pamokų dalys: \(completedSections)")

                Spacer()

                Label("\(completedStories)", systemImage: "checkmark.shield.fill")
                    .foregroundStyle(AppPalette.accent)
                    .accessibilityLabel("Įveiktos istorijos: \(completedStories)")
            }
            .font(.system(size: 18))
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.vertical, 16)
        .background(AppPalette.surface)
    }
}

#Preview {
    HomeStatusBar(completedSections: 3, completedStories: 1)
}
