//
//  ImprovePromptView.swift
//  Promptly
//
//  Figma: D1–D5 Daily prompt
//  Type your prompt → Analysing → Original prompt + questions → Answer the questions → Completed prompt
//
//  Contents (sections follow the flow; use the jump bar to navigate):
//    1. Flow             – the step machine, top bar and model calls
//    2. D1 Write         – prompt editor + "Check my prompt"
//    3. D2 Analysing     – Prompty + the four parts ticking off
//    4. D3 Questions     – original prompt with status chips + one question per part
//    5. D4 Answer        – expandable answer rows + "Build my prompt"
//    6. D5 Completed     – the finished prompt, copy / share, complete challenge
//    7. Shared pieces    – element chip, icon tile, buttons
//    8. Style            – colours per part, screen colours
//    9. Preview
//
//  Uses Apple Intelligence when available. If it isn't (or a request fails), the
//  built-in keyword review and a plain join of the answers are used instead, so
//  the whole flow still works in Simulator.
//

import SwiftUI
import UIKit

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 1. Flow
// ═══════════════════════════════════════════════════════════════════════════

struct ImprovePromptView: View {
    /// Called from the back button on the first step.
    var onClose: () -> Void = {}
    /// Called from "Complete Challenge"; Home marks the daily prompt as done.
    var onComplete: () -> Void = {}

    fileprivate enum Step: Int, Comparable {
        case write, analysing, questions, answer, completed

        static func < (lhs: Step, rhs: Step) -> Bool { lhs.rawValue < rhs.rawValue }
    }

    fileprivate static let maxLength = 500

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var step: Step = .write
    @State private var prompt = ""
    @State private var review: PromptReview?
    /// The parts reviewed so far, in Task → Format order, shown on the analysing step.
    @State private var checkedItems: [PromptReviewItem] = []
    @State private var answers: [PromptElement: String] = [:]
    /// The question showing on the answer step, 0 (Task) to 3 (Format).
    @State private var questionIndex = 0
    @State private var completed: CompletedPrompt?
    @State private var isBuilding = false
    @State private var fallbackNote: String?
    /// Bumped on every "Check my prompt" so `.task(id:)` restarts the analysis.
    @State private var analysisRun = 0

    private let service = PromptReviewService()

    private var trimmedPrompt: String {
        prompt.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.horizontal, 20)
                .padding(.bottom, Spacing.small)

