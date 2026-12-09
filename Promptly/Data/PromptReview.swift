//
//  PromptReview.swift
//  Promptly
//
//  Data for the "Improve your Prompt" daily challenge:
//  - PromptReview: how well the student's prompt covers Task, Context, Example
//    and Format, with one question per part (filled in by the on-device model).
//  - CompletedPrompt: the rewritten prompt built from the student's answers.
//  - Built-in fallbacks for both, used when Apple Intelligence isn't available.
//
// Test git push
import Foundation
import FoundationModels

@Generable
nonisolated enum ReviewStatus: String, CaseIterable, Sendable {
    case missing, developing, clear

    /// Short label shown under each part's chip, e.g. "Partly".
    var label: String {
        switch self {
        case .missing: "Missing"
        case .developing: "Partly"
        case .clear: "Clear"
        }
    }
}

nonisolated enum PromptElement: String, CaseIterable, Identifiable, Sendable {
    case task = "Task"
    case context = "Context"
    case example = "Example"
    case format = "Format"

    var id: Self { self }

    var systemImage: String {
        switch self {
        case .task: "target"
        case .context: "safari"
        case .example: "lightbulb"
        case .format: "list.bullet.rectangle"
        }
    }

    /// One-line reminder of what this part of a prompt does.
    var hint: String {
        switch self {
        case .task: "Say exactly what you want"
        case .context: "Tell the AI who you are and why"
        case .example: "Show what good looks like"
        case .format: "Describe how the answer should look"
        }
    }
}

@Generable
nonisolated struct PromptReviewItem: Equatable, Sendable {
    var status: ReviewStatus
    @Guide(description: "The exact words copied from the student's prompt that cover this part, or an empty string if none do.")
    var evidence: String
    @Guide(description: "One short, friendly question (under 12 words) that helps the student add what is missing.")
    var question: String
}

@Generable
nonisolated struct PromptReview: Equatable, Sendable {
    var task: PromptReviewItem
    var context: PromptReviewItem
    var example: PromptReviewItem
    var format: PromptReviewItem

    subscript(element: PromptElement) -> PromptReviewItem {
        switch element {
        case .task: task
        case .context: context
        case .example: example
        case .format: format
        }
    }

    /// All four parts in Task → Format order.
    var items: [PromptReviewItem] {
        PromptElement.allCases.map { self[$0] }
    }

    /// How many parts are fully written in a streamed partial review.
    /// The model writes the parts in order, so a part is finished once the next one has started.
    static func finishedCount(in partial: PartiallyGenerated) -> Int {
        [partial.context != nil, partial.example != nil, partial.format != nil]
            .prefix { $0 }
            .count
    }

    /// The fully written parts of a streamed partial review, in order, so the
    /// analysing screen can show each part's verdict as soon as the model decides it.
    static func finishedItems(in partial: PartiallyGenerated) -> [PromptReviewItem] {
        let parts = [partial.task, partial.context, partial.example, partial.format]
        var items: [PromptReviewItem] = []
        for part in parts.prefix(finishedCount(in: partial)) {
            guard let part, let status = part.status else { break }
            items.append(PromptReviewItem(
                status: status,
                evidence: part.evidence ?? "",
                question: part.question ?? ""
            ))
        }
        return items
    }

    /// Keyword-based review used when Apple Intelligence is unavailable or fails.
    static func builtInReview(for prompt: String) -> PromptReview {
        let text = prompt.lowercased()
        let wordCount = text.split(whereSeparator: { $0.isWhitespace }).count

        let hasDeliverable = [
            "write", "create", "draft", "design", "analyse", "analyze", "summarise",
            "summarize", "explain", "generate", "make", "help", "check", "list"
        ].contains { text.contains($0) }
        let hasGoal = [" so that ", " so i ", " to help ", " because ", " for my ", " in order to "]
            .contains { text.contains($0) }
        let taskStatus: ReviewStatus = hasDeliverable && hasGoal
            ? .clear
            : (hasDeliverable ? .developing : .missing)

        // Context: who the student is and their situation
        let contextSignals = [
            "i'm", "i am", "my ", "student", "audience", "beginner",
            "class", "course", "exam", "quiz", "assignment", "tutorial"
        ].filter { text.contains($0) }.count
        let contextStatus: ReviewStatus = contextSignals >= 2 || wordCount >= 35
            ? .clear
            : (contextSignals == 1 ? .developing : .missing)

        // Example: a sample or reference to work from
        let hasExample = [
            "for example", "e.g.", "example", "sample", "such as",
            "in the style of", "like this", "“", "\""
        ].contains { text.contains($0) }
        let exampleStatus: ReviewStatus = hasExample ? .clear : .missing

        // Format: length, structure or layout
        let formatSignals = [
            "words", "sentences", "paragraph", "bullet", "points", "table",
            "list", "steps", "short", "under ", "no more than", "end with"
        ].filter { text.contains($0) }.count
        let formatStatus: ReviewStatus = formatSignals >= 2
            ? .clear
            : (formatSignals == 1 ? .developing : .missing)

        let trimmed = prompt.trimmingCharacters(in: .whitespacesAndNewlines)
        return PromptReview(
            task: .init(
                status: taskStatus,
                evidence: hasDeliverable ? trimmed : "",
                question: "What exactly do you need, and what is it for?"
            ),
            context: .init(status: contextStatus, evidence: "", question: "Who are you, and why do you need this?"),
            example: .init(status: exampleStatus, evidence: "", question: "Is there an everyday example it should use?"),
            format: .init(status: formatStatus, evidence: "", question: "How long, and what layout?")
        )
    }
}

