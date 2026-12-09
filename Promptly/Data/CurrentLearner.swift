//
//  CurrentLearner.swift
//  Promptly
//
//  Loads the saved learner profile (creating one on the very first launch)
//  and shares it with every screen, so they all show the same saved data.
//
//  In any screen:
//      @Environment(LearnerProfile.self) private var learner
//

import SwiftUI
import SwiftData

/// Wraps the app (and previews) so every screen inside can read the learner profile.
struct LearnerProfileRoot<Content: View>: View {
    @ViewBuilder var content: Content

    @Environment(\.modelContext) private var modelContext
    // Oldest first, so the original profile is always the one in use.
    // More profiles can be added later for account switching.
    @Query(sort: \LearnerProfile.joinedAt) private var profiles: [LearnerProfile]

    var body: some View {
        if let learner = profiles.first {
            content
                .environment(learner)
        } else {
            // First launch: create the profile; the query then shows the app
            Color.appBackground
                .ignoresSafeArea()
                .task {
                    modelContext.insert(LearnerProfile())
                    try? modelContext.save()
                }
        }
    }
}

extension View {
    /// For previews: gives the view a learner profile in a temporary,
    /// in-memory store, so previews never touch the real saved data.
    func previewLearner() -> some View {
        LearnerProfileRoot { self }
            .modelContainer(for: LearnerProfile.self, inMemory: true)
    }
}
