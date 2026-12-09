//
//  Home · full scroll .swift
//  Promptly
//
//  Created by ArielPei on 3/12/2026.
//
//  Figma: Home (full scroll)
//  Header → greeting → continue card → Daily Prompt → learning path (all modules)
//
//  Contents (sections follow the screen top to bottom; use the jump bar to navigate):
//    1. Home screen
//    2. Header             – streak / lessons pills + avatar
//    3. Continue card      – next lesson hero card + course-complete card
//    4. Daily Prompt card
//    5. Learning path      – all modules: scene wash → title box → lessons
//    6. Lesson row         – one node + label + scenery (trophy on the last lesson)
//    7. Trail & scenery    – right-angled trail, forest / race track / underwater scenes
//    8. Progress model     – lesson status, built from the saved LearnerProfile
//    9. Style              – module themes, scene colours, sizes, button style
//   10. Preview
//
//  Only `HomeView` is visible to the rest of the app. Every helper below is
//  `private`, so it can't clash with names in other files.
//  (PromptyTipCard lives in HomeScreen.swift.)
//
//  Progress comes from the saved LearnerProfile (Data/LearnerProfile.swift), so it
//  stays between launches. Lessons without a built screen yet are marked
//  complete when tapped.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Home screen
// ═══════════════════════════════════════════════════════════════════════════

struct HomeView: View {
    /// Called after a lesson's "See my awards"; MainTabView switches to the Awards tab.
    var onSeeAwards: () -> Void = {}

    /// The saved learner: name, streak and finished lessons.
    @Environment(LearnerProfile.self) private var learner
    @State private var didDailyPrompt = false
    @State private var openLesson: Lesson?

    /// Which lessons are done, worked out from the saved profile.
    private var progress: CourseProgress {
        CourseProgress(completedIDs: learner.completedLessons)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Same layout and padding as the Awards page header, so the
                // account button sits in exactly the same spot on both tabs.
                HomeHeader(greeting: "Hi, \(learner.firstName)",
                           streakDays: learner.currentStreak(),
                           progress: progress)
                    .padding(.horizontal)
                topSection
                    // Drawn above Module 1's colour band, which tucks slightly under the cards
                    .zIndex(1)
                LearningPath(progress: progress, onSelect: open)
            }
        }
        .scrollIndicators(.hidden)
        .background(HomeColors.background.ignoresSafeArea())
        // The tab bar now lives in MainTabView (HomeTabBar.swift).
        .fullScreenCover(item: $openLesson) { lesson in
            // NavigationStack lets Page 1's Continue push Page 2.
            NavigationStack {
                Lesson2Page1(
                    onContinue: {
                        learner.completeLesson(lesson.id)
                        openLesson = nil
                    },
                    onClose: {
                        openLesson = nil
                    },
                    onSeeAwards: {
                        learner.completeLesson(lesson.id)
                        openLesson = nil
                        onSeeAwards()
                    }
                )
            }
        }
    }

    /// Lessons with a built screen open it; the rest are marked complete for now.
    private func open(_ lesson: Lesson) {
        if lesson.id == 2 {
            openLesson = lesson
        } else {
            learner.completeLesson(lesson.id)
        }
    }

    private var topSection: some View {
        // Equal 24pt gaps: stat pills → Continue card → Improve card → Module 1 heading
        VStack(alignment: .leading, spacing: Spacing.large) {
            if let next = progress.nextLesson {
                ContinueLessonCard(lesson: next) {
                    open(next)
                }
            } else {
                AllDoneCard()
            }

            DailyPromptCard(done: $didDailyPrompt)
        }
        // Same side margins as the header and the Awards page cards
        .padding(.horizontal)
        // The stat pills already have 4pt of space below them
        .padding(.top, Spacing.large - Spacing.xSmall)
        // Module 1's heading box (44pt) sits in the middle of a 120pt colour band, so the
        // band adds 38pt above it. Subtract that, so the visible gap is 24pt like the others.
        .padding(.bottom, Spacing.large - (PathStyle.headerBand - 44) / 2)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 2. Header (greeting · streak · lessons done · account)
// ═══════════════════════════════════════════════════════════════════════════

/// Mirrors the Awards page header: large title with the stats below it on
/// the leading edge, account button pinned to the top trailing corner.
private struct HomeHeader: View {
    let greeting: String
    let streakDays: Int
    let progress: CourseProgress

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                // Short greeting so it fits on one line at the Awards title size
                Text(greeting)
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)

                HStack(spacing: 10) {
                    StatPill(symbol: "flame.fill",
                             value: "\(streakDays)",
                             color: HomeColors.flame)
                        .accessibilityLabel("\(streakDays) day streak")

                    StatPill(asset: "badge-foundations-trophy-earned",
                             value: "\(progress.completedCount)/\(progress.lessons.count)")
                        .accessibilityLabel("\(progress.completedCount) of \(progress.lessons.count) lessons complete")
                }
                .padding(.vertical, Spacing.xSmall)
                // The large title's "H" has a little built-in space on its left;
                // match it so the tan ring lines up with the letter exactly
                .padding(.leading, 1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // Account button: a white circle inside a tan circle, same as the Awards page.
            // Opens the Account page (it reads the saved profile itself).
            NavigationLink {
                AccountPage()
            } label: {
                ZStack {
                    Circle()
                        .fill(Color.counterRing)
                        .frame(width: 59, height: 59)

                    Circle()
                        .fill(.white)
                        .frame(width: 51, height: 51)

                    Image(systemName: "person")
                        .font(.title2)
                        .foregroundStyle(.headingText)
                }
            }
            .buttonStyle(.plain)
            .padding(Spacing.small)
            .accessibilityLabel("Account")
        }
    }
}

/// Same look as the account button: a white capsule inside a tan ring.
private struct StatPill: View {
    var symbol: String? = nil
    /// Image from Assets.xcassets, used instead of `symbol` when set.
    var asset: String? = nil
    let value: String
    var color: Color = HomeColors.ink

