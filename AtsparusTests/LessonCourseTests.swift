import Testing
@testable import Atsparus

@MainActor
struct LessonCourseTests {
    private let sections = [
        LessonDefinition(id: 11, title: "First section", steps: []),
        LessonDefinition(id: 12, title: "Second section", steps: []),
        LessonDefinition(id: 13, title: "Review", steps: [])
    ]

    @Test
    func sectionsUnlockInOrder() {
        let course = LessonCourse(id: 1, title: "Sample course", sections: sections)

        #expect(course.lessonToOpen(completedIDs: [])?.id == 11)
        #expect(course.isUnlocked(11, completedIDs: []))
        #expect(!course.isUnlocked(12, completedIDs: []))

        let completedIDs: Set<Int> = [11, 99]
        #expect(course.lessonToOpen(completedIDs: completedIDs)?.id == 12)
        #expect(course.isUnlocked(12, completedIDs: completedIDs))
        #expect(!course.isUnlocked(13, completedIDs: completedIDs))
        #expect(course.progress(in: completedIDs) == 1.0 / 3.0)

        #expect(course.lessonToOpen(completedIDs: [11, 12])?.id == 13)
        #expect(course.isUnlocked(13, completedIDs: [11, 12]))
    }

    @Test
    func completedCourseOpensItsReviewWhenAvailable() {
        let withReview = LessonCourse(id: 1, title: "Sample course", sections: sections, reviewLessonID: 13)
        let withoutReview = LessonCourse(id: 2, title: "No review", sections: sections)
        let completedIDs: Set<Int> = [11, 12, 13]

        #expect(withReview.progress(in: completedIDs) == 1)
        #expect(withReview.lessonToOpen(completedIDs: completedIDs)?.id == 13)
        #expect(withoutReview.lessonToOpen(completedIDs: completedIDs) == nil)
    }

    @Test
    func emptyCourseHasNoProgressOrUnlockedSections() {
        let course = LessonCourse(id: 1, title: "Empty course", sections: [])

        #expect(course.progress(in: [11]) == 0)
        #expect(course.lessonToOpen(completedIDs: [11]) == nil)
        #expect(!course.isUnlocked(11, completedIDs: [11]))
    }
}
