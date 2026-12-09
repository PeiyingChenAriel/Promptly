//
//  Lesson2Page3.swift
//  Promptly
//
//  Figma: 08 Lesson 2 · T3 Quick check (+ "Almost there" state)
//  Top bar → title → question → answer options → feedback card → button
//
//  Contents:
//    1. Lesson screen
//    2. Top bar            – back button + step progress
//    3. Answer option card – idle / correct / wrong
//    4. Feedback card      – Prompty + "Exactly right" or "Almost there"
//    5. Style              – colours + button style
//    6. Previews           – full screen + each part on its own
//
//  The question, options and hints come from lesson 2's quiz step in
//  SampleData, so text can be edited there without touching this view.
//

import SwiftUI

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Lesson screen
// ═══════════════════════════════════════════════════════════════════════════

struct Lesson2Page3: View {
    /// Called when the person taps "Complete Lesson · Get Badge" after answering correctly.
    var onContinue: () -> Void = {}
    /// Called from the badge pop-up's "See my awards"; closes the lesson and opens the Awards tab.
    var onSeeAwards: () -> Void = {}

    @Environment(\.dismiss) private var dismiss

    /// The option the person tapped, or nil before they answer.
    @State private var selectedOptionID: String?

    /// Shows the "Badge earned!" pop-up after "Complete Lesson · Get Badge".
    @State private var showsAward = false
    /// Which pop-up button was tapped; acted on once the sheet has closed.
    @State private var awardNextStep: AwardNextStep?

    private enum AwardNextStep { case awards, home }

    private let lesson = SampleData.allLessons.first { $0.id == 2 }

    /// Step 3 of lesson 2 is the "Quick check" quiz.
    private var quiz: QuizQuestion? {
        for case .quiz(let question) in lesson?.steps ?? [] {
            return question
        }
        return nil
    }

    private var selectedOption: QuizOption? {
        quiz?.options.first { $0.id == selectedOptionID }
    }