    var body: some View {
        HStack(spacing: 6) {
            if let asset {
                Image(asset)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
            } else if let symbol {
                Image(systemName: symbol).foregroundStyle(color)
            }
            Text(value).foregroundStyle(HomeColors.ink)
        }
        .font(.subheadline.weight(.bold))
        .padding(.horizontal, 14)
        .frame(height: 40)
        .background(Capsule().fill(.white))
        // 4pt tan ring, matching the account button's 59pt ring around its 51pt circle
        .padding(4)
        .background(Capsule().fill(Color.counterRing))
        .accessibilityElement(children: .combine)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 3. Continue lesson card
// ═══════════════════════════════════════════════════════════════════════════

private struct ContinueLessonCard: View {
    let lesson: Lesson
    let onContinue: () -> Void

    /// The card takes the colours of the module this lesson belongs to.
    private var theme: ModuleTheme {
        ModuleTheme.forModule(SampleData.module(containing: lesson.id)?.id ?? 1)
    }

    private var module: SampleData.ModuleInfo? {
        SampleData.module(containing: lesson.id)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            // Hierarchy, top to bottom: module → lesson → lesson title
            VStack(alignment: .leading, spacing: Spacing.small) {
                // 1. Module: small uppercase eyebrow in the module's darkest shade.
                // Trailing padding keeps it clear of the scenery in the corner.
                if let module {
                    Text("Module \(module.id) · \(module.title)")
                        .font(.caption.bold())
                        .textCase(.uppercase)
                        .foregroundStyle(theme.cardInk)
                        .padding(.trailing, PathStyle.sceneryColumn)
                }

                // 2. Lesson: punched-out chip, like before
                Text(position)
                    .font(.caption.bold())
                    .foregroundStyle(theme.cardInk)
                    .padding(.horizontal, Spacing.small)
                    .padding(.vertical, Spacing.xSmall)
                    .background(Capsule().fill(.white.shadow(.inner(color: .black.opacity(0.12), radius: 1.5, y: 1))))

                // 3. Lesson title: the biggest, darkest text on the card
                Text(lesson.title)
                    .font(.title2.bold())
                    .foregroundStyle(HomeColors.ink)
            }

            // Full-width punched-out button: white capsule with a soft inner shadow,
            // so it looks cut into the card. Label 5.8:1 or more on white.
            Button(action: onContinue) {
                HStack(spacing: 6) {
                    Text("Continue")
                    Image(systemName: "play.fill").font(.caption)
                }
                .font(.subheadline.bold())
                .foregroundStyle(theme.cardInk)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(Capsule().fill(.white.shadow(.inner(color: .black.opacity(0.12), radius: 2, y: 1))))
            }
        }
        .padding(Spacing.medium)
        // A little of the module's scenery tucked into the top-right corner, behind the text,
        // softened so the text on top stays easy to read
        .background(alignment: .topTrailing) {
            Scenery(scene: theme.scene, variant: 1)
                .opacity(0.55)
                .padding(Spacing.small)
                .accessibilityHidden(true)
        }
        // The module's own background colour (Module 1: ForestWash, #E4ECD2)
        .background(RoundedRectangle(cornerRadius: 24).fill(theme.wash))
        // Module-coloured outline, like the module title boxes, so the pale card
        // still stands out on the cream page (4.3:1 or more)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(theme.card, lineWidth: 1.5)
        )
    }

    /// "Lesson 3 of 6": position inside the lesson's own module.
    private var position: String {
        guard let module = SampleData.module(containing: lesson.id),
              let index = module.lessons.firstIndex(where: { $0.id == lesson.id })
        else { return "Lesson \(lesson.id)" }
        return "Lesson \(index + 1) of \(module.lessons.count)"
    }
}

/// Shown in place of the continue card once every lesson is done.
private struct AllDoneCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title)
                .foregroundStyle(Theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Course complete!").font(.headline)
                Text("You've finished all \(SampleData.modules.count) modules. Keep practising to apply what you learnt.")
                    .font(.caption)
                    .foregroundStyle(HomeColors.secondaryInk)
            }
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24).fill(HomeColors.card))
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. Daily Prompt card
// ═══════════════════════════════════════════════════════════════════════════

/// The original white card, wrapped in a tan ring like the account button and stat pills.
private struct DailyPromptCard: View {
    @Binding var done: Bool
    /// Opens the Improve your Prompt flow (ImprovePromptView.swift)
    @State private var showsImprovePrompt = false

