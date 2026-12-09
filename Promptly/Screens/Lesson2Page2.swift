//
//  Lesson2Page2.swift
//  Promptly
//
//  Figma: 04 Lesson 2 · T2 See the difference 1
//  Top bar → title + intro → "without" prompt → arrow → "with" prompt → "why" card → Continue
//
//  The text comes from lesson 2's comparison step in SampleData,
//  so the wording can be changed there without touching this view.
//

import SwiftUI

struct Lesson2Page2: View {
    // Called when the person finishes the lesson (passed on to Page 3)
    var onContinue: () -> Void = {}
    // Called from the badge pop-up's "See my awards" (passed on to Page 3)
    var onSeeAwards: () -> Void = {}
    
    @Environment(\.dismiss) private var dismiss
    // Pushes Page 3 (Quick check) onto the lesson's NavigationStack
    @State private var showsPage3 = false
    
    private let lesson = SampleData.allLessons.first { $0.id == 2 }
    
    // Lesson 2's "See the difference" step
    private var comparison: ComparisonContent? {
        for case .comparison(let content) in lesson?.steps ?? [] {
            return content
        }
        return nil
    }
    
    private var totalSteps: Int {
        lesson?.steps.count ?? 3
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            
            // Top bar: back button, one progress segment per step, step count
            HStack(spacing: 12) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundStyle(Color.headingText.opacity(0.75))
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.white.opacity(0.7)))
                }
                .accessibilityLabel("Back")
                
                HStack(spacing: 4) {
                    ForEach(1...totalSteps, id: \.self) { step in
                        // Steps up to this page are filled in Module 1's forest green
                        Capsule()
                            .fill(step <= 2 ? Color.forestGreen : .white.opacity(0.7))
                            .frame(height: 6)
                    }
                }
                .accessibilityHidden(true)
                
                Text("Step 2 of \(totalSteps)")
                    .font(.subheadline.bold())
                    .foregroundStyle(Color.headingText.opacity(0.75))
            }
            // Small gap so the title sits close under the top bar (same on every lesson page)
            .padding(.bottom, Spacing.small)
            
            if let comparison {
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.large) {
                        
                        // Title and intro
                        VStack(alignment: .leading, spacing: Spacing.xSmall) {
                            Text(comparison.title)
                                .font(.largeTitle.weight(.heavy))
                                .fontDesign(.rounded)
                                .foregroundStyle(.headingText)
                                .accessibilityAddTraits(.isHeader)
                            
                            Text(comparison.intro)
                                .font(.title3)
                                .foregroundStyle(Color.headingText.opacity(0.75))
                                .padding(.top, Spacing.xSmall)
                        }
                        
                        // Prompt comparison: "without" card, arrow, "with" card
                        VStack(alignment: .leading, spacing: Spacing.medium) {
                            
                            // "Without" prompt: bark-brown label, white card with a pastel pebble outline.
                            // Warm forest browns sit naturally beside the cool green page.
                            // Label 4.7:1 or more on the page, above Apple's 4.5:1 minimum for small text.
                            VStack(alignment: .leading, spacing: Spacing.small) {
                                Text(label(comparison.withoutLabel))
                                    .font(.footnote.bold())
                                    .foregroundStyle(Color.forestBark)
                                
                                Text(comparison.withoutPrompt)
                                    .font(.callout.monospaced())
                                    .foregroundStyle(.headingText)
                                    .lineSpacing(6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(Spacing.large)
                                    .background(RoundedRectangle(cornerRadius: 24).fill(Color.lessonAnswerBox))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 24)
                                            .stroke(Color.forestPebble, lineWidth: 1)
                                    )
                            }
                            .accessibilityElement(children: .combine)
                            
                            Image(systemName: "arrow.down")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.headingText)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.lessonAnswerBox))
                                .frame(maxWidth: .infinity)
                                .accessibilityHidden(true)
                            
                            // "With" prompt: same brown label and pebble outline as the card above
                            VStack(alignment: .leading, spacing: Spacing.small) {
                                Text(label(comparison.withLabel))
                                    .font(.footnote.bold())
                                    .foregroundStyle(Color.forestBark)
                                
                                Text(highlightedPrompt(comparison))
                                    .font(.callout.monospaced())
                                    .foregroundStyle(.headingText)
                                    .lineSpacing(6)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(Spacing.large)
                                    .background(RoundedRectangle(cornerRadius: 24).fill(Color.lessonAnswerBox))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 24)
                                            .stroke(Color.forestPebble, lineWidth: 1)
                                    )
                            }
                            .accessibilityElement(children: .combine)
                        }
                        
                        // "Why it's better" card: white card with a success-green border and ✓,
                        // so it stands out from the green page as "correct", not as more page
                        HStack(alignment: .top, spacing: Spacing.medium) {
                            Image(systemName: "checkmark")
                                .font(.subheadline.bold())
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .background(Circle().fill(Color.successGreen))
                                .accessibilityHidden(true)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Text(comparison.whyTitle)
                                    .font(.headline.weight(.heavy))
                                    .fontDesign(.rounded)
                                    .foregroundStyle(Color.successInk)
                                
                                Text(comparison.whyBody)
                                    .font(.body)
                                    .foregroundStyle(.headingText)
                            }
                            
                            Spacer(minLength: 0)
                        }
                        .padding(Spacing.large)
                        .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                        .overlay(
                            RoundedRectangle(cornerRadius: 20)
                                .stroke(Color.successGreen, lineWidth: 2)
                        )
                        .accessibilityElement(children: .combine)
                    }
                }
                .scrollIndicators(.hidden)
            }
            
            Spacer(minLength: Spacing.medium)
            
            // Full-width forest green Continue button · white text 5.2:1
            Button {
                showsPage3 = true
            } label: {
                HStack(spacing: Spacing.small) {
                    Text("Continue")
                    Image(systemName: "arrow.right")
                }
                .font(.title3.weight(.heavy))
                .fontDesign(.rounded)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 56)
                .background(Capsule().fill(Color.forestGreen))
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, Spacing.medium)
        // Module 1's sage gradient, the same colours as its background on Home
        .background(Color.forestGradient.ignoresSafeArea())
        // Page 3 is pushed onto the same NavigationStack, so its back button returns here
        .navigationDestination(isPresented: $showsPage3) {
            Lesson2Page3(onContinue: onContinue, onSeeAwards: onSeeAwards)
                .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    // Keeps only the part before " · ", e.g. "WITH A ROLE · ADDED ROLE IN QUOTES" → "WITH A ROLE"
    private func label(_ text: String) -> String {
        text.components(separatedBy: " · ").first ?? text
    }
    
    // Joins before + added + after, with the added part highlighted in gold
    private func highlightedPrompt(_ content: ComparisonContent) -> AttributedString {
        var added = AttributedString(content.added)
        added.backgroundColor = .imageYellowColour
        added.foregroundColor = .headingText
        
        let parts = [AttributedString(content.before), added, AttributedString(content.after)]
            .filter { !$0.characters.isEmpty }
        
        return parts.dropFirst().reduce(parts.first ?? AttributedString()) { result, part in
            result + AttributedString(" ") + part
        }
    }
}

#Preview {
    NavigationStack {
        Lesson2Page2()
    }
}
