//
//  LearnerProfile.swift
//  Promptly
//
//  The person using the app: their name, email, when they joined, and their
//  saved progress. Stored on the phone with SwiftData, so everything stays
//  after the app is closed and opened again.
//
//  The logic lives in separate files next to this one:
//    • LearnerProfile+Account.swift – signing in and out
//    • LearnerProfile+Lessons.swift – completed lessons and badges
//    • LearnerProfile+Streak.swift  – the day streak
//
//  Screens read the current profile with:
//      @Environment(LearnerProfile.self) private var learner
//  (LearnerProfileRoot in CurrentLearner.swift provides it.)
//

import Foundation
import SwiftData

@Model
final class LearnerProfile {
    // MARK: Who they are (editable on the Account page)
    var name: String
    var email: String
    var joinedAt: Date
    /// False after signing out; the Account page then shows the sign-in form.
    var isSignedIn: Bool = true

    // MARK: Saved progress
    /// IDs of every finished lesson (1…15, see SampleData).
    var completedLessonIDs: [Int]
    /// Days in a row with at least one finished lesson.
    var streakDays: Int
    /// The last day a lesson was finished, used to keep or reset the streak.
    var lastLessonDay: Date?

    init(name: String = "Jess Morgan",
         email: String = "jess.morgan@uni.edu.au",
         joinedAt: Date = .now) {
        self.name = name
        self.email = email
        self.joinedAt = joinedAt
        self.completedLessonIDs = []
        self.streakDays = 0
        self.lastLessonDay = nil
    }

    /// "Jess" from "Jess Morgan", for the Home greeting.
    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