    var body: some View {
        // Same layout as the Awards page cards: header row, then content
        VStack(alignment: .leading, spacing: Spacing.medium) {
            Text("Improve your Prompt")
                .font(.headline)
                .foregroundStyle(HomeColors.ink)

            HStack(spacing: Spacing.medium) {
                Image(systemName: done ? "checkmark.circle.fill" : "target")
                    .font(.largeTitle)
                    .foregroundStyle(done ? HomeColors.success : HomeColors.warning)
                    .accessibilityHidden(true)

                // 75% ink: 5.6:1 on white, above Apple's 4.5:1 (the old 60% grey was just under)
                Text(done ? "Done for today · come back tomorrow" : "Practice with Prompty")
                    .font(.caption)
                    .foregroundStyle(.subheadingText.opacity(0.75))

                Spacer(minLength: 0)

                if !done {
                    Button {
                        showsImprovePrompt = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("Try it")
                            Image(systemName: "play.fill").font(.caption2)
                        }
                    }
                    .buttonStyle(HomePillStyle())
                }
            }
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 24).fill(.promptBackground))
        // 4pt tan ring, same as the account button (white 51pt circle in a 59pt tan circle)
        .padding(4)
        .background(RoundedRectangle(cornerRadius: 28).fill(Color.counterRing))
        // Try it opens the full Improve your Prompt flow. Finishing it just closes it,
        // so the card always shows "Try it" and can be used again any time.
        .fullScreenCover(isPresented: $showsImprovePrompt) {
            ImprovePromptView(
                onClose: { showsImprovePrompt = false },
                onComplete: { showsImprovePrompt = false }
            )
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 5. Learning path (all modules)
// ═══════════════════════════════════════════════════════════════════════════

private struct LearningPath: View {
    let progress: CourseProgress
    let onSelect: (Lesson) -> Void

    var body: some View {
        let modules = SampleData.modules
        VStack(spacing: 0) {
            ForEach(Array(modules.enumerated()), id: \.element.id) { index, module in
                ModuleSection(
                    module: module,
                    // Colour above this module: the page for the first, else the previous module's wash
                    washAbove: index == 0 ? HomeColors.background : ModuleTheme.forModule(modules[index - 1].id).wash,
                    progress: progress,
                    onSelect: onSelect
                )
            }

            // Last module fades back into the page
            if let last = modules.last {
                LinearGradient(colors: [ModuleTheme.forModule(last.id).wash, HomeColors.background],
                               startPoint: .top, endPoint: .bottom)
                    .frame(height: PathStyle.headerBand)
                    .accessibilityHidden(true)
            }
        }
        .padding(.bottom, 24)   // room above the tab bar
    }
}

/// One module: title box → lessons joined by a themed trail, over the module's scene.
/// Modules are told apart by their scene wash, not by divider lines.
private struct ModuleSection: View {
    let module: SampleData.ModuleInfo
    let washAbove: Color
    let progress: CourseProgress
    let onSelect: (Lesson) -> Void

    private var theme: ModuleTheme { .forModule(module.id) }

    /// Module 1 starts on the left and Module 2 on the right. Module 3 starts on the
    /// left, where Module 2's last lesson ends, so the path carries straight on.
    private var firstNodeOnLeft: Bool { module.id != 2 }

    private var trophy: Badge? {
        guard let id = module.trophyBadgeID else { return nil }
        return SampleData.badges.first { $0.id == id }
    }

    var body: some View {
        VStack(spacing: 0) {
            // The heading is centred in a fixed band that blends from the colour above
            // into this module's wash, so it sits exactly on the seam between the two.
            ModuleHeader(module: module, theme: theme)
                .padding(.horizontal, 16)
                .offset(y: module.id == 3 ? -8 : 0)   // Module 3's heading nudged up slightly by design
                .frame(maxWidth: .infinity, minHeight: PathStyle.headerBand)
                .background {
                    LinearGradient(colors: [washAbove, theme.wash], startPoint: .top, endPoint: .bottom)
                        .accessibilityHidden(true)
                }

            VStack(spacing: PathStyle.rowSpacing) {
                ForEach(Array(module.lessons.enumerated()), id: \.element.id) { index, lesson in
                    let isLast = index == module.lessons.count - 1
                    LessonRow(
                        lesson: lesson,
                        number: index + 1,
                        status: progress.status(of: lesson),
                        nodeOnLeft: index.isMultiple(of: 2) == firstNodeOnLeft,
                        isOptional: module.optionalLessonIDs.contains(lesson.id),
                        trophy: isLast ? trophy : nil,
                        trophyEarned: progress.isComplete(module),
                        theme: theme
                    ) {
                        onSelect(lesson)
                    }
                }
            }
            .padding(.horizontal, 16)
            // Equal space above and below the lessons, so every heading sits exactly
            // halfway between the module above it and the one below it
            .padding(.vertical, 24)
            // Trail drawn behind the rows, from each node's centre and row frame
            .backgroundPreferenceValue(PathAnchorKey.self) { anchors in
                GeometryReader { proxy in
                    let stops = module.lessons.compactMap { lesson -> TrailStop? in
                        guard let anchor = anchors[lesson.id],
                              let center = anchor.center,
                              let row = anchor.row
                        else { return nil }
                        return TrailStop(center: proxy[center], row: proxy[row])
                    }
                    Trail(path: .trail(through: stops), theme: theme)
                }
            }
            .background { SceneBackdrop(theme: theme) }
        }
    }
}

/// Outlined box: coloured "Module N -" + dark module title (wraps if long).
private struct ModuleHeader: View {
    let module: SampleData.ModuleInfo
    let theme: ModuleTheme

    var body: some View {
        Text("\(Text("Module \(module.id) - ").foregroundStyle(theme.title))\(module.title)")
            .font(.subheadline.weight(.bold))
            .foregroundStyle(HomeColors.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(HomeColors.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(theme.title, lineWidth: 1.5)
            )
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Module \(module.id): \(module.title)")
            .accessibilityAddTraits(.isHeader)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 6. Lesson row
//   Each row is one rectangular band between two runs of the trail:
//   node on left:   [ node ][ text ............ ][ scenery ]
//   node on right:  [ scenery ][ ............ text ][ node ]
//   Text always hugs its node, so every label sits on one of two fixed guides.
// ═══════════════════════════════════════════════════════════════════════════

private struct LessonRow: View {
    let lesson: Lesson
    let number: Int          // restarts at 1 in each module
    let status: NodeStatus
    let nodeOnLeft: Bool
    let isOptional: Bool
    let trophy: Badge?       // only on the module's final (trophy) lesson
    let trophyEarned: Bool
    let theme: ModuleTheme
    let onTap: () -> Void

    var body: some View {
        // Locked rows ignore taps instead of using `.disabled`, which would fade them out.
        Button {
            if status != .locked { onTap() }
        } label: {
            HStack(spacing: PathStyle.columnGap) {
                if nodeOnLeft {
                    marker
                    label
                    scenery
                } else {
                    scenery
                    label
                    marker
                }
            }
            .frame(minHeight: PathStyle.rowMinHeight)
            .contentShape(Rectangle())
            // The row's frame tells the trail where the gap between rows is
            .transformAnchorPreference(key: PathAnchorKey.self, value: .bounds) { value, anchor in
                value[lesson.id, default: PathAnchor()].row = anchor
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(status == .locked ? "Finish the earlier lessons to unlock" : "Marks the lesson complete")
    }

    // Circle node, or the trophy medallion on the final lesson
    private var marker: some View {
        Group {
            if let trophy {
                TrophyBadge(badge: trophy, earned: trophyEarned, size: 56)
            } else {
                node
            }
        }
        .transformAnchorPreference(key: PathAnchorKey.self, value: .center) { value, anchor in
            value[lesson.id, default: PathAnchor()].center = anchor
        }
        .frame(width: PathStyle.markerColumn)
    }

    private var node: some View {
        ZStack {
            Circle()
                .fill(fill)
                .frame(width: PathStyle.nodeSize, height: PathStyle.nodeSize)
                .overlay(Circle().strokeBorder(.white.opacity(0.9), lineWidth: 3))
                .shadow(color: .black.opacity(0.12), radius: 3, y: 2)

            switch status {
            case .completed:
                Image(systemName: "checkmark")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color.white)
            case .current:
                Image(systemName: "play.fill")
                    .font(.title3)
                    .foregroundStyle(Color.white)
            case .locked:
                Text("\(number)")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(theme.lockedNumber)
            }
        }
        .overlay(alignment: .top) {
            if status == .current {
                PromptyMascot(height: 28)               // Prompty peeking over the next lesson
                    .allowsHitTesting(false)
                    .offset(x: 18, y: -20)
            }
        }
    }

    private var label: some View {
        let alignment: HorizontalAlignment = nodeOnLeft ? .leading : .trailing
        return VStack(alignment: alignment, spacing: 3) {
            Text("LESSON \(number)")
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(HomeColors.secondaryInk)
            Text(lesson.title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(HomeColors.ink)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(HomeColors.secondaryInk)
        }
        .multilineTextAlignment(nodeOnLeft ? .leading : .trailing)
        .frame(maxWidth: .infinity, alignment: nodeOnLeft ? .leading : .trailing)
    }

    /// The empty corner of the band: scenery, or Prompty cheering by the trophy.
    private var scenery: some View {
        Group {
            if trophy != nil {
                PromptyMascot(height: 56)
                    .allowsHitTesting(false)
            } else {
                Scenery(scene: theme.scene, variant: number)
            }
        }
        .frame(width: PathStyle.sceneryColumn)
        .accessibilityHidden(true)
    }

    private var fill: Color {
        switch status {
        case .completed: theme.completed
        case .current:   theme.current
        case .locked:    theme.locked
        }
    }

    private var subtitle: String {
        let time = ""
        switch status {
        case .completed: return "Completed"
        case .current:   return "Up next"
        case .locked:
            if let trophy { return "Earns the \(trophy.name)" }
            if isOptional { return "Optional" }
            return time
        }
    }
}

/// Simple badge medallion: tier gradient + SF Symbol, greyed out until earned.
private struct TrophyBadge: View {
    let badge: Badge
    let earned: Bool
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(badge.tier.gradient)
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: badge.symbol)
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundStyle(Color.white)
            }
            .saturation(earned ? 1 : 0)
            .opacity(earned ? 1 : 0.6)
            .accessibilityLabel("\(badge.name) badge, \(earned ? "earned" : "not earned yet")")
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 7. Trail & scenery
//   Module 1 · forest     – dirt trail through layered pine groves
//   Module 2 · race track – asphalt road with a car drifting round the corners
//   Module 3 · underwater – sandy seabed trail with a turtle swimming along it, kelp,
//                           coral and fish, bubbles drifting up ("Dive and Verify")
//   Everything here is decorative: hidden from VoiceOver and ignores taps.
// ═══════════════════════════════════════════════════════════════════════════

/// Collects each lesson's node centre and row frame so the module can draw the trail.
private struct PathAnchor {
    var center: Anchor<CGPoint>?
    var row: Anchor<CGRect>?
}

private struct PathAnchorKey: PreferenceKey {
    static var defaultValue: [Int: PathAnchor] { [:] }

    static func reduce(value: inout [Int: PathAnchor], nextValue: () -> [Int: PathAnchor]) {
        value.merge(nextValue()) { old, new in
            PathAnchor(center: new.center ?? old.center, row: new.row ?? old.row)
        }
    }
}

private struct TrailStop {
    let center: CGPoint
    let row: CGRect
}

private extension Path {
    /// Right-angled trail: from each node it drops straight down to the middle of the
    /// gap between rows, runs edge to edge to the next node's column, then drops into
    /// that node. Corners are rounded so it reads as one continuous road.
    static func trail(through stops: [TrailStop]) -> Path {
        guard stops.count > 1 else { return Path() }

        var points = [stops[0].center]
        for (from, to) in zip(stops, stops.dropFirst()) {
            let gapY = (from.row.maxY + to.row.minY) / 2
            points.append(CGPoint(x: from.center.x, y: gapY))
            points.append(CGPoint(x: to.center.x, y: gapY))
        }
        points.append(stops[stops.count - 1].center)

        func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

        var path = Path()
        path.move(to: points[0])
        for i in 1..<(points.count - 1) {
            let (previous, corner, next) = (points[i - 1], points[i], points[i + 1])
            // Never round more than half of either leg, so short legs stay tidy
            let radius = min(PathStyle.trailCornerRadius,
                             distance(previous, corner) / 2,
                             distance(corner, next) / 2)
            path.addArc(tangent1End: corner, tangent2End: next, radius: radius)
        }
        path.addLine(to: points[points.count - 1])
        return path
    }
}

/// The trail itself, styled per scene.
private struct Trail: View {
    let path: Path
    let theme: ModuleTheme

    var body: some View {
        ZStack {
            switch theme.scene {
            case .forest:
                path.stroke(SceneColors.dirt, style: StrokeStyle(lineWidth: 12, lineCap: .round, lineJoin: .round))
                path.stroke(SceneColors.pebble, style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [0.1, 10]))
                // A bear strolling along the dirt trail
                WalkingBear(path: path)
            case .raceTrack:
                path.stroke(SceneColors.asphalt, style: StrokeStyle(lineWidth: 22, lineCap: .round, lineJoin: .round))
                path.stroke(.white.opacity(0.85), style: StrokeStyle(lineWidth: 2, dash: [8, 10]))
                DriftingCar(path: path, color: theme.current)
            case .underwater:
                // Sandy seabed path, with a turtle swimming freely around the whole module
                path.stroke(SceneColors.sandEdge, style: StrokeStyle(lineWidth: 16, lineCap: .round, lineJoin: .round))
                path.stroke(SceneColors.sand, style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round))
                GeometryReader { proxy in
                    SwimmingTurtle(area: proxy.size)
                }
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// Full-width tinted wash behind a module's lessons. The blends between modules
/// happen in the heading bands, so neighbouring modules never need a divider.
private struct SceneBackdrop: View {
    let theme: ModuleTheme

    var body: some View {
        ZStack {
            theme.wash
            if theme.scene == .underwater {
                RisingBubbles()
            }
        }
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}

/// The decoration in each row's empty corner.
private struct Scenery: View {
    let scene: ModuleTheme.Scene
    let variant: Int

    var body: some View {
        ZStack(alignment: .bottom) {
            switch scene {
            case .forest:    Grove(variant: variant, colors: SceneColors.forestPines)
            case .raceTrack: TrackProp(variant: variant)
            case .underwater: SeaScene(variant: variant)
            }
        }
        .frame(width: PathStyle.sceneryColumn, height: PathStyle.sceneryHeight, alignment: .bottom)
    }
}

/// Three overlapping pines on a patch of ground: palest at the back, darkest in front.
private struct Grove: View {
    let variant: Int
    let colors: [Color]     // back → front

    /// (x offset, height) per tree, back to front. Neighbouring rows use different layouts.
    private static let layouts: [[(x: CGFloat, height: CGFloat)]] = [
        [(-18, 40), (17, 46), (-1, 60)],
        [(17, 44), (-17, 54), (6, 36)],
        [(2, 50), (-20, 36), (19, 42)],
    ]

    var body: some View {
        let layout = Self.layouts[variant % Self.layouts.count]
        ZStack(alignment: .bottom) {
            Ellipse()
                .fill(colors[2].opacity(0.18))
                .frame(width: 68, height: 8)
                .offset(y: 3)
            ForEach(layout.indices, id: \.self) { index in
                PineTree(color: colors[index])
                    .frame(width: layout[index].height * 0.64, height: layout[index].height)
                    .offset(x: layout[index].x)
            }
        }
    }
}

private struct PineTree: View {
    let color: Color

    var body: some View {
        ZStack {
            PineShape(part: .trunk).fill(SceneColors.trunk)
            PineShape(part: .foliage).fill(color)
        }
    }
}

/// Three stacked triangle tiers on a trunk.
private struct PineShape: Shape {
    enum Part { case trunk, foliage }
    let part: Part

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let foliageHeight = rect.height * 0.86

        switch part {
        case .trunk:
            let width = rect.width * 0.14
            path.addRect(CGRect(x: rect.midX - width / 2, y: rect.minY + foliageHeight - 2,
                                width: width, height: rect.height - foliageHeight + 2))
        case .foliage:
            for tier in 0..<3 {
                let top = rect.minY + foliageHeight * CGFloat(tier) * 0.25
                let height = foliageHeight * 0.5
                let halfWidth = rect.width * (0.3 + CGFloat(tier) * 0.1)
                path.move(to: CGPoint(x: rect.midX, y: top))
                path.addLine(to: CGPoint(x: rect.midX + halfWidth, y: top + height))
                path.addLine(to: CGPoint(x: rect.midX - halfWidth, y: top + height))
                path.closeSubpath()
            }
        }
        return path
    }
}

/// Seabed scenery for the underwater module: a kelp bed, a school of fish, or coral and rocks.
private struct SeaScene: View {
    let variant: Int

    var body: some View {
        ZStack(alignment: .bottom) {
            // Sand mound every prop sits on
            Ellipse()
                .fill(SceneColors.sandEdge.opacity(0.6))
                .frame(width: 68, height: 10)
                .offset(y: 4)

            switch variant % 3 {
            case 1:
                // Two coral-orange fish (orange sits opposite the teal water on the colour wheel)
                ZStack {
                    Image(systemName: "fish.fill")
                        .font(.system(size: 22))
                        .foregroundStyle(SceneColors.coral)
                        .offset(x: -10, y: -28)
                    Image(systemName: "fish.fill")
                        .font(.system(size: 15))
                        .foregroundStyle(SceneColors.coralLight)
                        .scaleEffect(x: -1)        // swimming the other way
                        .offset(x: 16, y: -12)
                }
                .frame(height: 50, alignment: .bottom)
            case 2:
                HStack(alignment: .bottom, spacing: 2) {
                    Coral().frame(width: 30, height: 40)
                    ZStack(alignment: .bottom) {
                        Ellipse().fill(SceneColors.rockDark).frame(width: 26, height: 16)
                        Ellipse().fill(SceneColors.rock).frame(width: 16, height: 11).offset(x: 9)
                    }
                }
            default:
                // Kelp: palest at the back, darkest in front, like the pine groves
                HStack(alignment: .bottom, spacing: -6) {
                    ForEach(0..<3, id: \.self) { index in
                        KelpBlade(phase: Double(index + variant))
                            .fill(SceneColors.kelp[index])
                            .frame(width: 16, height: [44, 58, 38][index])
                    }
                }
            }
        }
    }
}

/// A wavy kelp ribbon that narrows towards the top.
private struct KelpBlade: Shape {
    var phase: Double

    func path(in rect: CGRect) -> Path {
        let steps = 8
        var left: [CGPoint] = []
        var right: [CGPoint] = []
        for step in 0...steps {
            let t = CGFloat(step) / CGFloat(steps)
            let y = rect.maxY - rect.height * t
            let x = rect.midX + sin(Double(t) * 4 + phase) * rect.width * 0.25
            let halfWidth = rect.width * 0.22 * (1 - t * 0.7)
            left.append(CGPoint(x: x - halfWidth, y: y))
            right.append(CGPoint(x: x + halfWidth, y: y))
        }
        var path = Path()
        path.addLines(left + right.reversed())
        path.closeSubpath()
        return path
    }
}

/// Branching coral with lighter tips.
private struct Coral: View {
    var body: some View {
        Canvas { context, size in
            let base = CGPoint(x: size.width / 2, y: size.height)
            let h = size.height
            var branches = Path()
            branches.move(to: base)
            branches.addLine(to: CGPoint(x: base.x, y: h * 0.45))
            for (from, to) in [(0.75, CGPoint(x: size.width * 0.15, y: h * 0.3)),
                               (0.6, CGPoint(x: size.width * 0.85, y: h * 0.15)),
                               (0.45, CGPoint(x: size.width * 0.4, y: h * 0.05))] {
                branches.move(to: CGPoint(x: base.x, y: h * from))
                branches.addLine(to: to)
            }
            context.stroke(branches, with: .color(SceneColors.coral),
                           style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
            for tip in [CGPoint(x: size.width * 0.15, y: h * 0.3),
                        CGPoint(x: size.width * 0.85, y: h * 0.15),
                        CGPoint(x: size.width * 0.4, y: h * 0.05)] {
                context.fill(Path(ellipseIn: CGRect(x: tip.x - 3.5, y: tip.y - 3.5, width: 7, height: 7)),
                             with: .color(SceneColors.coralLight))
            }
        }
    }
}

/// Trackside props for the race-track module.
private struct TrackProp: View {
    let variant: Int

    var body: some View {
        switch variant % 3 {
        case 1:
            Image(systemName: "flag.checkered.2.crossed")
                .font(.system(size: 34, weight: .semibold))
                .foregroundStyle(SceneColors.asphalt)
                .padding(.bottom, 6)
        case 2:
            HStack(alignment: .bottom, spacing: 8) {
                TrafficCone().frame(width: 20, height: 28)
                TrafficCone().frame(width: 26, height: 36)
            }
        default:
            HStack(alignment: .bottom, spacing: 3) {
                TyreStack(count: 2)
                TyreStack(count: 3)
            }
        }
    }
}

private struct TrafficCone: View {
    var body: some View {
        ZStack {
            SceneColors.cone
            Rectangle()
                .fill(.white)
                .frame(height: 5)
                .offset(y: 3)
        }
        .clipShape(Triangle())
        .overlay(alignment: .bottom) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(SceneColors.cone)
                .frame(height: 4)
                .padding(.horizontal, -4)
        }
    }
}

/// Stacked tyre barrier, alternating dark and module colour.
private struct TyreStack: View {
    let count: Int

    var body: some View {
        VStack(spacing: -2) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index.isMultiple(of: 2) ? SceneColors.tyre : ModuleTheme.raceTrack.current)
                    .frame(width: 26, height: 11)
            }
        }
    }
}

private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

/// A small car that laps the module's road, swinging its tail out through every corner.
/// With Reduce Motion on, it stays parked on the first straight.
private struct DriftingCar: View {
    let path: Path
    let color: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lapDuration = 14.0

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let progress = reduceMotion
                ? 0.3
                : context.date.timeIntervalSinceReferenceDate
                    .truncatingRemainder(dividingBy: lapDuration) / lapDuration
            let pose = TrailPose(on: path, progress: progress)

            ZStack {
                // Tyre smoke behind the car, only while it's sliding
                ForEach(0..<3, id: \.self) { puff in
                    let distance = 16 + CGFloat(puff) * 9
                    Circle()
                        .fill(SceneColors.smoke.opacity(pose.drift * 0.55 * (1 - Double(puff) * 0.3)))
                        .frame(width: 10 + CGFloat(puff) * 5, height: 10 + CGFloat(puff) * 5)
                        .offset(x: -cos(pose.heading) * distance, y: -sin(pose.heading) * distance)
                }
                RaceCar(color: color)
                    .rotationEffect(.radians(pose.yaw))
            }
            .position(pose.point)
            .opacity(pose.fade)
        }
    }
}

/// Where the car (or turtle) is on the trail and which way it's pointing.
private struct TrailPose {
    var point: CGPoint = .zero
    var heading = 0.0   // direction of travel
    var yaw = 0.0       // direction the car body points (oversteers into corners)
    var drift = 0.0     // 0 on straights → 1 mid-corner
    var fade = 1.0      // fades in at the start and out at the end of each lap

    init(on path: Path, progress: Double) {
        guard !path.isEmpty else { return }
        let step = 0.012
        let t = progress * (1 - 2 * step)

        func location(at fraction: Double) -> CGPoint {
            path.trimmedPath(from: 0, to: max(fraction, 0.0005)).currentPoint ?? .zero
        }
        func angle(_ a: CGPoint, _ b: CGPoint) -> Double { atan2(b.y - a.y, b.x - a.x) }

        let p0 = location(at: t), p1 = location(at: t + step), p2 = location(at: t + 2 * step)
        heading = angle(p0, p1)
        let delta = angle(p1, p2) - heading
        let turn = atan2(sin(delta), cos(delta))   // wrap to -π…π

        point = p0
        yaw = heading + turn * 1.1
        drift = min(abs(turn) / 0.6, 1)
        fade = min(1, progress / 0.04, (1 - progress) / 0.04)
    }
}

/// Top-down race car, pointing right (0°) before rotation.
private struct RaceCar: View {
    let color: Color

    var body: some View {
        ZStack {
            ForEach(0..<4, id: \.self) { wheel in
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(SceneColors.tyre)
                    .frame(width: 8, height: 4)
                    .offset(x: wheel < 2 ? -9 : 9, y: wheel.isMultiple(of: 2) ? -8 : 8)
            }
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(color)
                .frame(width: 32, height: 16)
            Rectangle()
                .fill(.white.opacity(0.9))
                .frame(width: 32, height: 3)
            RoundedRectangle(cornerRadius: 2)
                .fill(SceneColors.glass)
                .frame(width: 6, height: 12)
                .offset(x: 5)
            RoundedRectangle(cornerRadius: 1.5)
                .fill(SceneColors.glass)
                .frame(width: 4, height: 10)
                .offset(x: -9)
        }
        .shadow(color: .black.opacity(0.25), radius: 1.5, y: 1)
    }
}

/// A bear that strolls along Module 1's dirt trail, side-on like the trees around it.
/// It faces the way it's walking, waddles a little and swings its legs.
/// With Reduce Motion on, it stands still on the first stretch of trail.
private struct WalkingBear: View {
    let path: Path

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lapDuration = 34.0     // an unhurried stroll, slower than the car and turtle

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let progress = reduceMotion ? 0.3 : time.truncatingRemainder(dividingBy: lapDuration) / lapDuration
            let pose = TrailPose(on: path, progress: progress)
            let step = reduceMotion ? 0 : time * 7          // walking rhythm
            // Face left when heading left; on the straight-down bits keep facing right
            let facingLeft = cos(pose.heading) < -0.3

            Bear(step: step)
                .scaleEffect(x: facingLeft ? -1 : 1, y: 1)
                // A small bob up and down with each step, sitting just above the trail
                .offset(y: -14 - abs(sin(step)) * 2)
                .position(pose.point)
                .opacity(pose.fade)
        }
    }
}

