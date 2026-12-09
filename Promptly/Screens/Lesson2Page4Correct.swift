//
//  Lesson2Page4Correct.swift
//  Promptly
//
//  Figma: 09 Lesson 2 · T3 state · Exactly right
//  Shown after the person answers the Quick check correctly.
//  Top bar → eyebrow + title → question → answers (correct one marked) → feedback card → button
//
//  Contents:
//    1. Lesson screen
//    2. Top bar            – back button + step progress
//    3. Answer option card – idle / correct
//    4. Feedback card      – celebrating Prompty + "Exactly right"
//    5. Style              – colours + button style
//    6. Previews           – full screen + each part on its own
//
//  The question, options and explanation come from lesson 2's quiz step in
//  SampleData, so text can be edited there without touching this view.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Lesson screen
// ═══════════════════════════════════════════════════════════════════════════

struct Lesson2Page4Correct: View {
    /// Called when the person taps "Complete Lesson · Get Badge".
    var onComplete: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    private let lesson = SampleData.allLessons.first { $0.id == 2 }

    /// Step 3 of lesson 2 is the "Quick check" quiz.
    private var quiz: QuizQuestion? {
        for case .quiz(let question) in lesson?.steps ?? [] {
            return question
        }
        return nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Pops back to the Quick check page on the NavigationStack.
            LessonTopBar(step: 3, totalSteps: lesson?.steps.count ?? 3) {
                dismiss()
            }
            .padding(.bottom, Spacing.medium)

            if let quiz {
                ScrollView {
                    content(quiz: quiz)
                }
                .scrollIndicators(.hidden)
            }

            Spacer(minLength: Spacing.small)

            Button("Complete Lesson · Get Badge", action: onComplete)
                .buttonStyle(LessonPrimaryButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.vertical, Spacing.medium)
        .background(LessonColors.background.ignoresSafeArea())
    }

    private func content(quiz: QuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text("TRY IT YOURSELF")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(LessonColors.eyebrow)
                Text("Quick check")
                    .font(.largeTitle.weight(.heavy))
                    .fontDesign(.rounded)
                    .foregroundStyle(LessonColors.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(quiz.question)
                    .font(.body)
                    .foregroundStyle(LessonColors.secondaryInk)
                    .padding(.top, Spacing.xSmall)
            }

            VStack(spacing: Spacing.small) {
                ForEach(quiz.options) { option in
                    AnswerOptionCard(option: option, isCorrect: option.id == quiz.correctOptionID)
                }
            }

            FeedbackCard(message: quiz.successBody)
                .padding(.top, Spacing.small)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 2. Top bar (back · step progress)
// ═══════════════════════════════════════════════════════════════════════════

private struct LessonTopBar: View {
    let step: Int
    let totalSteps: Int
    let onBack: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(LessonColors.ink)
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
// MARK: - 3. Answer option card
// ═══════════════════════════════════════════════════════════════════════════

/// Letter badge, option text and a status circle on the right.
/// Read-only here: the correct answer is highlighted, the rest stay plain.
private struct AnswerOptionCard: View {
    let option: QuizOption
    let isCorrect: Bool

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            Text(option.id)
                .font(.headline.weight(.bold))
                .foregroundStyle(isCorrect ? .white : LessonColors.ink)
                .frame(width: 32, height: 32)
                .background(isCorrect ? Color.correctOutline : LessonColors.letterBadge,
                            in: .rect(cornerRadius: 8))

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(option.text)
                    .font(.body)
                    .foregroundStyle(LessonColors.ink)
                if isCorrect {
                    Text("Selected · Correct answer")
                        .font(.footnote.weight(.bold))
                        .foregroundStyle(LessonColors.correctInk)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            statusIcon
        }
        .padding(.horizontal, Spacing.medium)
        .padding(.vertical, 12)
        .background(isCorrect ? Color.correctFill : Color.lessonAnswerBox, in: .rect(cornerRadius: 24))
        .overlay {
            if isCorrect {
                RoundedRectangle(cornerRadius: 24).stroke(Color.correctOutline, lineWidth: 1.5)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Option \(option.id): \(option.text)")
        .accessibilityValue(isCorrect ? "Selected, correct answer" : "")
    }

    /// Filled check for the correct answer, empty ring otherwise.
    @ViewBuilder
    private var statusIcon: some View {
        if isCorrect {
            Image(systemName: "checkmark.circle.fill")
                .font(.title)
                .foregroundStyle(.white, Color.correctOutline)
        } else {
            Circle()
                .stroke(LessonColors.secondaryInk, lineWidth: 1.5)
                .frame(width: 28, height: 28)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. Feedback card
// ═══════════════════════════════════════════════════════════════════════════

/// Celebrating Prompty beside "Exactly right" and the explanation.
private struct FeedbackCard: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            PromptyMascot(height: 64)
                .frame(width: 72, height: 72)
                .background(LessonColors.mascotBackground, in: .rect(cornerRadius: 4))
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text("Exactly right")
                    .font(.headline.weight(.heavy))
                    .fontDesign(.rounded)
                Text(message)
                    .font(.body)
            }
            .foregroundStyle(LessonColors.correctInk)

            Spacer(minLength: 0)
        }
        .padding(Spacing.medium)
        .padding(.bottom, Spacing.large)
        .background(Color.correctFill, in: .rect(cornerRadius: 24))
        .accessibilityElement(children: .combine)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 5. Style
// ═══════════════════════════════════════════════════════════════════════════

/// Lesson screen colours. All come from Assets.xcassets → Colors
/// (Xcode auto-generates `Color.<assetName>` for every colour set).
private enum LessonColors {
    static let primary = Color.primaryButton             // purple progress + button
    static let ink = Color.headingText
    static let secondaryInk = Color.headingText.opacity(0.75)
    static let eyebrow = Color.subheadingText         // brown "TRY IT YOURSELF"
    static let background = Color.appBackground      // cream page
    static let track = Color.progressTrackColour        // unfinished progress steps
    static let closeButton = Color.backButtonColour
    static let letterBadge = Color.letterBadgeColour    // B / C on unselected answers
    static let correctInk = Color.correctTextColour     // "Exactly right" + caption
    static let mascotBackground = Color.appBackground
}

/// Full-width capsule button.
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
// MARK: - 6. Previews
// ═══════════════════════════════════════════════════════════════════════════

/// Lesson 2's quiz, used by the part previews below.
private let previewQuiz: QuizQuestion? = SampleData.allLessons
    .first { $0.id == 2 }?
    .steps
    .lazy
    .compactMap { step -> QuizQuestion? in
        if case .quiz(let question) = step { return question }
        return nil
    }
    .first

#Preview("Lesson 2 · Exactly right") {
    Lesson2Page4Correct()
}

#Preview("Answer cards") {
    if let previewQuiz {
        VStack(spacing: Spacing.medium) {
            AnswerOptionCard(option: previewQuiz.options[0], isCorrect: true)
            AnswerOptionCard(option: previewQuiz.options[1], isCorrect: false)
        }
        .padding()
        .background(LessonColors.background)
    }
}

#Preview("Feedback card") {
    if let previewQuiz {
        FeedbackCard(message: previewQuiz.successBody)
            .padding()
            .background(LessonColors.background)
    }
}
