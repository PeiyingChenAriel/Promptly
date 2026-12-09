import SwiftUI

// MARK: - Lessons
// Figma notes: LESSON LIST, Content, Question / Answer / Hints of each lesson,
// Correct answer, Image of the lesson, "Dynamic image that matches each role".

struct Lesson: Identifiable, Hashable {
    let id: Int                 // lesson number 1...15 (module grouping lives in SampleData.modules)
    let title: String
    let minutes: Int
    let steps: [LessonStep]     // Step 1 of 3, Step 2 of 3, Step 3 of 3

    var eyebrow: String { "LESSON \(id) · \(title.uppercased())" }
}

enum LessonStep: Hashable {
    case concept(ConceptContent)        // "Why roles work"
    case comparison(ComparisonContent)  // "See the difference"
    case quiz(QuizQuestion)             // "Quick check"
}

struct ConceptContent: Hashable {
    let title: String
    let body: String
    let chips: [ConceptChip]    // tappable cards around Prompty (Editor, Coach, Marker, Tutor)
    let tipTitle: String        // "Be specific, not fancy"
    let tipBody: String
}

struct ConceptChip: Hashable {
    let label: String
    let symbol: String
    let example: String
}

struct ComparisonContent: Hashable {
    let title: String
    let intro: String
    let withoutLabel: String    // "WITHOUT A ROLE"
    let withoutPrompt: String
    let withLabel: String       // "WITH A ROLE · ADDED ROLE IN QUOTES"
    let before: String          // text before the highlighted part
    let added: String           // highlighted part
    let after: String           // text after the highlighted part
    let whyTitle: String
    let whyBody: String
}

struct QuizQuestion: Identifiable, Hashable {
    let id: String
    let question: String
    let options: [QuizOption]
    let correctOptionID: String
    let successBody: String     // "Exactly right" explanation
}

struct QuizOption: Identifiable, Hashable {
    let id: String              // "A", "B", "C"
    let text: String
    var hint: String? = nil     // "Almost there" hint when this wrong answer is picked
}

// MARK: - Daily Prompt / Prompt Gym

struct DailyChallenge: Hashable {
    let scenario: String
    let focus: String
}

// MARK: - Badges
// Figma notes: Badge images, Badge names, Limited time, Streak badges, Milestone badges.

enum BadgeTier: String, CaseIterable, Hashable {
    case green, purple, winged, holo

    var name: String { rawValue.capitalized }

    /// "How badges rank · common → rarest"
    var label: String {
        switch self {
        case .green: "Learning"
        case .purple: "Habits"
        case .winged: "Epic"
        case .holo: "Legendary"
        }
    }

    var color: Color {
        switch self {
        case .green: .badgeGreen
        case .purple: .badgePurple
        case .winged: .badgeGold
        case .holo: .badgeHolo
        }
    }

    // Colour values live in Shared/Colors.swift
    var gradient: LinearGradient {
        switch self {
        case .green:
            LinearGradient(colors: [.badgeGreenLight, .badgeGreenDark], startPoint: .top, endPoint: .bottom)
        case .purple:
            LinearGradient(colors: [.badgePurpleLight, .badgePurpleDark], startPoint: .top, endPoint: .bottom)
        case .winged:
            LinearGradient(colors: [.badgeGoldLight, .badgeGoldDark], startPoint: .top, endPoint: .bottom)
        case .holo:
            LinearGradient(colors: [.badgeHoloPink, .badgeHoloBlue, .badgeHolo],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

enum BadgeCategory: String, Hashable {
    case lesson, module, streak, practice, milestone, holiday
}

/// How a badge is earned. AppState turns these into progress numbers.
enum BadgeRule: Hashable {
    case completeLesson(Int)
    case completeLessons(count: Int)
    case completeModule(Int)                                 // every lesson in this module ID
    case streakDays(Int)
    case dailyChallenges(Int)
    case practiceScore(Int)
    case lessonBeforeHour(Int)
    case lessonsDuring(start: Date, end: Date, count: Int)   // limited-time holiday badges
}

struct Badge: Identifiable, Hashable {
    let id: String
    let name: String
    let detail: String          // requirement, e.g. "Finish a lesson before 9am"
    let tier: BadgeTier
    let category: BadgeCategory
    let symbol: String          // SF Symbol placeholder until the artwork is in Assets
    let rule: BadgeRule
    var imageName: String? = nil  // add matching image to Assets to replace the placeholder
    var shortLabel: String? = nil // e.g. "1–7 Jan"
}

enum HolidayStatus: Equatable {
    case upcoming(days: Int)
    case active(daysLeft: Int)
    case ended

    var label: String {
        switch self {
        case .upcoming(let d): "STARTS IN \(d) DAY\(d == 1 ? "" : "S")"
        case .active(let d): "ON NOW · \(d) DAY\(d == 1 ? "" : "S") LEFT"
        case .ended: "ENDED"
        }
    }
}

extension Badge {
    var window: (start: Date, end: Date)? {
        if case let .lessonsDuring(start, end, _) = rule { return (start, end) }
        return nil
    }

    func holidayStatus(now: Date = .now) -> HolidayStatus? {
        guard let window else { return nil }
        let cal = Calendar.current
        let today = cal.startOfDay(for: now)
        if now < window.start {
            let days = cal.dateComponents([.day], from: today, to: window.start).day ?? 0
            return .upcoming(days: max(1, days))
        }
        if now < window.end {
            let days = cal.dateComponents([.day], from: today, to: window.end).day ?? 0
            return .active(daysLeft: max(1, days))
        }
        return .ended
    }

    var isActiveHoliday: Bool {
        if case .active = holidayStatus() { return true }
        return false
    }
}