/// Side-view brown bear, facing right before flipping.
/// Dark brown fur stands out on the tan trail and sage grass (4:1 or more).
private struct Bear: View {
    let step: Double     // walking phase; legs swing with sin(step)

    var body: some View {
        let swing = CGFloat(sin(step)) * 3
        ZStack {
            // Legs: back pair and front pair swing in opposite directions
            ForEach(0..<2, id: \.self) { pair in
                let x: CGFloat = pair == 0 ? -9 : 8
                let s = pair == 0 ? swing : -swing
                Capsule().fill(SceneColors.bearDark)
                    .frame(width: 6, height: 10)
                    .offset(x: x + s, y: 8)
                Capsule().fill(SceneColors.bear)
                    .frame(width: 6, height: 10)
                    .offset(x: x - s + 2, y: 8)
            }

            // Body
            Ellipse()
                .fill(SceneColors.bear)
                .frame(width: 30, height: 18)
                .offset(y: 1)

            // Head with ear, snout, nose and eye
            ZStack {
                Circle().fill(SceneColors.bearDark)
                    .frame(width: 6, height: 6)
                    .offset(x: -3, y: -7)
                Circle().fill(SceneColors.bear)
                    .frame(width: 15, height: 15)
                Ellipse().fill(SceneColors.bearSnout)
                    .frame(width: 8, height: 6)
                    .offset(x: 6, y: 2)
                Circle().fill(HomeColors.ink)
                    .frame(width: 3, height: 3)
                    .offset(x: 9.5, y: 1)
                Circle().fill(HomeColors.ink)
                    .frame(width: 2.2, height: 2.2)
                    .offset(x: 2, y: -2.5)
            }
            .offset(x: 15, y: -5)
        }
        .frame(width: 44, height: 30)
        .shadow(color: .black.opacity(0.18), radius: 1.5, y: 1)
    }
}

