//
//  ModuleBadgeStack.swift
//  Promptly
//
//  The module cards on the Awards page, stacked like passes in Apple Wallet:
//  the front card shows its lesson badges, and the cards behind peek out above it.
//
//  The cards are always stacked. The module the learner is working on (the one
//  with their next unfinished lesson) is in front, and the stack rotates to the
//  next module by itself once the current one is finished.
//  Tap a card that's peeking out (or swipe the front card down) to bring it forward;
//  opening the Awards tab again goes back to the current module.
//
//  Badge images come from Data/BadgeArt.swift, progress from the saved LearnerProfile.
//

import SwiftUI

struct ModuleBadgeStack: View {
    // True while the Awards tab is showing; opening it brings the current module to the front
    var isActive = true
    
    @Environment(LearnerProfile.self) private var learner
    // HIG: with Reduce Motion on, cards swap with a simple fade instead of sliding
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // Module IDs from back to front; the last one is the card in front
    @State private var order: [Int] = SampleData.modules.map(\.id).reversed()
    // Lets a card smoothly turn into a peeking strip (and back) as the order changes
    @Namespace private var cardSpace
    
    /// The module the learner is working on: the one with their next unfinished lesson
    /// (or the last module once everything is finished).
    private var currentModuleID: Int {
        let next = SampleData.allLessons.first { !learner.hasCompleted($0.id) }
        return next.flatMap { SampleData.module(containing: $0.id)?.id }
            ?? SampleData.modules.last?.id ?? 1
    }
    
    /// The given module in front, with the others peeking above it in reverse course order
    /// (e.g. Module 3, Module 2, then Module 1 in front).
    private func stack(withFront front: Int) -> [Int] {
        SampleData.modules.map(\.id).filter { $0 != front }.reversed() + [front]
    }
    
    // How much of each card behind shows above the front card
    private let peekHeight: CGFloat = 52
    // How far each card slides under the one in front of it
    private let overlap: CGFloat = 20
    
    var body: some View {
        VStack(spacing: -overlap) {
            // Cards behind: only their header strip shows, oldest at the top
            ForEach(order.dropLast(), id: \.self) { moduleID in
                Button {
                    bringToFront(moduleID)
                } label: {
                    peekingStrip(moduleID)
                }
                .buttonStyle(.plain)
                .matchedGeometryEffect(id: moduleID, in: cardSpace)
                .transition(.opacity)
                .accessibilityHint("Shows this module's badges")
            }
            
            // The front card, with all of its lesson badges
            if let front = order.last {
                frontCard(front)
                    .matchedGeometryEffect(id: front, in: cardSpace)
                    .transition(.opacity)
                    // Swipe the front card down to send it to the back
                    .gesture(
                        DragGesture(minimumDistance: 20).onEnded { value in
                            if value.translation.height > 60 { sendFrontToBack() }
                        }
                    )
                    // The same action without a swipe, for VoiceOver and Switch Control
                    .accessibilityAction(named: "Show the next module") { sendFrontToBack() }
            }
        }
        // A light tap when the person taps or swipes to change the front card
        .sensoryFeedback(.impact(weight: .light), trigger: order)
        // Opening the Awards tab (and first appearing) shows the current module in front, no animation
        .onChange(of: isActive, initial: true) { _, active in
            if active { order = stack(withFront: currentModuleID) }
        }
        // Finishing a module rotates the stack to the next one
        .onChange(of: currentModuleID) { _, newModule in
            withAnimation(rotate) {
                order = stack(withFront: newModule)
            }
        }
    }
    
    // MARK: - Moving cards
    
    /// Slides cards with a gentle spring, or a plain fade with Reduce Motion on.
    private var rotate: Animation {
        reduceMotion ? .easeInOut(duration: 0.25) : .spring(duration: 0.55, bounce: 0.25)
    }
    
    private func bringToFront(_ moduleID: Int) {
        withAnimation(rotate) {
            order.removeAll { $0 == moduleID }
            order.append(moduleID)
        }
    }
    
    private func sendFrontToBack() {
        guard order.count > 1, let front = order.last else { return }
        withAnimation(rotate) {
            order.removeLast()
            order.insert(front, at: 0)
        }
    }
    
    // MARK: - Cards
    