            Group {
                switch step {
                case .write:
                    WriteStep(prompt: $prompt, onCheck: startAnalysis)
                case .analysing:
                    AnalysingStep(prompt: trimmedPrompt, checkedItems: checkedItems) {
                        go(to: .questions)
                    }
                case .questions:
                    if let review {
                        QuestionsStep(prompt: trimmedPrompt, review: review, note: fallbackNote) {
                            go(to: .answer)
                        }
                    }
                case .answer:
                    if let review {
                        AnswerStep(review: review, answers: $answers, index: $questionIndex,
                                   isBuilding: isBuilding, onBuild: buildPrompt)
                    }
                case .completed:
                    if let completed {
                        CompletedStep(original: trimmedPrompt, completed: completed, onComplete: onComplete)
                    }
                }
            }
            .transition(.asymmetric(insertion: .move(edge: .trailing).combined(with: .opacity),
                                    removal: .opacity))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
        .padding(.top, Spacing.medium)
        .background(PromptColors.background.ignoresSafeArea())
        .task(id: analysisRun) {
            guard analysisRun > 0 else { return }
            await runAnalysis(of: trimmedPrompt)
        }
    }

    /// Back button, plus the step's status on the trailing side.
    private var topBar: some View {
        HStack {
            Button(action: goBack) {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(PromptColors.ink)
                    .frame(width: 44, height: 44)
                    .background(PromptColors.card, in: Circle())
            }
            .accessibilityLabel("Back")

            Spacer()

            switch step {
            case .completed:
                Label("Prompt challenge done", systemImage: "flame.fill")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(PromptColors.streak)
            default:
                EmptyView()
            }
        }
        .frame(minHeight: 44)
    }

    private func go(to newStep: Step) {
        withAnimation(.snappy) { step = newStep }
    }

    private func goBack() {
        switch step {
        case .write: onClose()
        case .analysing, .questions: go(to: .write)   // cancels any analysis in progress
        case .answer:
            // Step back through the questions before leaving D4
            if questionIndex > 0 {
                withAnimation(.snappy) { questionIndex -= 1 }
            } else {
                go(to: .questions)
            }
        case .completed: go(to: .answer)
        }
    }

    private func startAnalysis() {
        guard !trimmedPrompt.isEmpty else { return }
        review = nil
        checkedItems = []
        answers = [:]
        questionIndex = 0
        completed = nil
        fallbackNote = nil
        go(to: .analysing)
        analysisRun += 1
    }

    private func runAnalysis(of text: String) async {
        if let reason = PromptReviewService.unavailableMessage {
            await runBuiltInAnalysis(of: text, note: reason)
            return
        }
        do {
            review = try await service.review(text) { items in
                guard items.count > checkedItems.count else { return }
                withAnimation(.snappy) { checkedItems = items }
            }
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            await runBuiltInAnalysis(of: text, note: PromptReviewService.message(for: error))
        }
    }

    /// Ticks the four parts off one by one so the checklist still reads as a check.
    private func runBuiltInAnalysis(of text: String, note: String) async {
        fallbackNote = "\(note) Promptly used its built-in checks instead."
        let result = PromptReview.builtInReview(for: text)
        let startCount = checkedItems.count
        for count in startCount...PromptElement.allCases.count {
            if count > startCount {
                try? await Task.sleep(for: .milliseconds(reduceMotion ? 150 : 450))
            }
            guard !Task.isCancelled else { return }
            // Use the built-in verdicts throughout, since they're what the next step shows
            withAnimation(.snappy) { checkedItems = Array(result.items.prefix(count)) }
        }
        review = result
    }

    private func buildPrompt() {
        let original = trimmedPrompt
        let answers = answers
        isBuilding = true
        Task {
            defer { isBuilding = false }
            if PromptReviewService.unavailableMessage == nil,
               let built = try? await service.buildPrompt(original: original, answers: answers),
               !built.lines.isEmpty {
                completed = built
            } else {
                completed = .builtIn(original: original, answers: answers)
            }
            go(to: .completed)
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 2. D1 Write
// ═══════════════════════════════════════════════════════════════════════════

private struct WriteStep: View {
    @Binding var prompt: String
    let onCheck: () -> Void

    @FocusState private var isEditing: Bool

    private var isEmpty: Bool {
        prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                VStack(alignment: .leading, spacing: Spacing.small) {
                    Text("What do you want AI to help with?")
                        .font(.title.weight(.bold))
                        .foregroundStyle(PromptColors.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Type it the way you'd normally ask. Promptly will check it and ask you a few questions.")
                        .font(.subheadline)
                        .foregroundStyle(PromptColors.secondaryInk)
                }

                editor

                HStack(spacing: Spacing.small) {
                    ForEach(PromptElement.allCases) { element in
                        ElementChip(element: element)
                    }
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("A good prompt has a task, context, an example and a format")

                HStack {
                    Spacer()
                    Button(action: onCheck) {
                        HStack(spacing: Spacing.small) {
                            Text("Check my prompt")
                            Image(systemName: "arrow.right")
                        }
                    }
                    .buttonStyle(PromptButtonStyle(fullWidth: false))
                    .disabled(isEmpty)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.small)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .onAppear { isEditing = prompt.isEmpty }
    }

    private var editor: some View {
        VStack(alignment: .leading, spacing: Spacing.xSmall) {
            Text("YOUR PROMPT")
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(PromptColors.secondaryInk)

            TextField("e.g. Explain supply and demand.", text: $prompt, axis: .vertical)
                .font(.title3)
                .foregroundStyle(PromptColors.ink)
                .lineLimit(4...8)
                .focused($isEditing)
                .accessibilityLabel("Your prompt")
                .onChange(of: prompt) {
                    if prompt.count > ImprovePromptView.maxLength {
                        prompt = String(prompt.prefix(ImprovePromptView.maxLength))
                    }
                }

            Text("\(prompt.count) / \(ImprovePromptView.maxLength)")
                .font(.caption)
                .foregroundStyle(PromptColors.secondaryInk)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityLabel("\(prompt.count) of \(ImprovePromptView.maxLength) characters")
        }
        .padding(Spacing.medium)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isEditing ? PromptColors.accent : PromptColors.border, lineWidth: isEditing ? 2 : 1)
        )
        .contentShape(Rectangle())
        .onTapGesture { isEditing = true }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 3. D2 Analysing
// ═══════════════════════════════════════════════════════════════════════════

private struct AnalysingStep: View {
    let prompt: String
    /// Parts reviewed so far (0–4, in order); the next one shows as "Checking…".
    let checkedItems: [PromptReviewItem]
    let onSeeQuestions: () -> Void

    private var isFinished: Bool { checkedItems.count >= PromptElement.allCases.count }

    private var clearCount: Int { checkedItems.count { $0.status == .clear } }

    /// Headline once the review is in, e.g. "2 of 4 parts are clear".
    private var title: LocalizedStringKey {
        guard isFinished else { return "Analysing your prompt…" }
        let total = PromptElement.allCases.count
        return clearCount == total ? "All four parts are clear" : "\(clearCount) of \(total) parts are clear"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.medium) {
                PromptyMascot(height: 150, greeting: .giggle)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, Spacing.small)
                    .background(PromptColors.mascotBackground, in: .rect(cornerRadius: 24))
                    .padding(.horizontal, Spacing.xLarge)

                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(PromptColors.ink)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)

                Text("“\(prompt)”")
                    .font(.subheadline)
                    .foregroundStyle(PromptColors.ink)
                    .lineLimit(2)
                    .padding(.horizontal, Spacing.medium)
                    .padding(.vertical, Spacing.small)
                    .background(PromptColors.card, in: Capsule())

                checklist
            }
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.small)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            Button("See the questions", action: onSeeQuestions)
                .font(.subheadline.weight(.semibold))
                .underline()
                .foregroundStyle(PromptColors.accent)
                .disabled(!isFinished)
                .opacity(isFinished ? 1 : 0.4)
                .padding(.vertical, Spacing.medium)
        }
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("CHECKING THE 4 PARTS OF A GOOD PROMPT")
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(PromptColors.secondaryInk)
                .padding(.bottom, Spacing.small)

            ForEach(Array(PromptElement.allCases.enumerated()), id: \.element) { index, element in
                if index > 0 { Divider() }
                let state: CheckState = index < checkedItems.count
                    ? .done(checkedItems[index])
                    : (index == checkedItems.count ? .checking : .waiting)
                checkRow(element, state: state)
            }
        }
        .padding(Spacing.medium)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
    }

    private enum CheckState: Equatable {
        case done(PromptReviewItem), checking, waiting
    }

    private func checkRow(_ element: PromptElement, state: CheckState) -> some View {
        let item: PromptReviewItem? = if case .done(let item) = state { item } else { nil }
        let evidence = item?.evidence.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return HStack(spacing: 12) {
            Group {
                switch state {
                case .done(let item):
                    Image(systemName: statusSymbol(item.status))
                        .font(.title2)
                        .foregroundStyle(statusColor(item.status))
                case .checking:
                    ProgressView()
                        .tint(PromptColors.primary)
                case .waiting:
                    Circle()
                        .stroke(PromptColors.border, lineWidth: 2)
                        .frame(width: 22, height: 22)
                }
            }
            .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Label(element.rawValue, systemImage: element.systemImage)
                    .font(.headline)
                    .foregroundStyle(state == .waiting ? PromptColors.secondaryInk : PromptColors.ink)
                // The words the model matched to this part, or the reminder of what it needs
                if evidence.isEmpty {
                    Text(item == nil ? element.hint : "Not found: \(element.hint.lowercased())")
                        .font(.caption)
                        .foregroundStyle(PromptColors.secondaryInk)
                } else {
                    Text("“\(evidence)”")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(PromptColors.ink)
                        .lineLimit(1)
                        .padding(.horizontal, 4)
                        .background(ElementStyle.of(element).fill, in: .rect(cornerRadius: 4))
                }
            }

            Spacer(minLength: 0)

            Group {
                if let item {
                    Text(item.status.label)
                        .foregroundStyle(statusColor(item.status))
                } else if state == .checking {
                    Text("Checking…")
                        .foregroundStyle(PromptColors.secondaryInk)
                }
            }
            .font(.caption.weight(.semibold))
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private func statusSymbol(_ status: ReviewStatus) -> String {
        switch status {
        case .missing: "xmark.circle.fill"
        case .developing: "circle.lefthalf.filled"
        case .clear: "checkmark.circle.fill"
        }
    }

    private func statusColor(_ status: ReviewStatus) -> Color {
        switch status {
        case .missing: PromptColors.streak
        case .developing: PromptColors.partial
        case .clear: PromptColors.success
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 4. D3 Questions
// ═══════════════════════════════════════════════════════════════════════════

private struct QuestionsStep: View {
    let prompt: String
    let review: PromptReview
    let note: String?
    let onMakeChanges: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                originalPromptCard

                VStack(alignment: .leading, spacing: 2) {
                    Text("Promptly has 4 questions")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(PromptColors.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("One for each part of a good prompt.")
                        .font(.subheadline)
                        .foregroundStyle(PromptColors.secondaryInk)
                }
                .padding(.top, Spacing.small)

                ForEach(Array(PromptElement.allCases.enumerated()), id: \.element) { index, element in
                    questionRow(number: index + 1, element: element, item: review[element])
                }

                if let note {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(PromptColors.secondaryInk)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.small)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            Button(action: onMakeChanges) {
                Label("Answer Questions", systemImage: "pencil")
            }
            .buttonStyle(PromptButtonStyle())
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.medium)
            .background(PromptColors.background)
        }
    }

    private var originalPromptCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("YOUR ORIGINAL PROMPT")
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(PromptColors.secondaryInk)

            Text(highlightedPrompt)
                .font(.title3)
                .foregroundStyle(PromptColors.ink)

            HStack(spacing: 6) {
                ForEach(PromptElement.allCases) { element in
                    statusChip(element, status: review[element].status)
                }
            }
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
    }

    /// The prompt with each part's quoted words highlighted in that part's colour.
    private var highlightedPrompt: AttributedString {
        var text = AttributedString(prompt)
        for element in PromptElement.allCases {
            let evidence = review[element].evidence.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !evidence.isEmpty,
                  let range = text.range(of: evidence, options: .caseInsensitive)
            else { continue }
            text[range].backgroundColor = ElementStyle.of(element).fill
        }
        return text
    }

    private func statusChip(_ element: PromptElement, status: ReviewStatus) -> some View {
        let style = ElementStyle.of(element)
        let isPresent = status != .missing
        return VStack(alignment: .leading, spacing: 2) {
            Label(element.rawValue, systemImage: element.systemImage)
                .font(.caption.weight(.semibold))
                .labelStyle(TightLabelStyle())
            Label(status.label, systemImage: statusSymbol(status))
                .font(.caption2)
                .labelStyle(TightLabelStyle())
        }
        .foregroundStyle(isPresent ? style.ink : PromptColors.secondaryInk)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isPresent ? style.fill : PromptColors.card, in: .rect(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(isPresent ? style.fill : PromptColors.border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(element.rawValue): \(status.label)")
    }

    private func statusSymbol(_ status: ReviewStatus) -> String {
        switch status {
        case .missing: "minus"
        case .developing: "circle.lefthalf.filled"
        case .clear: "checkmark"
        }
    }

    private func questionRow(number: Int, element: PromptElement, item: PromptReviewItem) -> some View {
        let style = ElementStyle.of(element)
        let evidence = item.evidence.trimmingCharacters(in: .whitespacesAndNewlines)
        return HStack(alignment: .top, spacing: 12) {
            ElementIconTile(element: element)

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                HStack(spacing: 6) {
                    Text("\(number)")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .frame(width: 18, height: 18)
                        .background(style.ink, in: Circle())
                    Text(element.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(style.ink)
                    if evidence.isEmpty {
                        Text("Not in your prompt yet")
                            .font(.caption)
                            .foregroundStyle(PromptColors.secondaryInk)
                    } else {
                        Text("“\(evidence)”")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(PromptColors.ink)
                            .lineLimit(1)
                            .padding(.horizontal, 4)
                            .background(style.fill, in: .rect(cornerRadius: 4))
                    }
                }
                Text(item.question)
                    .font(.headline)
                    .foregroundStyle(PromptColors.ink)
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.medium)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
        .accessibilityElement(children: .combine)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 5. D4 Answer
// ═══════════════════════════════════════════════════════════════════════════

/// One question at a time: Task → Context → Example → Format, then "Build my prompt".
private struct AnswerStep: View {
    let review: PromptReview
    @Binding var answers: [PromptElement: String]
    /// The question on screen (0–3). Owned by the flow so the back button can step through.
    @Binding var index: Int
    let isBuilding: Bool
    let onBuild: () -> Void

    @FocusState private var isFocused: Bool

    private let elements = PromptElement.allCases

    private var element: PromptElement {
        elements[min(max(index, 0), elements.count - 1)]
    }

    private var isLast: Bool { index >= elements.count - 1 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                progressHeader
                questionCard
            }
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.small)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) { bottomBar }
        .onAppear { isFocused = true }
    }

    /// "STEP 1 OF 4 · Task" with one bar per part, filled up to the current question.
    private var progressHeader: some View {
        VStack(spacing: Spacing.small) {
            HStack {
                Text("STEP \(index + 1) OF \(elements.count)")
                    .font(.caption2.weight(.semibold))
                    .tracking(0.6)
                    .foregroundStyle(PromptColors.secondaryInk)
                Spacer()
                Text(element.rawValue)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(PromptColors.ink)
            }

            HStack(spacing: 6) {
                ForEach(Array(elements.enumerated()), id: \.element) { offset, part in
                    Capsule()
                        .fill(offset <= index ? ElementStyle.of(part).bar : PromptColors.border)
                        .frame(height: 5)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Step \(index + 1) of \(elements.count), \(element.rawValue)")
    }

    private var questionCard: some View {
        let item = review[element]
        let style = ElementStyle.of(element)
        let evidence = item.evidence.trimmingCharacters(in: .whitespacesAndNewlines)

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Text("\(index + 1)")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 20, height: 20)
                    .background(style.ink, in: Circle())
                    .accessibilityHidden(true)
                ElementChip(element: element)
                if evidence.isEmpty {
                    Text("Not in your prompt yet")
                        .font(.caption)
                        .foregroundStyle(PromptColors.secondaryInk)
                } else {
                    Text("“\(evidence)”")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(PromptColors.ink)
                        .lineLimit(1)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(style.fill, in: .rect(cornerRadius: 6))
                }
            }

            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                Text(item.question)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(PromptColors.ink)
                    .accessibilityAddTraits(.isHeader)
                Text(element.answerGuidance)
                    .font(.subheadline)
                    .foregroundStyle(PromptColors.secondaryInk)
            }

            TextField(element.answerPlaceholder, text: binding(for: element), axis: .vertical)
                .font(.body)
                .foregroundStyle(PromptColors.ink)
                .lineLimit(2...6)
                .focused($isFocused)
                .padding(12)
                .background(PromptColors.background, in: .rect(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isFocused ? PromptColors.accent : PromptColors.border, lineWidth: isFocused ? 2 : 1)
                )
                .accessibilityLabel("Answer for \(element.rawValue)")
        }
        .padding(Spacing.medium)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
        .animation(.snappy, value: index)
    }

    private var bottomBar: some View {
        HStack {
            Button("Skip", action: skip)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(PromptColors.secondaryInk)
                .disabled(isBuilding)

            Spacer()

            Button(action: next) {
                HStack(spacing: Spacing.small) {
                    if isLast {
                        if isBuilding {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "sparkles")
                        }
                        Text("Build my prompt")
                    } else {
                        Text("Next")
                        Image(systemName: "arrow.right")
                    }
                }
            }
            .buttonStyle(PromptButtonStyle(fullWidth: false))
            .disabled(isBuilding)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, Spacing.medium)
        .background(PromptColors.background)
    }

    /// Moves on to the next question, or builds the prompt after the last one.
    private func next() {
        if isLast {
            isFocused = false
            onBuild()
        } else {
            withAnimation(.snappy) { index += 1 }
        }
    }

    /// Leaves this part out of the finished prompt and moves on.
    private func skip() {
        answers[element] = nil
        next()
    }

    private func binding(for element: PromptElement) -> Binding<String> {
        Binding(
            get: { answers[element] ?? "" },
            set: { answers[element] = $0 }
        )
    }
}