/// A sea turtle that swims freely around the underwater module, paddling its flippers
/// and leaving a few bubbles behind. Each lap it picks one of three wandering routes at
/// random, enters from off the edge, swims across the module and leaves the other side.
/// With Reduce Motion on, it rests in one spot.
private struct SwimmingTurtle: View {
    let area: CGSize

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let lapDuration = 26.0     // slower than the car: an unhurried swim
    /// Different every time the screen appears, so the order of routes is never the same
    @State private var seed = Double.random(in: 0..<1000)

    /// Three wandering routes in unit space (0…1 across and down the module).
    /// Each starts and ends just off an edge so the turtle swims in and out of view.
    private static let routes: [[CGPoint]] = [
        // Left → right, looping up then down
        [CGPoint(x: -0.1, y: 0.15), CGPoint(x: 0.3, y: 0.25), CGPoint(x: 0.55, y: 0.1),
         CGPoint(x: 0.8, y: 0.35), CGPoint(x: 0.6, y: 0.55), CGPoint(x: 0.3, y: 0.5),
         CGPoint(x: 0.2, y: 0.75), CGPoint(x: 0.55, y: 0.9), CGPoint(x: 1.1, y: 0.8)],
        // Right → left, a wide figure-of-eight
        [CGPoint(x: 1.1, y: 0.1), CGPoint(x: 0.7, y: 0.2), CGPoint(x: 0.45, y: 0.4),
         CGPoint(x: 0.75, y: 0.62), CGPoint(x: 0.5, y: 0.78), CGPoint(x: 0.2, y: 0.6),
         CGPoint(x: 0.15, y: 0.35), CGPoint(x: -0.1, y: 0.45)],
        // Left → right low, circling up through the middle and out the bottom
        [CGPoint(x: -0.1, y: 0.65), CGPoint(x: 0.25, y: 0.45), CGPoint(x: 0.5, y: 0.6),
         CGPoint(x: 0.8, y: 0.5), CGPoint(x: 0.88, y: 0.25), CGPoint(x: 0.6, y: 0.12),
         CGPoint(x: 0.35, y: 0.3), CGPoint(x: 0.6, y: 0.85), CGPoint(x: 1.1, y: 0.92)],
    ]

