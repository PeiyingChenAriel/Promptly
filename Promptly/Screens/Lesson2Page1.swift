//
//  Lesson2Page1.swift
//  Promptly
//
//  Figma: 05 Lesson 2 · T1 Concept
//  Top bar → title → role illustration → body → tip card → Continue
//
//  Contents:
//    1. Lesson screen
//    2. Top bar          – close button + step progress
//    3. Role scene       – Prompty surrounded by tappable role chips
//    4. Tip card
//    5. Style            – colours + button style
//    6. Preview
//
//  The copy comes from lesson 2's first step in SampleData, so text can be
//  edited there without touching this view.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Lesson screen
// ═══════════════════════════════════════════════════════════════════════════

struct Lesson2Page1: View {
    /// Called when the person finishes the lesson (Continue on the last page).
    var onContinue: () -> Void = {}
    /// Called when the person taps the back arrow; should return to Home.
    var onClose: () -> Void = {}
    /// Called from the badge pop-up's "See my awards"; should open the Awards tab.
    var onSeeAwards: () -> Void = {}

    @State private var showsPage2 = false

    private let lesson = SampleData.allLessons.first { $0.id == 2 }

    /// Step 1 of lesson 2 is the "Why roles work" concept.
    private var concept: ConceptContent? {
        guard case .concept(let content) = lesson?.steps.first else { return nil }
        return content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LessonTopBar(step: 1, totalSteps: lesson?.steps.count ?? 3, onClose: onClose)
            .padding(.bottom, Spacing.small)

            if let lesson, let concept {
                ScrollView {
                    content(lesson: lesson, concept: concept)
                }
                .scrollIndicators(.hidden)
            }

            Spacer(minLength: Spacing.medium)

            Button {
                showsPage2 = true
            } label: {
                HStack(spacing: Spacing.small) {
                    Text("Continue")
                    Image(systemName: "arrow.right")
                }
            }
            .buttonStyle(LessonPrimaryButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, Spacing.medium)
        .background(LessonColors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        // Page 2 is pushed onto the enclosing NavigationStack, so its back
        // button (dismiss) returns here.
        .navigationDestination(isPresented: $showsPage2) {
            Lesson2Page2(onContinue: onContinue, onSeeAwards: onSeeAwards)
                .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func content(lesson: Lesson, concept: ConceptContent) -> some View {
        VStack(alignment: .leading, spacing: Spacing.large) {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(concept.title)
                    .font(.largeTitle.weight(.heavy))
                    .fontDesign(.rounded)
                    .foregroundStyle(LessonColors.ink)
                    .accessibilityAddTraits(.isHeader)
            }

            RoleScene(chips: concept.chips)

            Text(concept.body)
                .font(.title3)
                .foregroundStyle(LessonColors.ink)
                .padding(.horizontal, Spacing.xSmall)
                .padding(.bottom, Spacing.medium)

            LessonTipCard(title: concept.tipTitle, message: concept.tipBody)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 2. Top bar (close · step progress)
// ═══════════════════════════════════════════════════════════════════════════

private struct LessonTopBar: View {
    let step: Int
    let totalSteps: Int
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onClose) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(LessonColors.secondaryInk)
                    .frame(width: 44, height: 44)
                    .background(LessonColors.closeButton, in: Circle())
            }
            .accessibilityLabel("Back")

            // One segment per step; finished steps are filled in.
            HStack(spacing: 4) {
                ForEach(1...totalSteps, id: \.self) { index in
                    Capsule()
                        .fill(index <= step ? LessonColors.primary : LessonColors.track)
                        .frame(height: 6)
                }
            }
            .accessibilityHidden(true)

            Text("Step \(step) of \(totalSteps)")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(LessonColors.secondaryInk)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 3. Role scene (Prompty + role chips)
// ═══════════════════════════════════════════════════════════════════════════

/// Sky-and-hill illustration with Prompty in the middle and a role chip in
/// each corner. Tapping a chip highlights it.
private struct RoleScene: View {
    let chips: [ConceptChip]

    @State private var selectedLabel = "Tutor"

    /// Where each chip sits, as a fraction of the scene's width and height
    /// (matches the Figma layout: Editor, Coach, Marker, Tutor).
    private let chipPositions: [UnitPoint] = [
        UnitPoint(x: 0.19, y: 0.24),
        UnitPoint(x: 0.82, y: 0.37),
        UnitPoint(x: 0.25, y: 0.83),
        UnitPoint(x: 0.78, y: 0.88)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                LessonColors.sky
                hill

                orbit
                    .position(x: proxy.size.width / 2, y: proxy.size.height * 0.51)

                ForEach(Array(zip(chips, chipPositions)), id: \.0.label) { chip, position in
                    RoleChip(chip: chip, isSelected: chip.label == selectedLabel) {
                        withAnimation(.spring(duration: 0.3)) {
                            selectedLabel = chip.label
                        }
                    }
                    .position(x: proxy.size.width * position.x,
                              y: proxy.size.height * position.y)
                }
            }
        }
        .frame(height: 205)
        .clipShape(.rect(cornerRadius: 28))
    }

    /// Gentle wave of green along the bottom of the scene.
    private var hill: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let height = proxy.size.height
            Path { path in
                path.move(to: CGPoint(x: 0, y: height * 0.75))
                path.addCurve(to: CGPoint(x: width, y: height * 0.68),
                              control1: CGPoint(x: width * 0.35, y: height * 0.55),
                              control2: CGPoint(x: width * 0.65, y: height * 0.85))
                path.addLine(to: CGPoint(x: width, y: height))
                path.addLine(to: CGPoint(x: 0, y: height))
                path.closeSubpath()
            }
            .fill(LessonColors.hill)
        }
        .accessibilityHidden(true)
    }