/// The finished prompt, one or two sentences per part, in the student's own voice.
@Generable
nonisolated struct CompletedPrompt: Equatable, Sendable {
    @Guide(description: "What the student wants produced and why, in first person. Empty if not given.")
    var task: String
    @Guide(description: "Who the student is and their situation, in first person. Empty if not given.")
    var context: String
    @Guide(description: "The example the answer should use. Empty if not given.")
    var example: String
    @Guide(description: "The length, structure or layout of the answer. Empty if not given.")
    var format: String

    subscript(element: PromptElement) -> String {
        switch element {
        case .task: task
        case .context: context
        case .example: example
        case .format: format
        }
    }

    /// The parts that have text, in reading order (context first, like a real request).
    var lines: [(element: PromptElement, text: String)] {
        [PromptElement.context, .task, .example, .format].compactMap { element in
            let text = self[element].trimmingCharacters(in: .whitespacesAndNewlines)
            return text.isEmpty ? nil : (element, text)
        }
    }

    /// The whole prompt as one block of text, ready to paste into an AI tool.
    var fullText: String {
        lines.map(\.text).joined(separator: " ")
    }

    /// Joins the original prompt and the answers without rewriting them.
    static func builtIn(original: String, answers: [PromptElement: String]) -> CompletedPrompt {
        func answer(_ element: PromptElement) -> String {
            answers[element]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        }
        let original = original.trimmingCharacters(in: .whitespacesAndNewlines)
        return CompletedPrompt(
            task: [original, answer(.task)].filter { !$0.isEmpty }.joined(separator: " "),
            context: answer(.context),
            example: answer(.example).isEmpty ? "" : "Use an example like \(answer(.example)).",
            format: answer(.format)
        )
    }
}
/// The Juniper Lane Café scenario: the brief, the starter prompt, and the
/// ready-made additions the student can pick for each part.
nonisolated enum PromptActivity {
    static let brief = """
    Maya Chen is helping Juniper Lane Café attract campus students during a quiet period.
    The café offers an A$8 iced-latte-and-banana-bread combo from 2–4 pm, Monday to Thursday.
    """
    static let starterPrompt = "Write an Instagram caption for Juniper Lane Café."

    struct RevisionChoice: Identifiable, Equatable, Sendable {
        let id: String
        let addition: String
    }

    static let choices: [PromptElement: [RevisionChoice]] = [
        .task: [
            .init(id: "Increase visits", addition: "Encourage campus students to visit during the quiet afternoon period."),
            .init(id: "Promote the deal", addition: "Persuade campus students to try the afternoon combo.")
        ],
        .context: [
            .init(id: "Lead with value", addition: "Feature the A$8 iced-latte-and-banana-bread combo, available 2–4 pm Monday to Thursday."),
            .init(id: "Lead with audience", addition: "For campus students, promote an iced latte with banana bread for A$8 from 2–4 pm, Monday to Thursday.")
        ],
        .example: [
            .init(id: "Friendly", addition: "Use this as a tone reference: “Between lectures? Take an iced-latte break.”"),
            .init(id: "Energetic", addition: "Use this as a tone reference: “Your afternoon pick-me-up is waiting.”")
        ],
        .format: [
            .init(id: "Short and direct", addition: "Keep it under 60 words and end with a call to visit."),
            .init(id: "Social-ready", addition: "Write no more than three sentences and finish with a call to action.")
        ]
    ]

    /// The starter prompt followed by each selected addition, in Task → Format order.
    static func improvedPrompt(using selections: [PromptElement: RevisionChoice]) -> String {
        ([starterPrompt] + PromptElement.allCases.compactMap { selections[$0]?.addition })
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }
}

