//
//  Onboarding.swift
//  Promptly
//
//  Created by Jatin Yarlagadda  on 3/12/2026.
//

import SwiftUI

/// The Home screen: the first screen people see when they open the app.
struct Onboarding: View {
    var body: some View {
        VStack(spacing: Spacing.large) {
            PromptyMascot()
            Text("Tap Prompty!")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    Onboarding()
}
