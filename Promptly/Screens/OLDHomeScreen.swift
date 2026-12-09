//
//  HomeScreen.swift
//  Promptly
//

import SwiftUI

/// The Home screen: the first screen people see when they open the app.
struct HomeScreen: View {
    var body: some View {
        VStack(spacing: Spacing.small) {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding(Spacing.medium)
    }
}

#Preview {
    HomeScreen()
}
