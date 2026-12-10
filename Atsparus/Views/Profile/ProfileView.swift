import FirebaseAuth
import SwiftUI

struct ProfileView: View {
    @Environment(AuthSession.self) private var session
    @Environment(ProgressStore.self) private var progressStore

    private var summary: LearningProgressSummary {
        LearningProgressSummary(completedIDs: progressStore.completedIDs)
    }

    private var practiceAchievementProgress: Int {
        min(progressStore.completedPracticeStories, ProgressStore.practiceStoryGoal)
    }

    var body: some View {
        Form {
            Section("Paskyra") {
                if let email = session.user?.email {
                    Text(email)
                        .textSelection(.enabled)
                } else if !session.isSignedIn {
                    Text("Mokaisi neprisijungęs. Prisijungti gali nustatymuose.")
                }
            }

            Section("Mokymosi progresas") {
                LabeledContent("Baigtos pamokų dalys", value: "\(summary.completedSections) iš \(summary.totalSections)")
                LabeledContent("Užpildyti pamokų ratukai", value: "\(summary.completedCourses) iš \(summary.totalCourses)")
                LabeledContent("Įveiktos istorijos", value: "\(summary.completedStories) iš \(summary.totalStories)")
                ProgressView(value: Double(summary.completedSections), total: Double(max(summary.totalSections, 1)))
                    .tint(AppPalette.accent)
                    .accessibilityLabel("Baigtos pamokų dalys")
                    .accessibilityValue("\(summary.completedSections) iš \(summary.totalSections)")
            }

            Section("Skyriai") {
                ForEach(summary.units) { unit in
                    VStack(alignment: .leading, spacing: 10) {
                        Text("\(unit.id) skyrius · \(unit.title)")
                            .font(.headline)
                        ProgressView(value: Double(unit.completedSections), total: Double(max(unit.totalSections, 1)))
                            .tint(AppPalette.accent)
                            .accessibilityLabel("Baigtos skyriaus pamokų dalys")
                            .accessibilityValue("\(unit.completedSections) iš \(unit.totalSections)")
                        Text("Pamokų dalys: \(unit.completedSections)/\(unit.totalSections) · Istorijos: \(unit.completedStories)/\(unit.totalStories)")
                            .font(.subheadline)
                    }
                    .padding(.vertical, 6)
                }
            }

            Section("Pasiekimai") {
                achievement("Pirmasis žingsnis", detail: "Užbaik vieną pamokos dalį.", symbol: "star.fill", earned: summary.completedSections > 0)
                achievement("Pirmoji pamoka", detail: "Užpildyk vieną pamokos ratuką.", symbol: "book.closed.fill", earned: summary.completedCourses > 0)
                achievement("Istorija įveikta", detail: "Sėkmingai užbaik vieną skyriaus istoriją.", symbol: "bubble.left.and.bubble.right.fill", earned: summary.completedStories > 0)
                achievement(
                    "Situacijų dešimtukas",
                    detail: "Įveik 10 istorijų skiltyje „Situacijos“. (\(practiceAchievementProgress)/\(ProgressStore.practiceStoryGoal))",
                    symbol: "trophy.fill",
                    earned: practiceAchievementProgress == ProgressStore.practiceStoryGoal
                )
                achievement("Kursas įveiktas", detail: "Užbaik visas pamokų dalis.", symbol: "checkmark.shield.fill", earned: summary.totalSections > 0 && summary.completedSections == summary.totalSections)
            }

            Section {
                ProgressSyncView()
            } header: {
                Text("Progreso saugojimas")
            } footer: {
                Text("Mokymosi progreso suvestinė apima skyrių pamokas ir istorijas.")
            }
        }
        .foregroundStyle(AppPalette.primaryText)
        .scrollContentBackground(.hidden)
        .background(AppPalette.background)
        .navigationTitle(session.isSignedIn ? "Profilis" : "Mano progresas")
    }

    private func achievement(_ title: String, detail: String, symbol: String, earned: Bool) -> some View {
        HStack(spacing: 12) {
            Image(systemName: symbol)
                .foregroundStyle(earned ? AppPalette.completedLesson : AppPalette.locked)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                Text(detail).font(.subheadline)
            }
            Spacer()
            Image(systemName: earned ? "checkmark.circle.fill" : "lock.fill")
                .foregroundStyle(earned ? AppPalette.success : AppPalette.locked)
                .accessibilityLabel(earned ? "Pasiekta" : "Dar nepasiekta")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack { ProfileView() }
        .environment(AuthSession())
        .environment(ProgressStore())
}
