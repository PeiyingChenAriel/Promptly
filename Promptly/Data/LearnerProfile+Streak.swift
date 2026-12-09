//
//  LearnerProfile+Streak.swift
//  Promptly
//
//  The day streak: how many days in a row the learner has finished a lesson.
//

import Foundation

extension LearnerProfile {
    /// Counts a day with a finished lesson towards the streak.
    /// Same day: no change. The next day: +1. After missing a day: back to 1.
    func recordLessonDay(_ date: Date = .now, calendar: Calendar = .current) {
        let today = calendar.startOfDay(for: date)

        if let last = lastLessonDay {
            let daysSince = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: today).day ?? 0
            if daysSince == 0 { return }
            streakDays = daysSince == 1 ? streakDays + 1 : 1
        } else {
            streakDays = 1
        }
        lastLessonDay = today
    }

    /// The streak to show on screen. It's still alive until the end of the day after
    /// the last lesson; after that a day was missed, so it shows 0.
    func currentStreak(on date: Date = .now, calendar: Calendar = .current) -> Int {
        guard let last = lastLessonDay else { return 0 }
        let daysSince = calendar.dateComponents([.day],
                                                from: calendar.startOfDay(for: last),
                                                to: calendar.startOfDay(for: date)).day ?? 0
        return daysSince <= 1 ? streakDays : 0
    }
}
