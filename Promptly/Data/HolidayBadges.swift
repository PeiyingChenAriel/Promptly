//
//  HolidayBadges.swift
//  Promptly
//
//  The limited-time holiday badges shown on the Awards page.
//  Dates and requirements are placeholders until the holiday plan is final.
//  Collecting them isn't tracked yet, so "Collected" stays empty for now.
//

import Foundation

struct HolidayBadge: Identifiable {
    /// Image name without "-earned" / "-locked", e.g. "badge-holiday-christmas-2026"
    let id: String
    let name: String
    /// Short date shown on the tile, e.g. "25 Dec"
    let dateLabel: String
    let requirement: String
    let startDate: Date

    var earnedImage: String { "\(id)-earned" }
    var lockedImage: String { "\(id)-locked" }

    /// "Starts in 16 days", "Starts tomorrow" or "On now"
    func startsLabel(from now: Date = .now, calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day],
                                           from: calendar.startOfDay(for: now),
                                           to: calendar.startOfDay(for: startDate)).day ?? 0
        switch days {
        case ..<1: return "On now"
        case 1:    return "Starts tomorrow"
        default:   return "Starts in \(days) days"
        }
    }
}

enum HolidayBadges {
    private static func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day)) ?? .now
    }

    /// The next holiday, shown on the big tile.
    static let upNext = HolidayBadge(
        id: "badge-holiday-christmas-2026", name: "Christmas 2026", dateLabel: "25 Dec",
        requirement: "Finish a lesson over Christmas", startDate: date(2026, 12, 25))

    /// The holidays after that, in order.
    static let comingUp: [HolidayBadge] = [
        HolidayBadge(id: "badge-holiday-new-year-2027", name: "New Year 2027", dateLabel: "1–7 Jan",
                     requirement: "Finish a lesson in the first week", startDate: date(2027, 1, 1)),
        HolidayBadge(id: "badge-holiday-easter-2027", name: "Easter 2027", dateLabel: "26–29 Mar",
                     requirement: "Finish a lesson over Easter", startDate: date(2027, 3, 26)),
        HolidayBadge(id: "badge-holiday-graduation-2027", name: "Graduation 2027", dateLabel: "Jul 2027",
                     requirement: "Finish a lesson in graduation week", startDate: date(2027, 7, 1)),
        HolidayBadge(id: "badge-holiday-halloween-2027", name: "Halloween 2027", dateLabel: "31 Oct",
                     requirement: "Finish a lesson on Halloween", startDate: date(2027, 10, 31)),
    ]

    /// Holiday badges the learner has collected (not tracked yet).
    static let collected: [HolidayBadge] = []
}