    /// Smooth curve through a route's points, scaled to the module's size.
    private func swimPath(_ route: [CGPoint]) -> Path {
        let points = route.map { CGPoint(x: $0.x * area.width, y: $0.y * area.height) }
        var path = Path()
        path.move(to: points[0])
        for index in 1..<(points.count - 1) {
            // Curve towards each point and through the midpoint after it, so there are no sharp corners
            let mid = CGPoint(x: (points[index].x + points[index + 1].x) / 2,
                              y: (points[index].y + points[index + 1].y) / 2)
            path.addQuadCurve(to: mid, control: points[index])
        }
        path.addLine(to: points[points.count - 1])
        return path
    }

    /// Repeatable pseudo-random value in 0..<1.
    private func random(_ n: Double) -> Double {
        let value = sin(n * 12.9898) * 43758.5453
        return value - value.rounded(.down)
    }

    var body: some View {
        TimelineView(.animation(paused: reduceMotion)) { context in
            let time = context.date.timeIntervalSinceReferenceDate
            let lap = (time / lapDuration).rounded(.down)
            // A new random route at the start of every lap
            let routeIndex = reduceMotion ? 0 : Int(random(lap + seed) * Double(Self.routes.count))
            let progress = reduceMotion ? 0.35 : time.truncatingRemainder(dividingBy: lapDuration) / lapDuration
            let pose = TrailPose(on: swimPath(Self.routes[routeIndex]), progress: progress)
            let stroke = reduceMotion ? 0 : sin(time * 4)          // flipper beat
            let sway = reduceMotion ? 0 : sin(time * 2) * 0.08     // gentle side-to-side glide

            ZStack {
                // Bubbles trailing behind
                ForEach(0..<3, id: \.self) { index in
                    let distance = 20 + CGFloat(index) * 8
                    let size = 4 + CGFloat(index) * 1.5
                    Circle()
                        .stroke(.white.opacity(0.8 - Double(index) * 0.2), lineWidth: 1.2)
                        .frame(width: size, height: size)
                        .offset(x: -cos(pose.heading) * distance + sin(time * 3 + Double(index)) * 2,
                                y: -sin(pose.heading) * distance - CGFloat(index) * 3)
                }
                Turtle(stroke: stroke)
                    .rotationEffect(.radians(pose.heading + sway))
            }
            .position(pose.point)
            .opacity(pose.fade)
        }
    }
}

