//
//  BadgeArt.swift
//  Promptly
//
//  Which badge image to show, so every screen picks the same artwork.
//  The images live in Assets.xcassets → Badges. Locked images already have the
//  lock drawn on them, so screens don't add their own lock icon on top.
//

import SwiftUI

enum BadgeArt {
    /// Lesson badge for the lesson at this position in its module (1, 2, 3…).
    /// There are six designs; Modules 2 and 3 reuse them in order until they get their own art.
    static func lesson(position: Int, earned: Bool) -> String {
        let design = (position - 1) % 6 + 1
        return "badge-lesson-\(design)-\(earned ? "earned" : "locked")"
    }

    /// Signature colour for a module: green, rose, then teal.
    static func moduleColor(_ moduleID: Int) -> Color {
        switch (moduleID - 1) % 3 {
        case 0:  .forestGreen
        case 1:  .moduleRose
        default: .moduleTeal
        }
    }
}
