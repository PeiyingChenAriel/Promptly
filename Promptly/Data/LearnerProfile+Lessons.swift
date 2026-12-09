//
//  LearnerProfile+Lessons.swift
//  Promptly
//
//  Completed lessons and badges for the learner.
//
//  Badges: for now, every completed lesson counts as one earned badge.
//  Once the full lesson plan is in SampleData, this is the one place to
//  change to use the real badge rules (streaks, modules, milestones…).
//

import Foundation
import SwiftData

extension LearnerProfile {
    // MARK: Lessons

    /// Every finished lesson ID, without duplicates.
    var completedLessons: Set<Int> {
        Set(completedLessonIDs)
    }

    var lessonsDone: Int {
        completedLessons.count
    }

    func hasCompleted(_ lessonID: Int) -> Bool {
        completedLessonIDs.contains(lessonID)
    }

    /// Marks a lesson finished, counts today towards the streak, and saves.
    func completeLesson(_ lessonID: Int, on date: Date = .now) {
        if !hasCompleted(lessonID) {
            completedLessonIDs.append(lessonID)
        }
        // Redoing a lesson still keeps the streak going
        recordLessonDay(date)
        // Save straight away, so nothing is lost if the app is closed right after
        try? modelContext?.save()
    }

    /// How many lessons in a module are finished.
    func lessonsDone(in module: SampleData.ModuleInfo) -> Int {
        module.lessons.filter { hasCompleted($0.id) }.count
    }

    // MARK: Badges

    /// For now, one badge per completed lesson.
    var badgesEarned: Int {
        lessonsDone
    }

    /// For now, one possible badge per lesson.
    var badgesTotal: Int {
        SampleData.allLessons.count
    }

    /// A lesson's badge is earned once the lesson is finished.
    func hasEarnedBadge(forLesson lessonID: Int) -> Bool {
        hasCompleted(lessonID)
    }
}