private extension PromptElement {
    /// What a good answer covers, shown under each question.
    var answerGuidance: String {
        switch self {
        case .task: "Say exactly what you want: an action, the topic and the scope."
        case .context: "Tell the AI who you are, who it's for and why it matters."
        case .example: "Show what good looks like: a sample, a model answer or a style."
        case .format: "Describe how the answer should look: length, structure and tone."
        }
    }

    /// Sample answer shown in the empty text field.
    var answerPlaceholder: String {
        switch self {
        case .task: "e.g. What shifts the curves, compared with moving along them"
        case .context: "e.g. First-year business student with a tutorial quiz on Friday. I get confused about what makes the curves shift"
        case .example: "e.g. Coffee prices in Melbourne"
        case .format: "e.g. 5 short bullet points, then 3 quiz questions with the answers at the end"
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 6. D5 Completed
// ═══════════════════════════════════════════════════════════════════════════

private struct CompletedStep: View {
    let original: String
    let completed: CompletedPrompt
    let onComplete: () -> Void

    @State private var copied = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.medium) {
                HStack(spacing: 12) {
                    PromptyMascot(height: 64, greeting: .celebrate)
                        .frame(width: 64, height: 64)
                        .background(PromptColors.mascotBackground, in: .rect(cornerRadius: 16))
                    Text("Your completed prompt")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(PromptColors.ink)
                        .accessibilityAddTraits(.isHeader)
                }

                promptCard

                Text("You started with “\(original)”")
                    .font(.footnote)
                    .foregroundStyle(PromptColors.secondaryInk)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, Spacing.small)
        }
        .scrollIndicators(.hidden)
        .safeAreaInset(edge: .bottom) {
            Button("Complete Challenge", action: onComplete)
                .buttonStyle(PromptButtonStyle())
                .padding(.horizontal, 20)
                .padding(.vertical, Spacing.medium)
                .background(PromptColors.background)
        }
        .sensoryFeedback(.success, trigger: copied)
    }

