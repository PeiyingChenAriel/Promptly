//
//  LearnerProfile+Account.swift
//  Promptly
//
//  Signing in and out. For now any name and email work (no password or
//  server yet). Signing out clears everything, so the next sign-in starts fresh.
//

import Foundation
import SwiftData

extension LearnerProfile {
    /// Name shown while signed out, e.g. "Hi, Guest" on Home.
    static let guestName = "Guest"

    /// Starts a new account with this name and email, from today.
    func signIn(name: String, email: String) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.name = trimmedName.isEmpty ? "Learner" : trimmedName
        self.email = email.trimmingCharacters(in: .whitespacesAndNewlines)
        joinedAt = .now
        isSignedIn = true
        try? modelContext?.save()
    }

    /// Signs out and resets everything: name, email, lessons, badges and streak.
    func signOut() {
        name = Self.guestName
        email = ""
        joinedAt = .now
        completedLessonIDs = []
        streakDays = 0
        lastLessonDay = nil
        isSignedIn = false
        try? modelContext?.save()
    }
}
