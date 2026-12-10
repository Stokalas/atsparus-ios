enum Lessons {
    static let courses: [LessonCourse] =
        UnitOneLessons.courses + UnitTwoLessons.courses

    static var lessons: [LessonDefinition] {
        courses.flatMap(\.sections)
    }

    static func course(for nodeID: Int) -> LessonCourse? {
        courses.first { $0.id == nodeID }
    }

    static func course(containing sectionID: Int) -> LessonCourse? {
        courses.first { course in
            course.sections.contains { $0.id == sectionID }
        }
    }

    static func lesson(for sectionID: Int) -> LessonDefinition? {
        lessons.first { $0.id == sectionID }
    }
}