/// Top-down sea turtle, facing right (0°) before rotation.
/// Olive shell: a natural sea-turtle colour that stands out on the aqua water (4.2:1).
private struct Turtle: View {
    let stroke: Double      // -1…1, flipper beat

    var body: some View {
        ZStack {
            // Front flippers sweep forward and back; back flippers follow gently
            ForEach([-1.0, 1.0], id: \.self) { side in
                Ellipse()
                    .fill(SceneColors.turtleSkin)
                    .frame(width: 14, height: 6)
                    .rotationEffect(.degrees(side * (35 + stroke * 25)), anchor: .leading)
                    .offset(x: 9, y: side * 9)
                Ellipse()
                    .fill(SceneColors.turtleSkin)
                    .frame(width: 8, height: 5)
                    .rotationEffect(.degrees(side * (150 - stroke * 12)), anchor: .leading)
                    .offset(x: -5, y: side * 6)
            }

            // Head with two little eyes
            Circle()
                .fill(SceneColors.turtleSkin)
                .frame(width: 10, height: 10)
                .offset(x: 15)
            ForEach([-1.0, 1.0], id: \.self) { side in
                Circle()
                    .fill(HomeColors.ink)
                    .frame(width: 2, height: 2)
                    .offset(x: 17, y: side * 2.5)
            }

            // Shell: dark rim, mid plates, light centre
            Ellipse()
                .fill(SceneColors.turtleShellDark)
                .frame(width: 26, height: 21)
            Ellipse()
                .fill(SceneColors.turtleShell)
                .frame(width: 22, height: 17)
            Ellipse()
                .fill(SceneColors.turtleShellLight)
                .frame(width: 10, height: 8)
        }
        .shadow(color: .black.opacity(0.2), radius: 1.5, y: 1)
    }
}

