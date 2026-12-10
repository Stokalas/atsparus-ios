import Foundation

/// Counts only current catalogue items; retired IDs and AI practice are excluded.
struct LearningProgressSummary {
    let completedSections: Int
    let totalSections: Int
    let completedCourses: Int
    let totalCourses: Int
    let completedStories: Int
    let totalStories: Int
    let units: [UnitProgressSummary]

    init(completedIDs: Set<Int>) {
        let courses = Lessons.courses
        completedSections = Lessons.lessons.filter { completedIDs.contains($0.id) }.count
        totalSections = Lessons.lessons.count
        completedCourses = courses.filter { $0.progress(in: completedIDs) == 1 }.count
        totalCourses = courses.count
        completedStories = SampleStories.availableStories.filter { completedIDs.contains($0.id) }.count
        totalStories = SampleStories.availableStories.count
        units = Curriculum.units.map { unit in
            let sections = unit.lessons.compactMap { Lessons.course(for: $0.id) }.flatMap(\.sections)
            let storyIDs = unit.lessons.filter {
                $0.kind == .story && SampleStories.story(for: $0.id) != nil
            }.map(\.id)
            return UnitProgressSummary(
                id: unit.number,
                title: unit.title,
                completedSections: sections.filter { completedIDs.contains($0.id) }.count,
                totalSections: sections.count,
                completedStories: storyIDs.filter { completedIDs.contains($0) }.count,
                totalStories: storyIDs.count
            )
        }
    }
}

struct UnitProgressSummary: Identifiable {
    let id: Int
    let title: String
    let completedSections: Int
    let totalSections: Int
    let completedStories: Int
    let totalStories: Int
}