    private var promptCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("READY TO USE")
                .font(.caption2.weight(.semibold))
                .tracking(0.6)
                .foregroundStyle(PromptColors.secondaryInk)
                .padding(.bottom, Spacing.small)

            ForEach(Array(completed.lines.enumerated()), id: \.element.element) { index, line in
                if index > 0 { Divider() }
                HStack(alignment: .top, spacing: 12) {
                    ElementIconTile(element: line.element, size: 28)
                    Text(line.text)
                        .font(.body)
                        .foregroundStyle(PromptColors.ink)
                        .textSelection(.enabled)
                    Spacer(minLength: 0)
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(line.element.rawValue): \(line.text)")
            }

            HStack(spacing: 12) {
                Button {
                    UIPasteboard.general.string = completed.fullText
                    copied = true
                } label: {
                    Label(copied ? "Copied" : "Copy prompt", systemImage: copied ? "checkmark" : "doc.on.doc")
                }
                .buttonStyle(PromptButtonStyle(compact: true))

                ShareLink(item: completed.fullText) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.headline)
                        .foregroundStyle(PromptColors.primary)
                        .frame(width: 48, height: 48)
                        .background(PromptColors.primary.opacity(0.12), in: Circle())
                }
                .accessibilityLabel("Share prompt")
            }
            .padding(.top, Spacing.small)
        }
        .padding(Spacing.medium)
        .background(PromptColors.card, in: .rect(cornerRadius: 20))
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 7. Shared pieces
// ═══════════════════════════════════════════════════════════════════════════