/// Bubbles drifting up through the underwater module. Paused (but still visible) with Reduce Motion.
private struct RisingBubbles: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let bubbleCount = 28

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: reduceMotion)) { context in
            Canvas { canvas, size in
                let time = context.date.timeIntervalSinceReferenceDate
                for index in 0..<bubbleCount {
                    let seed = Double(index)
                    let radius = 1.5 + random(seed * 3.17) * 3
                    let speed = 10 + random(seed * 7.23) * 16
                    let span = size.height + 12
                    // Rising: y counts down instead of up
                    let y = size.height + 6 - (random(seed * 5.11) * span + time * speed).truncatingRemainder(dividingBy: span)
                    let x = random(seed * 1.93) * size.width + sin(time * 1.2 + seed) * 6
                    canvas.stroke(
                        Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                        with: .color(.white.opacity(0.75)),
                        lineWidth: 1
                    )
                }
            }
        }
    }

    /// Repeatable pseudo-random value in 0..<1, so each flake keeps its own lane and speed.
    private func random(_ n: Double) -> Double {
        let value = sin(n * 12.9898) * 43758.5453
        return value - value.rounded(.down)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 8. Progress model
// ═══════════════════════════════════════════════════════════════════════════

private enum NodeStatus {
    case completed, current, locked
}

/// Which lessons are done (built from the saved LearnerProfile).
/// Lessons unlock in order across all modules.
private struct CourseProgress {
    var completedIDs: Set<Int> = []

    var lessons: [Lesson] { SampleData.allLessons }
    var completedCount: Int { completedIDs.count }
    var nextLesson: Lesson? { lessons.first { !completedIDs.contains($0.id) } }

    func status(of lesson: Lesson) -> NodeStatus {
        if completedIDs.contains(lesson.id) { return .completed }
        return lesson.id == nextLesson?.id ? .current : .locked
    }

    func isComplete(_ module: SampleData.ModuleInfo) -> Bool {
        module.lessons.allSatisfy { completedIDs.contains($0.id) }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 9. Style (colours, sizes, button)
// ═══════════════════════════════════════════════════════════════════════════

/// Screen colours, all from Assets.xcassets › Colors.
private enum HomeColors {
    static let primary = Color.primaryButton         // purple buttons
    static let ink = Color.headingText
    static let secondaryInk = Color.headingText.opacity(0.6)
    static let background = Color.appBackground      // cream page
    static let card = Color.lessonAnswerBox            // white cards
    static let pillBorder = Color.imageSmallBoxColour
    static let success = Color.correctOutline
    static let warning = Color.incorrectOutline // orange "Module 1 -"
    static let flame = Color.incorrectOutline
    // Continue card colours now come from each module's ModuleTheme (card, cardTitle, cardInk)
}

/// Each module's palette and scene.
/// Hues are spaced around the wheel against the warm cream page: orange (module 1),
/// raspberry (module 2) and glacier blue (module 3), so modules never read as one.
/// Within a module: current = full accent, completed = a deeper shade, locked = a light tint.
/// Title text clears HIG's 4.5:1 on the white title box; locked numbers clear 7:1 on their tint.
private struct ModuleTheme {
    enum Scene { case forest, raceTrack, underwater }

    let scene: Scene
    let title: Color         // "Module N -" text and title-box outline
    let current: Color       // ▶ node
    let completed: Color     // ✓ node
    let locked: Color        // numbered node
    let lockedNumber: Color
    let wash: Color          // full-width background tint for the module

    // Continue card on Home: `wash` background, `card` button + outline, `cardInk` module label.
    // Contrast checked on the wash; Apple's HIG asks for 4.5:1 for text and 3:1 for shapes.
    let card: Color          // deep module colour · button + outline · white text on it ≥ 5:1
    let cardInk: Color       // darkest module shade · "MODULE N · …" label · ≥ 5.7:1 on the wash

    static func forModule(_ id: Int) -> ModuleTheme {
        switch (id - 1) % 3 {
        case 0:  forest
        case 1:  raceTrack
        default: ocean
        }
    }

    /// Module 1 keeps the original brand colours.
    static let forest = ModuleTheme(
        scene: .forest,
        title: .forestGreen,                // forest green, matching Module 1's theme · 5.2:1 on white
        current: .incorrectOutline,
        completed: .correctOutline,
        locked: .imageYellowColour,
        lockedNumber: HomeColors.ink.opacity(0.8),
        wash: .forestWash,                  // pale sage (shared with the Module 1 lesson pages)
        card: .forestGreen,                 // forest green · white 5.2:1
        cardInk: .forestInk                 // front pine · 5.8:1 on the wash
    )

    static let raceTrack = ModuleTheme(
        scene: .raceTrack,
        title: .moduleRose,        // 5.1:1 on white
        current: .moduleRose,
        completed: Color(hex: 0x7A1F47),
        locked: Color(hex: 0xEFA9C3),
        lockedNumber: Color(hex: 0x5E1636), // 7.4:1 on the tint
        wash: Color(hex: 0xF1E0E3),         // soft rose
        card: .moduleRose,         // module rose · white 5.0:1
        cardInk: Color(hex: 0x7A1F47)       // deep rose · 7.8:1 on the wash
    )

    /// Module 3 · "Dive and Verify": an underwater scene in sea teals and aquas.
    /// Coral orange (SceneColors.coral, hue 13°) is the exact colour-wheel opposite
    /// of the teal (hue 193°), so small coral and fish accents pop against the water.
    static let ocean = ModuleTheme(
        scene: .underwater,
        title: .moduleTeal,        // sea teal · 5.4:1 on white
        current: .moduleTeal,      // white ▶ on it 5.4:1
        completed: Color(hex: 0x155E75),    // deep teal · white ✓ on it 7.3:1
        locked: Color(hex: 0xA5DDE6),       // light aqua
        lockedNumber: Color(hex: 0x0B4A5C), // 6.6:1 on the light aqua
        wash: Color(hex: 0xDDF1F3),         // pale aqua water
        card: .moduleTeal,         // sea teal · white 5.4:1, 4.6:1 against the wash
        cardInk: Color(hex: 0x0B4A5C)       // deep sea · 8.4:1 on the wash
    )
}

/// Colours for the scenery and trails.
private enum SceneColors {
    // Forest
    static let dirt = Color(hex: 0xD6BD8E)
    static let pebble = Color(hex: 0xB89A6C)
    static let trunk = Color(hex: 0x7A5534)
    static let bear = Color(hex: 0x8B5A2B)        // brown fur
    static let bearDark = Color(hex: 0x5E3B1C)    // far legs and ear
    static let bearSnout = Color(hex: 0xD9B48A)   // light muzzle
    static let forestPines = [Color(hex: 0x8DB06A), Color(hex: 0x5C8C4E), Color(hex: 0x2F6340)]  // back → front

    // Race track
    static let asphalt = Color(hex: 0x4B4652)
    static let tyre = Color(hex: 0x2E2A33)
    static let cone = Color(hex: 0xF08A24)
    static let glass = Color(hex: 0xCFE6F5)
    static let smoke = Color(hex: 0x9A949E)

    // Underwater
    static let sand = Color(hex: 0xE9DAB2)              // seabed trail
    static let sandEdge = Color(hex: 0xD8C48F)
    static let kelp = [Color(hex: 0x6DBA98), Color(hex: 0x3FA37F), Color(hex: 0x2E8B6E)]  // back → front · 3.6:1+ on the water
    static let coral = Color(hex: 0xE8795A)             // opposite the teal on the colour wheel
    static let coralLight = Color(hex: 0xF4A68C)
    static let rock = Color(hex: 0x7F9AA6)
    static let rockDark = Color(hex: 0x5E7C89)
    static let turtleShell = Color(hex: 0x4F7D3A)       // olive · 4.2:1 on the water
    static let turtleShellDark = Color(hex: 0x3B5F2B)
    static let turtleShellLight = Color(hex: 0x6E9A4F)
    static let turtleSkin = Color(hex: 0x8DB86B)
}

/// Sizes for the learning path, in one place.
private enum PathStyle {
    static let nodeSize: CGFloat = 52
    static let markerColumn: CGFloat = 72
    static let sceneryColumn: CGFloat = 72     // matches the marker column so both sides balance
    static let sceneryHeight: CGFloat = 64
    static let columnGap: CGFloat = 16
    static let rowMinHeight: CGFloat = 96
    static let rowSpacing: CGFloat = 32        // the trail runs through the middle of this gap
    static let trailCornerRadius: CGFloat = 28
    static let headerBand: CGFloat = 120       // colour blend between modules; the heading sits at its centre
}

/// Purple capsule button used on the cards.
private struct HomePillStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Color.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(.promptButton, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 10. Preview
// ═══════════════════════════════════════════════════════════════════════════

#Preview("Home · full scroll") {
    NavigationStack {
        HomeView()
    }
    .previewLearner()
}
#Preview("Module 3 · underwater") {
    // Module 3 on its own, so the turtle, kelp, coral and bubbles are easy to check
    ScrollView {
        ModuleSection(
            module: SampleData.modules[2],
            washAbove: ModuleTheme.raceTrack.wash,
            progress: CourseProgress(),
            onSelect: { _ in }
        )
    }
}

#Preview("Continue card · each module") {
    // The first lesson of each module, so the card shows all three themes
    ScrollView {
        VStack(spacing: Spacing.medium) {
            ForEach(SampleData.modules) { module in
                if let lesson = module.lessons.first {
                    ContinueLessonCard(lesson: lesson) {}
                }
            }
        }
        .padding()
    }
    .background(Color.appBackground)
}


