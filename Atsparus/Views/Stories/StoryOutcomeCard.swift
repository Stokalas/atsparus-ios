import SwiftUI

struct StoryOutcomeCard: View {
    let outcome: StoryOutcome
    let sources: [LearningSource]

    private var color: Color {
        outcome.isSafe ? AppPalette.success : AppPalette.warning
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(
                outcome.title,
                systemImage: outcome.isSafe
                    ? "checkmark.shield.fill"
                    : "exclamationmark.triangle.fill"
            )
            .font(.headline)
            .foregroundStyle(color)

            Text(outcome.explanation)
                .font(.subheadline)
                .foregroundStyle(AppPalette.primaryText)
                .fixedSize(horizontal: false, vertical: true)

            if !sources.isEmpty {
                DisclosureGroup {
                    VStack(alignment: .leading, spacing: 0) {
                        ForEach(sources) { source in
                            Link(destination: source.url) {
                                HStack(alignment: .top, spacing: 10) {
                                    Text(source.title)
                                        .fixedSize(horizontal: false, vertical: true)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    Image(systemName: "arrow.up.right.square")
                                }
                                .font(.subheadline)
                                .padding(.vertical, 10)
                                .contentShape(Rectangle())
                            }
                            .foregroundStyle(AppPalette.accent)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 8)
                    .padding(.top, 8)
                    .padding(.bottom, 6)
                } label: {
                    Label("Šaltiniai", systemImage: "book.closed")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppPalette.primaryText)
                }
                .tint(AppPalette.accent)
                .padding(14)
                .background(AppPalette.surface, in: RoundedRectangle(cornerRadius: 12))
                .overlay {
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(AppPalette.border, lineWidth: 1)
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(color.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
