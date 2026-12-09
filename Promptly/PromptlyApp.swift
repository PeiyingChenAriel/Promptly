//
//  PromptlyApp.swift
//  Promptly
//
//  Created by Jatin Yarlagadda  on 3/12/2026.
//

import SwiftUI
import SwiftData

/// Where the app starts. Shows the first screen.
@main
struct PromptlyApp: App {
    var body: some Scene {
        WindowGroup {
            // Loads the saved learner profile and shares it with every screen
            LearnerProfileRoot {
                MainTabView()
            }
        }
        // Saves the learner profile on the phone (SwiftData), so progress survives relaunches
        .modelContainer(for: LearnerProfile.self)
    }
}
