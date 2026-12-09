//
//  AwardPopUP.swift
//  Promptly
//
//  Created by Jatin Yarlagadda  on 7/12/2026.
//
//  Figma: Lesson 2 complete · Badge earned
//  Shown as a sheet after the person answers the Quick check correctly
//  and taps "Complete Lesson · Get Badge".
//
//  The badge pops in first on its own with a burst of confetti, then
//  glides into its spot beside Prompty as the rest of the content fades in.
//

import SwiftUI

struct AwardPopUP: View {
    // Opens the Awards page so the person can see their new badge
    var onSeeAwards: () -> Void = {}
    // Finishes the lesson and goes back to the home screen
    var onBackHome: () -> Void = {}
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    
    // False while the badge is shown on its own, true once the full content is in
    @State private var showsContent = false
    // Drives the badge's pop-in scale during the intro
    @State private var badgePoppedIn = false
    // Lets the badge travel from the centre of the intro to its spot beside Prompty
    @Namespace private var badgeNamespace
    
    var body: some View {
        ZStack {
            if showsContent {
                content
                    .transition(.opacity)
            } else {
                badgeIntro
                    .transition(.opacity)
            }
        }
        // Close button in the top trailing corner, available the whole time
        .overlay(alignment: .topTrailing) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.headingText)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.backButtonColour))
            }
            .accessibilityLabel("Close")
            .padding(Spacing.medium)
        }
        .background(Color.appBackground)
        .sensoryFeedback(.success, trigger: badgePoppedIn)
        .task {
            // Pop the badge in, let the confetti play, then bring in the content
            withAnimation(.spring(duration: 0.5, bounce: 0.45)) {
                badgePoppedIn = true
            }
            try? await Task.sleep(for: .seconds(reduceMotion ? 0.8 : 1.6))
            withAnimation(.spring(duration: 0.6, bounce: 0.2)) {
                showsContent = true
            }
        }
    }
    
    // Step 1: the badge alone in the middle of the sheet with a burst of confetti
    private var badgeIntro: some View {
        ZStack {
            if !reduceMotion {
                BadgeConfetti()
            }
            
            Image("badge-lesson-2-earned")
                .resizable()
                .scaledToFit()
                .matchedGeometryEffect(id: "badge", in: badgeNamespace)
                .frame(width: 200, height: 200)
                .scaleEffect(badgePoppedIn || reduceMotion ? 1 : 0.3)
                .opacity(badgePoppedIn ? 1 : 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement()
        .accessibilityLabel("Clear roles badge earned")
    }
    
    // Step 2: the full pop-up content
    private var content: some View {
        ScrollView {
            VStack(spacing: Spacing.large) {
                
                // Eyebrow on the leading edge, matching the lesson pages
                Text("Lesson 2 complete")
                    .font(.title3.weight(.heavy))
                    .textCase(.uppercase)
                    .foregroundStyle(.subheadingText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                // Celebration: Prompty jumps with confetti, the earned badge sits beside him
                ZStack(alignment: .bottomTrailing) {
                    PromptyMascot(height: 190, greeting: .celebrate)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.medium)
                    
                    Image("badge-lesson-2-earned")
                        .resizable()
                        .scaledToFit()
                        .matchedGeometryEffect(id: "badge", in: badgeNamespace)
                        .frame(width: 120, height: 120)
                        // Let the badge hang slightly past the art, like the Figma frame
                        .offset(x: Spacing.large, y: -Spacing.large)
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, Spacing.large)
                
                Text("Badge earned!")
                    .font(.largeTitle.weight(.heavy))
                    .fontDesign(.rounded)
                    .foregroundStyle(.headingText)
                    .accessibilityAddTraits(.isHeader)
                
                // Badge card: the badge beside its name, with equal padding on every side
                HStack(spacing: Spacing.medium) {
                    Image("badge-lesson-2-earned")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 56, height: 56)
                        .accessibilityHidden(true)
                    
                    VStack(alignment: .leading, spacing: Spacing.xSmall) {
                        // The badge name stands out in bold purple
                        Text("Clear roles")
                            .font(.title3.bold())
                            .fontDesign(.rounded)
                            .foregroundStyle(Color.primaryButton)
                        
                        Text("Added to your Awards")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    
                    Spacer(minLength: 0)
                }
                .padding(Spacing.medium)
                .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                .accessibilityElement(children: .combine)
            }
            .padding(.horizontal, Spacing.large)
            .padding(.top, Spacing.xLarge)
        }
        .scrollIndicators(.hidden)
        // Buttons stay pinned to the bottom so they're always in reach
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: Spacing.medium) {
                Button(action: onSeeAwards) {
                    Label("See my awards", systemImage: "trophy")
                }
                .buttonStyle(AwardButtonStyle(fill: Color.primaryButton, text: .white))
                
                Button("Back to home", action: onBackHome)
                    .buttonStyle(AwardButtonStyle(fill: .white, text: .headingText))
            }
            .padding(.horizontal, Spacing.large)
            .padding(.vertical, Spacing.medium)
            .background(Color.appBackground)
        }
    }
}

// A one-off burst of confetti from the centre, played behind the badge during the intro
private struct BadgeConfetti: View {
    private struct Piece {
        let angle: Double
        let speed: Double
        let spin: Double
        let width: Double
        let color: Color
    }
    
    private static let colors: [Color] = [
        Color(hex: 0xFFC83D), Color(hex: 0xFF6FA8), Color(hex: 0x8E6CF0),
        Color(hex: 0x2BB3A3), Color(hex: 0xFF7A3D), Color(hex: 0x4AA8FF),
    ]
    
    // Random values are picked once, so every frame draws the same pieces
    @State private var pieces: [Piece] = (0..<36).map { index in
        Piece(
            angle: .random(in: 0..<(2 * .pi)),
            speed: .random(in: 260...480),
            spin: .random(in: -8...8),
            width: .random(in: 8...14),
            color: colors[index % colors.count]
        )
    }
    @State private var startDate = Date()
    
    var body: some View {
        TimelineView(.animation) { context in
            let age = context.date.timeIntervalSince(startDate)
            
            Canvas { canvas, size in
                // Fade out over the last half second
                canvas.opacity = max(0, 1 - (age - 1.1) / 0.5)
                
                for piece in pieces {
                    // Air drag slows the burst quickly; gravity then pulls the pieces down
                    let drag = 3.0
                    let travel = piece.speed * (1 - exp(-drag * age)) / drag
                    let x = size.width / 2 + cos(piece.angle) * travel
                    let y = size.height / 2 + sin(piece.angle) * travel + 160 * age * age
                    
                    var confetti = canvas
                    confetti.translateBy(x: x, y: y)
                    confetti.rotate(by: .radians(piece.angle + age * piece.spin))
                    confetti.fill(
                        Path(roundedRect: CGRect(x: -piece.width / 2, y: -3, width: piece.width, height: 6), cornerRadius: 2),
                        with: .color(piece.color)
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// Full-width capsule button with a subtle outline, used for both buttons on the pop-up
private struct AwardButtonStyle: ButtonStyle {
    let fill: Color
    let text: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.heavy))
            .fontDesign(.rounded)
            .foregroundStyle(text)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Capsule().fill(fill))
            .overlay(Capsule().stroke(.black.opacity(0.08), lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

#Preview {
    Color.gray
        .sheet(isPresented: .constant(true)) {
            AwardPopUP()
                .presentationDragIndicator(.visible)
        }
}