    private var isCorrect: Bool {
        selectedOptionID != nil && selectedOptionID == quiz?.correctOptionID
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LessonTopBar(step: 3, totalSteps: lesson?.steps.count ?? 3) {
                dismiss()
            }
            .padding(.bottom, Spacing.small)

            if let quiz {
                ScrollViewReader { proxy in
                    ScrollView {
                        content(quiz: quiz)
                    }
                    .scrollIndicators(.hidden)
                    // Fallback for small screens / large text: bring the
                    // feedback card fully into view once it appears.
                    .onChange(of: selectedOptionID) { _, newValue in
                        guard newValue != nil else { return }
                        withAnimation(.spring(duration: 0.3)) {
                            proxy.scrollTo(feedbackCardID, anchor: .bottom)
                        }
                    }
                }
            }

            Spacer(minLength: Spacing.small)

            actionButton
        }
        .padding(.horizontal, 20)
        .padding(.vertical, Spacing.medium)
        .background(LessonColors.background.ignoresSafeArea())
        .sensoryFeedback(trigger: selectedOptionID) { _, newValue in
            guard newValue != nil else { return nil }
            return isCorrect ? .success : .error
        }
        // Wait for the sheet to finish closing before moving on, so two
        // presentations never animate at the same time.
        .sheet(isPresented: $showsAward, onDismiss: handleAwardDismiss) {
            AwardPopUP(
                onSeeAwards: {
                    awardNextStep = .awards
                    showsAward = false
                },
                onBackHome: {
                    awardNextStep = .home
                    showsAward = false
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private func handleAwardDismiss() {
        switch awardNextStep {
        case .awards: onSeeAwards()
        case .home: onContinue()
        case nil: break   // Closed with ✕ or a swipe: stay on the Quick check
        }
        awardNextStep = nil
    }

    private func content(quiz: QuizQuestion) -> some View {
        VStack(alignment: .leading, spacing: Spacing.medium) {
            VStack(alignment: .leading, spacing: Spacing.xSmall) {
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
                    AnswerOptionCard(option: option, state: state(of: option, in: quiz)) {
                        withAnimation(.spring(duration: 0.3)) {
                            selectedOptionID = option.id
                        }
                    }
                    // Once answered, options lock until "Try again".
                    .disabled(selectedOptionID != nil)
                }
            }

            if let selectedOption {
                FeedbackCard(
                    isCorrect: isCorrect,
                    message: isCorrect ? quiz.successBody : selectedOption.hint ?? ""
                )
                .id(feedbackCardID)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
    }

    private let feedbackCardID = "feedbackCard"

    private func state(of option: QuizOption, in quiz: QuizQuestion) -> AnswerOptionCard.AnswerState {
        guard option.id == selectedOptionID else { return .idle }
        return option.id == quiz.correctOptionID ? .correct : .wrong
    }

    /// Disabled Continue before answering, Try again after a wrong answer,
    /// Complete Lesson · Get Badge after the right one.
    @ViewBuilder
    private var actionButton: some View {
        if selectedOptionID != nil && !isCorrect {
            Button("Try again") {
                withAnimation(.spring(duration: 0.3)) {
                    selectedOptionID = nil
                }
            }
            .buttonStyle(LessonPrimaryButtonStyle(fill: LessonColors.ink))
        } else if isCorrect {
            // The feedback card already shows "Exactly right", so award
            // the badge here instead of pushing a separate correct page.
            Button("Complete Lesson · Get Badge") {
                showsAward = true
            }
            .buttonStyle(LessonPrimaryButtonStyle(fill: LessonColors.primary))
        } else {
            Button {
            } label: {
                HStack(spacing: Spacing.small) {
                    Text("Continue")
                    Image(systemName: "arrow.right")
                }
            }
            .buttonStyle(LessonPrimaryButtonStyle(fill: LessonColors.primary))
            .disabled(true)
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
// MARK: - 3. Answer option card
// ═══════════════════════════════════════════════════════════════════════════

/// Letter badge, option text and a status circle on the right.
private struct AnswerOptionCard: View {
    enum AnswerState {
        case idle, correct, wrong

        var background: Color {
            switch self {
            case .idle: .lessonAnswerBox
            // White, not pale green: on the green lesson page a green card would blend in
            case .correct: .white
            case .wrong: .incorrectFill
            }
        }

        /// Card border and letter badge colour once selected.
        var accent: Color? {
            switch self {
            case .idle: nil
            case .correct: .successGreen
            case .wrong: .incorrectOutline
            }
        }

        /// Thicker border on the correct answer so the green edge is easy to spot.
        var borderWidth: CGFloat {
            self == .correct ? 2 : 1.5
        }

        var caption: String? {
            switch self {
            case .idle: nil
            case .correct: "Selected · Correct"
            case .wrong: "Selected · Not quite right"
            }
        }
    }

    let option: QuizOption
    let state: AnswerState
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: Spacing.medium) {
                Text(option.id)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(state.accent == nil ? LessonColors.ink : .white)
                    .frame(width: 32, height: 32)
                    .background(state.accent ?? LessonColors.letterBadge, in: .rect(cornerRadius: 8))

                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    Text(option.text)
                        .font(.body)
                        .foregroundStyle(LessonColors.ink)
                        .multilineTextAlignment(.leading)
                    if let caption = state.caption {
                        Text(caption)
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(LessonColors.feedbackInk(isCorrect: state == .correct))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                statusIcon
            }
            .padding(.horizontal, Spacing.medium)
            .padding(.vertical, 12)
            .background(state.background, in: .rect(cornerRadius: 24))
            .overlay {
                if let accent = state.accent {
                    RoundedRectangle(cornerRadius: 24).stroke(accent, lineWidth: state.borderWidth)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Option \(option.id): \(option.text)")
        .accessibilityValue(state.caption ?? "")
    }

    /// Empty ring until selected, then a filled check or cross.
    @ViewBuilder
    private var statusIcon: some View {
        switch state {
        case .idle:
            Circle()
                .stroke(LessonColors.secondaryInk, lineWidth: 1.5)
                .frame(width: 28, height: 28)
        case .correct:
            Image(systemName: "checkmark.circle.fill")
                .font(.title)
                .foregroundStyle(.white, Color.successGreen)
        case .wrong:
            Image(systemName: "xmark.circle.fill")
                .font(.title)
                .foregroundStyle(.white, LessonColors.wrongIcon)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. Feedback card
// ═══════════════════════════════════════════════════════════════════════════

/// Prompty beside "Exactly right" / "Almost there" and the explanation.
private struct FeedbackCard: View {
    let isCorrect: Bool
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.medium) {
            Group {
                if isCorrect {
                    PromptyMascot(height: 48)
                } else {
                    // Shrugging, confused Prompty for a wrong answer.
                    // Prompty (the "prompty_confused" image isn't in Assets yet)
                    PromptyMascot(height: 48)
                }
            }
            .frame(width: 56, height: 56)
            .background(LessonColors.mascotBackground, in: .rect(cornerRadius: 4))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(isCorrect ? "Exactly right" : "Almost there")
                    .font(.headline.weight(.heavy))
                    .fontDesign(.rounded)
                Text(message)
                    .font(.subheadline)
            }
            .foregroundStyle(LessonColors.feedbackInk(isCorrect: isCorrect))

            Spacer(minLength: 0)
        }
        .padding(Spacing.medium)
        // Correct: white card with a success-green border, so it stands out from the green page
        .background(isCorrect ? Color.white : LessonColors.feedbackBackground,
                    in: .rect(cornerRadius: 24))
        .overlay {
            if isCorrect {
                RoundedRectangle(cornerRadius: 24).stroke(Color.successGreen, lineWidth: 2)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 5. Style
// ═══════════════════════════════════════════════════════════════════════════

/// Lesson screen colours. All come from Assets.xcassets → Colors
/// (Xcode auto-generates `Color.<assetName>` for every colour set).
private enum LessonColors {
    static let primary = Color.forestGreen                           // Module 1 green progress + Continue · white text 5.2:1
    static let ink = Color.headingText                            // also the dark "Try again" button
    static let secondaryInk = Color.headingText.opacity(0.75)
    static let background = Color.forestGradient                 // Module 1 sage gradient page
    static let track = Color.white.opacity(0.7)                     // unfinished progress steps
    static let closeButton = Color.white.opacity(0.7)
    static let letterBadge = Color.letterBadgeColour                // A / B / C before selecting
    static let wrongIcon = Color.incorrectOutline                // cross circle
    static let wrongInk = Color.incorrectTextColour                 // "Almost there" + caption
    static let correctInk = Color.successInk                        // "Exactly right" + caption · 6.6:1 on white
    static let mascotBackground = Color.appBackground
    static let feedbackBackground = Color.incorrectFill  // "Almost there" card

    static func feedbackInk(isCorrect: Bool) -> Color {
        isCorrect ? correctInk : wrongInk
    }
}

/// Full-width capsule button; fades out while disabled.
private struct LessonPrimaryButtonStyle: ButtonStyle {
    let fill: Color

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.weight(.heavy))
            .fontDesign(.rounded)
            .foregroundStyle(Color.white)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fill, in: Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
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

#Preview("Lesson 2 · Page 3") {
    Lesson2Page3()
}

#Preview("Answer states") {
    if let previewQuiz {
        VStack(spacing: Spacing.medium) {
            AnswerOptionCard(option: previewQuiz.options[0], state: .idle) {}
            AnswerOptionCard(option: previewQuiz.options[0], state: .correct) {}
            AnswerOptionCard(option: previewQuiz.options[2], state: .wrong) {}
        }
        .padding()
        .background(LessonColors.background)
    }
}

#Preview("Feedback cards") {
    if let previewQuiz {
        VStack(spacing: Spacing.medium) {
            FeedbackCard(isCorrect: false, message: previewQuiz.options[2].hint ?? "")
            FeedbackCard(isCorrect: true, message: previewQuiz.successBody)
        }
        .padding()
        .background(LessonColors.background)
    }
}