/// Small tinted capsule naming one part of a prompt, e.g. "◎ Task".
private struct ElementChip: View {
    let element: PromptElement

    var body: some View {
        let style = ElementStyle.of(element)
        Label(element.rawValue, systemImage: element.systemImage)
            .labelStyle(TightLabelStyle())
            .font(.caption.weight(.semibold))
            .foregroundStyle(style.ink)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(style.fill, in: Capsule())
            .fixedSize()
    }
}

/// Rounded square holding a part's symbol, used at the start of rows.
private struct ElementIconTile: View {
    let element: PromptElement
    var size: CGFloat = 36

    var body: some View {
        let style = ElementStyle.of(element)
        Image(systemName: element.systemImage)
            .font(size > 30 ? .subheadline.weight(.semibold) : .caption.weight(.semibold))
            .foregroundStyle(style.ink)
            .frame(width: size, height: size)
            .background(style.fill, in: .rect(cornerRadius: size * 0.3))
            .accessibilityHidden(true)
    }
}

/// Icon and title close together, for chips.
private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon
            configuration.title
        }
    }
}

/// Purple capsule button. Full width by default, like the lesson buttons.
private struct PromptButtonStyle: ButtonStyle {
    var fullWidth = true
    var compact = false

    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(compact ? .headline : .title3.weight(.heavy))
            .fontDesign(.rounded)
            .foregroundStyle(Color.white)
            .padding(.horizontal, fullWidth ? 0 : 20)
            .frame(maxWidth: fullWidth || compact ? .infinity : nil, minHeight: compact ? 48 : 52)
            .background(PromptColors.primary, in: Capsule())
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 8. Style
// ═══════════════════════════════════════════════════════════════════════════

/// Screen colours, matching the Figma D1–D2 lavender palette.
private enum PromptColors {
    /// Orange used for the main buttons and the "Checking…" spinner.
    static let primary = Color(hex: 0xE8854A)
    /// Deep purple for the focused editor outline and text links.
    static let accent = Color(hex: 0x5B4E86)
    static let ink = Color(hex: 0x2B2838)
    static let secondaryInk = Color(hex: 0x6E6A7C)
    static let background = Color(hex: 0xEFECF5)
    static let card = Color.white
    static let border = Color(hex: 0xDEDAE8)
    static let success = Color(hex: 0x8A9B45)
    static let streak = Color(hex: 0xE8854A)
    /// Amber for parts the review marks "Partly".
    static let partial = Color(hex: 0xD9A43A)
    /// The mascot sits straight on the lavender background.
    static let mascotBackground = Color.clear
}

/// Each part of a prompt has its own colour pair: a pale fill and a dark ink that reads on it.
/// PLACEHOLDERS: swap in the final design values here.
private struct ElementStyle {
    let fill: Color
    let ink: Color
    /// Stronger tint for the step progress bars on D4.
    let bar: Color

    static func of(_ element: PromptElement) -> ElementStyle {
        switch element {
        case .task: ElementStyle(fill: Color(hex: 0xFBE5A0), ink: Color(hex: 0x6E5210), bar: Color(hex: 0xF2C94C))
        case .context: ElementStyle(fill: Color(hex: 0xCFE0F7), ink: Color(hex: 0x2B4C8C), bar: Color(hex: 0x8FB2E6))
        case .example: ElementStyle(fill: Color(hex: 0xDCE8C2), ink: Color(hex: 0x4A6820), bar: Color(hex: 0x8A9B45))
        case .format: ElementStyle(fill: Color(hex: 0xF6D8C4), ink: Color(hex: 0x8C4520), bar: Color(hex: 0xE8854A))
        }
    }
}

// ═══════════════════════════════════════════════════════════════════════════
// MARK: - 9. Preview
// ═══════════════════════════════════════════════════════════════════════════

#Preview("Improve your Prompt") {
    ImprovePromptView()
}
