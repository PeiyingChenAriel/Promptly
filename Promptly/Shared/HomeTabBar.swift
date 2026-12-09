//
//  HomeTabBar.swift
//  Promptly
//
//  The app's top-level navigation: Home · Daily Prompt · Awards.
//
//  Contents:
//    1. MainTabView  – the root screen; switches between Home and Awards
//    2. HomeTab      – the tabs shown in the bar
//    3. HomeTabBar   – the floating glass capsule bar
//    4. Preview
//
//  Why a TabView under a custom bar:
//  Apple's HIG says a tab bar is for moving between the app's top-level
//  sections, and SwiftUI's `TabView(selection:)` + `Tab` is the recommended
//  container for that. It keeps each tab's state alive (scroll position,
//  open sheets) when you switch away and back, unlike swapping views with
//  `if`/`switch`. The system bar is hidden and our own capsule is drawn in
//  its place, so the look matches Figma while TabView does the work.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Main tab view
// ═══════════════════════════════════════════════════════════════════════════

struct MainTabView: View {
    @State private var selectedTab: HomeTab = .home
    // The Prompt tab button opens the Improve your Prompt flow, like Home's "Try it"
    @State private var showsImprovePrompt = false

    var body: some View {
        TabView(selection: $selectedTab) {
            // Each tab has its own NavigationStack, so the account button can push the
            // Account page. The tab bar is attached to the tab's first screen only,
            // so it hides automatically while the Account page is open.
            Tab(value: HomeTab.home) {
                NavigationStack {
                    HomeView(onSeeAwards: { selectedTab = .awards })
                        .toolbar(.hidden, for: .navigationBar)
                        .safeAreaInset(edge: .bottom) { tabBar }
                }
                .toolbar(.hidden, for: .tabBar)
            }

            Tab(value: HomeTab.awards) {
                NavigationStack {
                    // isActive brings the current module's card back to the front each time this tab opens
                    AwardsPage(isActive: selectedTab == .awards)
                        .toolbar(.hidden, for: .navigationBar)
                        .safeAreaInset(edge: .bottom) { tabBar }
                }
                .toolbar(.hidden, for: .tabBar)
            }
        }
        // Full screen over whichever tab you're on; closing it returns to that tab
        .fullScreenCover(isPresented: $showsImprovePrompt) {
            ImprovePromptView(
                onClose: { showsImprovePrompt = false },
                onComplete: { showsImprovePrompt = false }
            )
        }
    }

    // The bar is attached inside each tab, not around the whole TabView:
    // TabView doesn't pass an outer inset down to its tabs, so the last
    // content would stay hidden behind the bar. Attached here, each tab's
    // scroll view stops right above it.
    private var tabBar: some View {
        HomeTabBar(selection: $selectedTab, onPrompt: { showsImprovePrompt = true })
            .padding(.horizontal, 20)
            .padding(.bottom, 4)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 2. Tabs
// ═══════════════════════════════════════════════════════════════════════════

enum HomeTab: CaseIterable, Identifiable {
    case home, dailyPrompt, awards

    var id: Self { self }

    var title: String {
        switch self {
        case .home:        "Home"
        case .dailyPrompt: "Prompt"
        case .awards:      "Awards"
        }
    }

    var symbol: String {
        switch self {
        case .home:        "house.fill"
        case .dailyPrompt: "square.and.pencil"
        case .awards:      "trophy.fill"
        }
    }

    /// Prompt opens the Improve your Prompt flow full screen instead of switching tabs.
    var hasScreen: Bool { self != .dailyPrompt }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 3. Tab bar
// ═══════════════════════════════════════════════════════════════════════════

/// Floating Liquid Glass capsule (~60pt tall, close to the system tab bar);
/// the selected tab sits on a white capsule in brown.
struct HomeTabBar: View {
    @Binding var selection: HomeTab
    /// Called by the Prompt button; opens the Improve your Prompt flow.
    var onPrompt: () -> Void = {}

    var body: some View {
        HStack(spacing: 4) {
            ForEach(HomeTab.allCases) { tab in
                let isSelected = tab == selection
                Button {
                    // Prompt opens its flow over the current tab instead of switching tabs
                    guard tab.hasScreen else { return onPrompt() }
                    selection = tab
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: tab.symbol)
                            .font(.title3)
                            .frame(height: 24)
                        Text(tab.title)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(isSelected ? TabBarColors.selected : TabBarColors.ink)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(TabBarColors.selectedTile)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(4)
        // Liquid Glass capsule; the system supplies the blur, edge highlight and shadow
        .glassEffect(.regular.interactive(), in: Capsule())
        // Feel each tab change, like the system tab bar
        .sensoryFeedback(.selection, trigger: selection)
    }
}

/// Tab bar colours, all from Assets.xcassets › Colors.
private enum TabBarColors {
    static let ink = Color.headingText
    static let selectedTile = Color.lessonAnswerBox    // white tile behind the selected tab
    static let selected = Color.subheadingText         // brown selected icon + label
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. Preview
// ═══════════════════════════════════════════════════════════════════════════

#Preview("Main tabs") {
    MainTabView()
        .previewLearner()
}