    /// Prompty in a purple ring, inside a dashed orbit.
    private var orbit: some View {
        ZStack {
            Circle()
                .stroke(Color.white, style: StrokeStyle(lineWidth: 1.5, dash: [4, 5]))
                .frame(width: 128, height: 128)

            PromptyMascot(height: 70)
                .offset(y: 8)
                .frame(width: 72, height: 72)
                .background(LessonColors.mascotBackground)
                .clipShape(Circle())
                .overlay(Circle().stroke(LessonColors.primary, lineWidth: 4))
        }
    }
}

private struct RoleChip: View {
    let chip: ConceptChip
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 6) {
                Image(systemName: chip.symbol)
                    .font(.caption)
                Text(chip.label)
                    .font(.subheadline.weight(.bold))
            }
            .foregroundStyle(LessonColors.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(isSelected ? LessonColors.highlight : Color.white,
                        in: .rect(cornerRadius: 8))
            .shadow(color: .black.opacity(0.08), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
        .accessibilityHint(chip.example)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. Tip card
// ═══════════════════════════════════════════════════════════════════════════

private struct LessonTipCard: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            Image(systemName: "lightbulb")
                .font(.headline)
                .foregroundStyle(LessonColors.ink)
                .frame(width: 32, height: 32)
                .background(LessonColors.highlight, in: .rect(cornerRadius: 8))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(title)
                    .font(.headline.weight(.heavy))
                    .fontDesign(.rounded)
                    .foregroundStyle(LessonColors.ink)
                Text(message)
                    .font(.body)
                    .foregroundStyle(LessonColors.secondaryInk)
            }

            Spacer(minLength: 0)
        }
        .padding(Spacing.medium)
        .background(LessonColors.tipBackground, in: .rect(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(LessonColors.highlight, lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 5. Style
// ═══════════════════════════════════════════════════════════════════════════

/// Lesson screen colours. Shared ones come from Assets.xcassets → Colors
/// (Xcode auto-generates `Color.<assetName>` for every colour set).
private enum LessonColors {
    static let primary = Color.forestGreen             // Module 1 green progress + button · white text 5.2:1
    static let ink = Color.headingText
    static let secondaryInk = Color.headingText.opacity(0.75)
    static let background = Color.forestGradient       // Module 1 sage gradient page
    static let track = Color.white.opacity(0.7)        // unfinished progress steps
    static let closeButton = Color.white.opacity(0.7)
    static let sky = Color.imageSkyColour
    static let hill = Color.imageGroundColour
    static let mascotBackground = Color.appBackground
    static let highlight = Color.imageYellowColour           // selected chip, tip icon + border
    static let tipBackground = Color(hex: 0xFCF5E2)
}

/// Full-width purple capsule button.
private struct LessonPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.heavy))
            .fontDesign(.rounded)
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(LessonColors.primary, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 6. Preview
// ═══════════════════════════════════════════════════════════════════════════

#Preview("Lesson 2 · Page 1") {
    NavigationStack {
        Lesson2Page1()
    }
}