    /// Header row shared by the front card and the peeking strips.
    private func header(_ module: SampleData.ModuleInfo) -> some View {
        HStack(spacing: Spacing.small) {
            VStack(alignment: .leading, spacing: 2) {
                // Module colour: green, rose, teal (all ≥ 5:1 on white)
                Text("Module \(module.id)")
                    .font(.caption.bold())
                    .textCase(.uppercase)
                    .foregroundStyle(BadgeArt.moduleColor(module.id))
                
                Text(module.title)
                    .font(.headline)
                    .lineLimit(1)
            }
            
            Spacer()
            
            Text("\(learner.lessonsDone(in: module)) of \(module.lessons.count) lessons")
                .font(.caption.bold())
                .foregroundStyle(.secondary)
        }
    }
    
    /// A card behind the front one: just its header strip shows.
    private func peekingStrip(_ moduleID: Int) -> some View {
        let module = SampleData.modules[moduleID - 1]
        return ZStack(alignment: .top) {
            cardBackground(moduleID)
            
            header(module)
                .padding(.horizontal, Spacing.medium)
                .frame(height: peekHeight)
        }
        .frame(height: peekHeight + overlap)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
    
    /// The card in front: header, one badge per lesson, and the module trophy if it has one.
    private func frontCard(_ moduleID: Int) -> some View {
        let module = SampleData.modules[moduleID - 1]
        return ZStack(alignment: .top) {
            cardBackground(moduleID)
            
            VStack(alignment: .leading, spacing: Spacing.medium) {
                header(module)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                
                // Lesson badges: earned once the lesson is finished, locked until then.
                // The lock is drawn into the locked images.
                HStack {
                    ForEach(Array(module.lessons.enumerated()), id: \.element.id) { index, lesson in
                        let earned = learner.hasEarnedBadge(forLesson: lesson.id)
                        VStack(spacing: Spacing.xSmall) {
                            Image(BadgeArt.lesson(position: index + 1, earned: earned))
                                .resizable()
                                .scaledToFit()
                                .frame(width: 44, height: 44)
                            
                            Text("L\(index + 1)")
                                .font(.caption.bold())
                            
                            Text(earned ? "Earned" : "Locked")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel("Lesson \(index + 1), \(lesson.title), \(earned ? "earned" : "locked")")
                    }
                }
                
                if module.trophyBadgeID != nil {
                    trophyBox(module)
                }
            }
            .padding(Spacing.medium)
        }
        // Hug the content, so the card never stretches to fill extra space
        .fixedSize(horizontal: false, vertical: true)
    }
    
    /// White card with a thin outline in the module's colour, so each card reads as its own pass.
    private func cardBackground(_ moduleID: Int) -> some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(.white)
            .overlay(
                RoundedRectangle(cornerRadius: 24)
                    .stroke(BadgeArt.moduleColor(moduleID).opacity(0.35), lineWidth: 1)
            )
            // Soft upward shadow so each card looks like it sits on top of the one behind
            .shadow(color: .black.opacity(0.08), radius: 6, y: -2)
    }
    
    /// Module trophy inside a cream box; unlocks once every lesson in the module is finished.
    private func trophyBox(_ module: SampleData.ModuleInfo) -> some View {
        let done = learner.lessonsDone(in: module)
        let complete = done == module.lessons.count
        return ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.trophyBox)
            
            HStack(spacing: Spacing.medium) {
                ZStack(alignment: .bottomTrailing) {
                    Image(complete ? "badge-foundations-trophy-earned" : "badge-foundations-trophy-locked")
                        .resizable()
                        .scaledToFit()
                    
                    if !complete {
                        ZStack {
                            Circle()
                                .fill(.black.opacity(0.8))
                                .frame(width: 20, height: 20)
                            
                            Image(systemName: "lock.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(.white)
                        }
                    }
                }
                .frame(width: 64, height: 64)
                .accessibilityHidden(true)
                
                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    Text("Module award")
                        .font(.caption2.bold())
                        .textCase(.uppercase)
                        .foregroundStyle(.subheadingText)
                    
                    Text("Foundations trophy")
                        .font(.headline)
                    
                    Text("Finish all \(module.lessons.count) lessons")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    ProgressView(value: Double(done), total: Double(module.lessons.count))
                        .tint(.badgeGreen)
                }
            }
            .padding(Spacing.medium)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ScrollView {
        ModuleBadgeStack()
            .padding()
    }
    .background(.appBackground)
    .previewLearner()
}

