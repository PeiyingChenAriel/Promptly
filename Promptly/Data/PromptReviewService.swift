//
//  PromptReviewService.swift
//  Promptly
//
//  Talks to Apple's on-device Foundation Model for the "Improve your Prompt"
//  challenge: reviews the student's prompt, then builds the completed prompt.
//

import Foundation
import FoundationModels

struct PromptReviewService {
    /// A readable reason when Apple Intelligence can't be used, or nil when it's ready.
    static var unavailableMessage: String? {
        switch SystemLanguageModel.default.availability {
        case .available: nil
        case .unavailable(.deviceNotEligible): "Apple Intelligence is not available on this device."
        case .unavailable(.appleIntelligenceNotEnabled): "Apple Intelligence is turned off."
        case .unavailable(.modelNotReady): "Apple Intelligence is still getting ready."
        case .unavailable: "Apple Intelligence is currently unavailable."
        @unknown default: "Apple Intelligence is currently unavailable."
        }
    }

    private static let reviewInstructions = """
    You are a friendly tutor who helps university students improve prompts they plan to give an AI assistant. \
    Analyse the student's prompt; never answer it or carry out its request.

    Check four parts: Task (what to produce and why), Context (who the student is and their situation), \
    Example (a concrete example or sample to use), and Format (length, structure or layout).

    For each part, choose missing, developing or clear. Copy the exact words from the prompt that cover that part \
    as evidence, or leave evidence empty if none do. Then ask one short question that helps the student add what is missing.
    """

    private static let buildInstructions = """
    You rewrite a student's prompt for an AI assistant using their answers to four questions. \
    Write in the student's own first-person voice. Use only facts the student gave and never invent details. \
    Write one or two clear sentences per part, and leave a part empty if the student gave nothing for it. \
    Never answer the prompt itself.
    """

    /// Reviews the prompt, calling `progress` with the parts (0–4, in order) the model has finished so far.
    func review(_ studentPrompt: String, progress: ([PromptReviewItem]) -> Void) async throws -> PromptReview {
        // The student's text is sent as one JSON field, separate from the trusted instructions
        let data = try JSONEncoder().encode(["studentPrompt": studentPrompt])
        let session = LanguageModelSession(instructions: Self.reviewInstructions)
        let stream = session.streamResponse(
            to: Prompt(String(decoding: data, as: UTF8.self)),
            generating: PromptReview.self
        )
        for try await snapshot in stream {
            progress(PromptReview.finishedItems(in: snapshot.content))
        }
        let review = try await stream.collect().content
        try Task.checkCancellation()
        progress(review.items)
        return review
    }

    /// Rewrites the original prompt and the student's answers into one complete prompt.
    func buildPrompt(original: String, answers: [PromptElement: String]) async throws -> CompletedPrompt {
        let payload = BuildPayload(
            originalPrompt: original,
            taskAnswer: answers[.task] ?? "",
            contextAnswer: answers[.context] ?? "",
            exampleAnswer: answers[.example] ?? "",
            formatAnswer: answers[.format] ?? ""
        )
        let data = try JSONEncoder().encode(payload)
        let session = LanguageModelSession(instructions: Self.buildInstructions)
        let response = try await session.respond(
            to: Prompt(String(decoding: data, as: UTF8.self)),
            generating: CompletedPrompt.self
        ).content
        try Task.checkCancellation()
        return response
    }

    static func message(for error: any Error) -> String {
        switch error {
        case LanguageModelError.guardrailViolation, LanguageModelError.refusal:
            return "Apple Intelligence declined this prompt."
        case LanguageModelError.contextSizeExceeded:
            return "The prompt was too long for Apple Intelligence."
        case SystemLanguageModel.Error.assetsUnavailable:
            return "Apple Intelligence assets are unavailable."
        case LanguageModelError.unsupportedLanguageOrLocale:
            return "The current language or locale is unsupported."
        default:
            return "Apple Intelligence didn't finish."
        }
    }

    private nonisolated struct BuildPayload: Codable {
        let originalPrompt: String
        let taskAnswer: String
        let contextAnswer: String
        let exampleAnswer: String
        let formatAnswer: String
    }
}
