//
//  HomeView.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 28/09/2026.
//

import SwiftUI

struct HomeView: View {
    @Environment(ProgressStore.self) private var progressStore

    @State private var activeLesson: LessonDefinition?
    @State private var selectedStory: Lesson?

    var body: some View {
        VStack(spacing: 0) {
            let summary = LearningProgressSummary(completedIDs: progressStore.completedIDs)
            HomeStatusBar(
                completedSections: summary.completedSections,
                completedStories: summary.completedStories
            )

            ScrollView {
                LazyVStack(spacing: 34) {
                    ForEach(Curriculum.units) { unit in
                        VStack(spacing: 20) {
                            UnitHeader(unit: unit)

                            ForEach(unit.lessons) { node in
                                let course = Lessons.course(
                                    for: node.id
                                )

                                LessonNode(
                                    lesson: progressStore.applying(to: node),
                                    progressLabel: course.map {
                                        "\($0.completedSectionCount(in: progressStore.completedIDs))/\($0.sections.count)"
                                    }
                                ) {
                                    if let course {
                                        activeLesson = course.lessonToOpen(
                                            completedIDs: progressStore.completedIDs
                                        )
                                    } else if node.kind == .story {
                                        selectedStory = node
                                    }
                                }
                                .offset(x: node.horizontalOffset)
                            }
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 24)
                .padding(.bottom, 40)
            }
        }
        .background(AppPalette.background)
        .sheet(item: $activeLesson) { lesson in
            LessonPlayerView(lesson: lesson)
                .id(lesson.id)
                .presentationDetents([.large])
        }
        .sheet(item: $selectedStory) { story in
            if let definition = SampleStories.story(for: story.id) {
                StoryPlayerView(
                    story: definition,
                    sources: SampleStories.sources(for: story.id),
                    onCompletion: {
                        progressStore.completeStory(story.id)
                    },
                    onClose: {
                        selectedStory = nil
                    }
                )
                .presentationDetents([.large])
            }
        }
    }
}

#Preview {
    HomeView()
        .environment(ProgressStore())
}
