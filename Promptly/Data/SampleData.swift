import Foundation

/// All lesson, badge and challenge content lives here so the team can edit copy
/// without touching views. Later this could move to a JSON file or a backend.
enum SampleData {

    // MARK: - Modules

    /// Groups lessons for the Home path. Lesson IDs run 1–15 across all modules
    /// so badge rules like `.completeLesson(7)` stay unique.
    struct ModuleInfo: Identifiable {
        let id: Int
        let title: String
        let lessons: [Lesson]
        /// Badge shown as a trophy beside the module's last lesson on the Home path.
        var trophyBadgeID: String? = nil
        /// Lessons tagged "Optional" on the Home path.
        var optionalLessonIDs: Set<Int> = []
    }

    static let modules: [ModuleInfo] = [
        ModuleInfo(id: 1, title: "Plant the Foundations", lessons: lessons,
                   trophyBadgeID: "module-foundations"),
        ModuleInfo(id: 2, title: "Steer and Refine", lessons: module2Lessons),
        ModuleInfo(id: 3, title: "Dive and Verify", lessons: module3Lessons,
                   optionalLessonIDs: [15])
    ]

    /// Every lesson in the course, in order (15 total).
    static var allLessons: [Lesson] { modules.flatMap(\.lessons) }

    static func module(containing lessonID: Int) -> ModuleInfo? {
        modules.first { module in module.lessons.contains { $0.id == lessonID } }
    }

    // MARK: - Lessons (Module 1 · Kick Off Foundations)
    // Kept as `lessons` so existing views that read `SampleData.lessons` still work.

    static let lessons: [Lesson] = [
        Lesson(
            id: 1, title: "Anatomy of a Good Prompt", minutes: 4,
            steps: [
                .concept(ConceptContent(
                    title: "The four building blocks",
                    body: "Strong prompts usually have four parts: a role, context, a clear task and an output format. You won't always need all four, but each one removes guesswork.",
                    chips: [
                        ConceptChip(label: "Role", symbol: "person.fill", example: "Act as a study coach."),
                        ConceptChip(label: "Context", symbol: "info.circle.fill", example: "I have a biology exam on Friday."),
                        ConceptChip(label: "Task", symbol: "checklist", example: "Summarise chapter 3"),
                        ConceptChip(label: "Format", symbol: "list.bullet", example: "as 5 flashcards.")
                    ],
                    tipTitle: "Start with the task",
                    tipBody: "If you only add one thing, make it a clear verb: summarise, compare, critique.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Watch what happens when all four parts show up.",
                    withoutLabel: "JUST A REQUEST",
                    withoutPrompt: "Help with my essay.",
                    withLabel: "WITH ALL FOUR PARTS · ADDED PARTS HIGHLIGHTED",
                    before: "",
                    added: "“Act as a writing tutor. My essay is for a first-year politics unit.”",
                    after: "List 3 ways to tighten my intro, as bullet points.",
                    whyTitle: "Why it's better",
                    whyBody: "Each part answers something AI would otherwise guess: who's helping, what it's for, what to do and how to present it.")),
                .quiz(QuizQuestion(
                    id: "l1-q1",
                    question: "Which prompt includes a role, context, task and format?",
                    options: [
                        QuizOption(id: "A", text: "Summarise this article.",
                                   hint: "There's a task, but no role, context or format."),
                        QuizOption(id: "B", text: "Act as a study coach. I have a biology exam on Friday. Summarise this chapter into 5 flashcards."),
                        QuizOption(id: "C", text: "You are amazing at everything. Please do your best on this chapter.",
                                   hint: "Flattery isn't a role, and there's no clear task or format.")
                    ],
                    correctOptionID: "B",
                    successBody: "It says who's helping, why, what to do and the shape of the answer."))
            ]),

        Lesson(
            id: 2, title: "Clear Roles", minutes: 6,
            steps: [
                .concept(ConceptContent(
                    title: "Why roles work",
                    body: "A role gives AI a point of view. It shapes the tone, focus and depth of its responses.",
                    chips: [
                        ConceptChip(label: "Editor", symbol: "pencil", example: "Act as an editor. Tighten this paragraph without changing my meaning."),
                        ConceptChip(label: "Coach", symbol: "figure.run", example: "Act as a public speaking coach. Check my speech for pace."),
                        ConceptChip(label: "Marker", symbol: "checkmark.seal", example: "Act as a uni marker. Grade my intro against the rubric."),
                        ConceptChip(label: "Tutor", symbol: "graduationcap", example: "Act as a patient maths tutor. Explain derivatives step by step.")
                    ],
                    tipTitle: "Be specific, not fancy",
                    tipBody: "“Act as a patient maths tutor” is more useful than “Act as a genius”.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "One small addition can turn a generic result into a more focused one.",
                    withoutLabel: "WITHOUT A ROLE",
                    withoutPrompt: "Give me feedback on my report introduction.",
                    withLabel: "WITH A ROLE · ADDED ROLE IN QUOTES",
                    before: "",
                    added: "“Act as a uni marker who values clear arguments.”",
                    after: "Give me feedback on my report introduction.",
                    whyTitle: "Why it's better",
                    whyBody: "AI now has a clear point of view. It's more likely to judge your argument like a marker, not just fix the wording.")),
                .quiz(QuizQuestion(
                    id: "l2-q1",
                    question: "Which prompt gives AI the clearest role for the task?",
                    options: [
                        QuizOption(id: "A", text: "Act as a public speaking coach. Check my speech for pace and clarity."),
                        QuizOption(id: "B", text: "Check my speech for pace and clarity and make it sound really polished.",
                                   hint: "There's no role here, so AI has to guess whose standards to use."),
                        QuizOption(id: "C", text: "Act as a world-class genius. Check my speech for pace and clarity.",
                                   hint: "“World-class genius” is fancy, not specific. Who would actually coach a speech?")
                    ],
                    correctOptionID: "A",
                    successBody: "It names a specific expert who knows exactly what to check in a speech."))
            ]),

        Lesson(
            id: 3, title: "Add Useful Context", minutes: 5,
            steps: [
                .concept(ConceptContent(
                    title: "Context fills the gaps",
                    body: "AI only knows what you tell it. Audience, purpose, length and constraints help it fit the answer to your situation.",
                    chips: [
                        ConceptChip(label: "Audience", symbol: "person.3.fill", example: "It's for first-year nursing students."),
                        ConceptChip(label: "Purpose", symbol: "scope", example: "I'm using it to prep for a tutorial."),
                        ConceptChip(label: "Length", symbol: "ruler", example: "Keep it under 200 words."),
                        ConceptChip(label: "Constraints", symbol: "clock", example: "It's due tomorrow, so focus on the key points.")
                    ],
                    tipTitle: "Share what matters, skip the rest",
                    tipBody: "Your unit, word limit and marking criteria beat your life story.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "The same request, with one line of context added.",
                    withoutLabel: "WITHOUT CONTEXT",
                    withoutPrompt: "Write a summary of this article.",
                    withLabel: "WITH CONTEXT · ADDED CONTEXT IN QUOTES",
                    before: "Write a summary of this article.",
                    added: "“It's for a 2-minute tutorial talk to first-year nursing students.”",
                    after: "",
                    whyTitle: "Why it's better",
                    whyBody: "AI can now pick the right length, vocabulary and key points for that audience.")),
                .quiz(QuizQuestion(
                    id: "l3-q1",
                    question: "You need help with a cover letter. Which prompt adds the most useful context?",
                    options: [
                        QuizOption(id: "A", text: "Write me a cover letter. Make it good.",
                                   hint: "“Make it good” doesn't tell AI anything about the job or you."),
                        QuizOption(id: "B", text: "Write a cover letter for a graduate data analyst role at a bank. I have 2 years of SQL experience. Keep it under 300 words."),
                        QuizOption(id: "C", text: "Write a cover letter. I love coffee, live in Melbourne and have a cat.",
                                   hint: "That's context, but not context that matters for this job.")
                    ],
                    correctOptionID: "B",
                    successBody: "It shares the role, your relevant experience and a length limit."))
            ]),

        Lesson(
            id: 4, title: "Defining the Task", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Use a clear action verb",
                    body: "Vague asks get vague answers. Start with a verb that says exactly what you want.",
                    chips: [
                        ConceptChip(label: "Summarise", symbol: "text.alignleft", example: "Summarise this reading in 3 sentences."),
                        ConceptChip(label: "Compare", symbol: "arrow.left.arrow.right", example: "Compare these two theories in a table."),
                        ConceptChip(label: "Critique", symbol: "magnifyingglass", example: "Critique the weakest point in my argument."),
                        ConceptChip(label: "Explain", symbol: "lightbulb", example: "Explain this concept like I'm new to it.")
                    ],
                    tipTitle: "One task at a time",
                    tipBody: "Split big requests into steps. Ask for an outline before the full draft.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Swap a vague ask for a specific one.",
                    withoutLabel: "VAGUE TASK",
                    withoutPrompt: "Can you look at my lab report?",
                    withLabel: "CLEAR TASK · ADDED TASK IN QUOTES",
                    before: "",
                    added: "“Critique the method section and list 3 unclear steps.”",
                    after: "Here's my lab report:",
                    whyTitle: "Why it's better",
                    whyBody: "“Look at” could mean anything. Now AI knows which section, what to look for and how many issues to find.")),
                .quiz(QuizQuestion(
                    id: "l4-q1",
                    question: "Which prompt defines the task most clearly?",
                    options: [
                        QuizOption(id: "A", text: "Do something with these lecture notes.",
                                   hint: "“Do something” leaves AI guessing what you need."),
                        QuizOption(id: "B", text: "Help me with my notes, maybe summarise or explain or whatever works.",
                                   hint: "Offering several options makes AI pick for you. Choose one task."),
                        QuizOption(id: "C", text: "Turn these lecture notes into 10 quiz questions with answers.")
                    ],
                    correctOptionID: "C",
                    successBody: "It uses a clear verb, a number and a defined output."))
            ]),

        Lesson(
            id: 5, title: "Shape the Output", minutes: 5,
            steps: [
                .concept(ConceptContent(
                    title: "Ask for the format you need",
                    body: "Tell AI how the answer should look: bullet points, a table, a word limit or numbered steps. It saves you reformatting later.",
                    chips: [
                        ConceptChip(label: "Table", symbol: "tablecells", example: "…as a table with 3 columns."),
                        ConceptChip(label: "Bullets", symbol: "list.bullet", example: "…as 5 bullet points."),
                        ConceptChip(label: "Word limit", symbol: "textformat.size", example: "…in under 100 words."),
                        ConceptChip(label: "Steps", symbol: "list.number", example: "…as numbered steps.")
                    ],
                    tipTitle: "Show an example",
                    tipBody: "If you have a format in mind, paste a short sample and say “match this style”.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Add one line about the format.",
                    withoutLabel: "NO FORMAT",
                    withoutPrompt: "Compare Python and R for data analysis.",
                    withLabel: "WITH A FORMAT · ADDED FORMAT IN QUOTES",
                    before: "Compare Python and R for data analysis.",
                    added: "“Use a table with columns for speed, libraries and learning curve.”",
                    after: "",
                    whyTitle: "Why it's better",
                    whyBody: "You get a side-by-side answer you can scan in seconds instead of long paragraphs.")),
                .quiz(QuizQuestion(
                    id: "l5-q1",
                    question: "You want study notes you can skim on the tram. Which prompt shapes the output best?",
                    options: [
                        QuizOption(id: "A", text: "Summarise chapter 4.",
                                   hint: "No format, so you might get long paragraphs."),
                        QuizOption(id: "B", text: "Summarise chapter 4 in as much detail as possible.",
                                   hint: "More detail makes it harder to skim, not easier."),
                        QuizOption(id: "C", text: "Summarise chapter 4 as 6 bullet points, each under 15 words.")
                    ],
                    correctOptionID: "C",
                    successBody: "A bullet count and word limit make it quick to skim."))
            ]),

        Lesson(
            id: 6, title: "Foundations Final Challenge", minutes: 8,
            steps: [
                .concept(ConceptContent(
                    title: "Put all four together",
                    body: "Role, context, task and format work best as a team. A quick order to follow: who, why, what, how.",
                    chips: [
                        ConceptChip(label: "Who", symbol: "person.fill", example: "Act as a patient statistics tutor."),
                        ConceptChip(label: "Why", symbol: "info.circle.fill", example: "My exam is in 3 days."),
                        ConceptChip(label: "What", symbol: "checklist", example: "Quiz me on hypothesis testing"),
                        ConceptChip(label: "How", symbol: "list.bullet", example: "one question at a time.")
                    ],
                    tipTitle: "Then refine",
                    tipBody: "Your first prompt is a draft. Read the answer, then ask a follow-up to adjust.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "From a one-liner to a complete prompt.",
                    withoutLabel: "BEFORE",
                    withoutPrompt: "Help me study for my exam.",
                    withLabel: "AFTER · ADDED PARTS IN QUOTES",
                    before: "",
                    added: "“Act as a patient statistics tutor. My exam is in 3 days and I struggle with hypothesis testing.”",
                    after: "Quiz me with 5 questions, one at a time, and explain each answer.",
                    whyTitle: "Why it's better",
                    whyBody: "Every part is there: a role, honest context, a clear task and a format that keeps it interactive.")),
                .quiz(QuizQuestion(
                    id: "l6-q1",
                    question: "Which prompt uses all four building blocks?",
                    options: [
                        QuizOption(id: "A", text: "Act as a career coach. I'm a final-year IT student applying for grad roles. Review my resume summary and give 3 bullet-point fixes."),
                        QuizOption(id: "B", text: "Act as a career coach and review my resume.",
                                   hint: "Good role and task, but no context or output format."),
                        QuizOption(id: "C", text: "I'm applying for grad roles. Make my resume better, in bullet points.",
                                   hint: "There's context, a task and a format, but no role.")
                    ],
                    correctOptionID: "A",
                    successBody: "Role, context, task and format are all there."))
            ])
    ]

    // MARK: - Lessons (Module 2 · Steer and Refine)

    static let module2Lessons: [Lesson] = [
        Lesson(
            id: 7, title: "Inside the Machine", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "How AI writes",
                    body: "AI predicts likely next words from patterns it has learned. It can't see your lectures, files or rubric unless you share them.",
                    chips: [
                        ConceptChip(label: "Patterns", symbol: "chart.line.uptrend.xyaxis", example: "It learned from huge amounts of text."),
                        ConceptChip(label: "Predictions", symbol: "wand.and.stars", example: "It picks the most likely next words."),
                        ConceptChip(label: "Your prompt", symbol: "text.bubble", example: "It only sees what's in the chat."),
                        ConceptChip(label: "Limits", symbol: "eye.slash", example: "It can't open your lecture slides.")
                    ],
                    tipTitle: "Clear in, clear out",
                    tipBody: "The less AI has to guess, the better the answer.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Name what AI can't see.",
                    withoutLabel: "ASSUMES AI KNOWS",
                    withoutPrompt: "Explain the theory from this week's lecture.",
                    withLabel: "GIVES AI WHAT IT NEEDS · ADDED DETAIL IN QUOTES",
                    before: "Explain",
                    added: "“Maslow's hierarchy of needs, which we covered this week,”",
                    after: "using one workplace example.",
                    whyTitle: "Why it's better",
                    whyBody: "AI can't see your lecture. Naming the theory removes the guesswork.")),
                .quiz(QuizQuestion(
                    id: "l7-q1",
                    question: "Why might AI give a wrong answer about “my assignment brief”?",
                    options: [
                        QuizOption(id: "A", text: "It can't see the brief unless you paste it in."),
                        QuizOption(id: "B", text: "It's ignoring you on purpose.",
                                   hint: "AI isn't ignoring you. It just doesn't have the information."),
                        QuizOption(id: "C", text: "Briefs are too long for AI to read.",
                                   hint: "Most briefs are fine to paste. The real issue is AI can't see it at all.")
                    ],
                    correctOptionID: "A",
                    successBody: "AI only knows what's in the chat. Share the brief to get a relevant answer."))
            ]),

        Lesson(
            id: 8, title: "Draw the Lines", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Set the boundaries",
                    body: "Constraints tell AI what to stay within or avoid: word limits, reading level, sources, or parts it shouldn't change.",
                    chips: [
                        ConceptChip(label: "Word limit", symbol: "textformat.size", example: "Keep it under 150 words."),
                        ConceptChip(label: "Don't", symbol: "nosign", example: "Don't change my argument."),
                        ConceptChip(label: "Only use", symbol: "doc.text", example: "Only use the reading I pasted."),
                        ConceptChip(label: "Level", symbol: "graduationcap", example: "Explain it at first-year level.")
                    ],
                    tipTitle: "Say what not to do",
                    tipBody: "“Only fix grammar, don't change my ideas” keeps your work yours.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Add limits so AI only changes what you want.",
                    withoutLabel: "NO BOUNDARIES",
                    withoutPrompt: "Improve my paragraph.",
                    withLabel: "WITH BOUNDARIES · ADDED LIMITS IN QUOTES",
                    before: "Fix the grammar in my paragraph.",
                    added: "“Don't change my argument or add new ideas. Keep it under 150 words.”",
                    after: "",
                    whyTitle: "Why it's better",
                    whyBody: "Your ideas stay yours. AI only fixes what you asked.")),
                .quiz(QuizQuestion(
                    id: "l8-q1",
                    question: "You want better flow but want to keep your own voice. Which prompt sets the right boundary?",
                    options: [
                        QuizOption(id: "A", text: "Make my essay sound smarter.",
                                   hint: "This invites AI to rewrite your voice. What should it leave alone?"),
                        QuizOption(id: "B", text: "Rewrite my essay so it flows better.",
                                   hint: "A rewrite replaces your wording. Set a limit."),
                        QuizOption(id: "C", text: "Suggest transitions between my paragraphs, but don't reword my sentences.")
                    ],
                    correctOptionID: "C",
                    successBody: "It targets flow and protects your own writing."))
            ]),

        Lesson(
            id: 9, title: "Be the Critic", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Don't accept the first answer",
                    body: "Read AI's reply like a marker. Check it's accurate, on task, and at the right length and level.",
                    chips: [
                        ConceptChip(label: "Accurate?", symbol: "checkmark.circle", example: "Are the facts right?"),
                        ConceptChip(label: "On task?", symbol: "scope", example: "Did it answer what I asked?"),
                        ConceptChip(label: "Right length?", symbol: "ruler", example: "I asked for 100 words."),
                        ConceptChip(label: "Right level?", symbol: "graduationcap", example: "Is this pitched for first-year?")
                    ],
                    tipTitle: "Check against your prompt",
                    tipBody: "Did it do everything you asked, and nothing you didn't?")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Turn a vague reaction into useful feedback.",
                    withoutLabel: "PASSIVE",
                    withoutPrompt: "That's not quite right.",
                    withLabel: "CRITICAL · ADDED FEEDBACK IN QUOTES",
                    before: "",
                    added: "“You gave 6 points but I asked for 3, and point 2 isn't about my topic.”",
                    after: "Cut it to the 3 most relevant.",
                    whyTitle: "Why it's better",
                    whyBody: "Specific feedback tells AI exactly what to fix.")),
                .quiz(QuizQuestion(
                    id: "l9-q1",
                    question: "You asked for a 100-word summary and got 250 words. What's the best next step?",
                    options: [
                        QuizOption(id: "A", text: "Use it anyway.",
                                   hint: "It doesn't meet your brief. Ask AI to fix it."),
                        QuizOption(id: "B", text: "Reply: “That's 250 words. Cut it to 100 and keep the main argument.”"),
                        QuizOption(id: "C", text: "Start a new chat with the same prompt.",
                                   hint: "The same prompt will likely give a similar result. Give feedback instead.")
                    ],
                    correctOptionID: "B",
                    successBody: "You name the problem and the fix, so AI can correct it fast."))
            ]),

        Lesson(
            id: 10, title: "Revise It", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Prompting is a conversation",
                    body: "Great results usually take 2–3 rounds. Refine one thing at a time instead of starting over.",
                    chips: [
                        ConceptChip(label: "Add", symbol: "plus.circle", example: "Add one example to point 3."),
                        ConceptChip(label: "Cut", symbol: "scissors", example: "Remove the last paragraph."),
                        ConceptChip(label: "Clarify", symbol: "questionmark.circle", example: "By “impact”, I mean cost to students."),
                        ConceptChip(label: "Reformat", symbol: "arrow.triangle.2.circlepath", example: "Turn this into a table.")
                    ],
                    tipTitle: "Change one thing",
                    tipBody: "If you change everything at once, you won't know what worked.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "A targeted follow-up beats starting over.",
                    withoutLabel: "STARTING OVER",
                    withoutPrompt: "Write it again.",
                    withLabel: "TARGETED REVISION · ADDED CHANGES IN QUOTES",
                    before: "Keep the structure, but",
                    added: "“make the tone more formal and add one example to point 3.”",
                    after: "",
                    whyTitle: "Why it's better",
                    whyBody: "AI keeps what works and only changes what you asked.")),
                .quiz(QuizQuestion(
                    id: "l10-q1",
                    question: "The answer is good but too casual for your report. Which follow-up works best?",
                    options: [
                        QuizOption(id: "A", text: "Make it more formal, but keep the same points."),
                        QuizOption(id: "B", text: "Try again.",
                                   hint: "AI doesn't know what was wrong, so it might change the wrong thing."),
                        QuizOption(id: "C", text: "No, that's wrong.",
                                   hint: "This doesn't tell AI what to fix. Be specific.")
                    ],
                    correctOptionID: "A",
                    successBody: "It says what to change and what to keep."))
            ])
    ]

    // MARK: - Lessons (Module 3 · Thinking Deeply and Responsibly)

    static let module3Lessons: [Lesson] = [
        Lesson(
            id: 11, title: "Break It Down", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Big tasks, small steps",
                    body: "Big tasks like a literature review work better in steps: pick a focus, outline, then work on one section at a time.",
                    chips: [
                        ConceptChip(label: "Focus", symbol: "scope", example: "Help me narrow my topic."),
                        ConceptChip(label: "Outline", symbol: "list.number", example: "Suggest 4 main sections."),
                        ConceptChip(label: "Draft", symbol: "pencil", example: "Give feedback on my draft of section 1."),
                        ConceptChip(label: "Review", symbol: "checkmark.circle", example: "Check my sections link together.")
                    ],
                    tipTitle: "One step per prompt",
                    tipBody: "Check each step before you move on.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Split a huge ask into a first step.",
                    withoutLabel: "ALL AT ONCE",
                    withoutPrompt: "Plan my whole research project.",
                    withLabel: "STEP BY STEP · ADDED STEP IN QUOTES",
                    before: "",
                    added: "“First, help me narrow my topic to one research question.”",
                    after: "We'll plan the method after.",
                    whyTitle: "Why it's better",
                    whyBody: "Each step gets AI's full focus, and you stay in control.")),
                .quiz(QuizQuestion(
                    id: "l11-q1",
                    question: "Which is the best first prompt for a 3,000-word report?",
                    options: [
                        QuizOption(id: "A", text: "Write my 3,000-word report on renewable energy policy.",
                                   hint: "That's the whole task at once, and the work wouldn't be yours."),
                        QuizOption(id: "B", text: "Make my report good.",
                                   hint: "“Good” is vague. Start with one clear step."),
                        QuizOption(id: "C", text: "Help me outline the main sections of my report on renewable energy policy.")
                    ],
                    correctOptionID: "C",
                    successBody: "An outline is a clear first step you can build on."))
            ]),

        Lesson(
            id: 12, title: "Think Deeper", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Ask AI to show its thinking",
                    body: "Ask for reasoning, pros and cons, or counter-arguments. It helps you understand, not just copy.",
                    chips: [
                        ConceptChip(label: "Why?", symbol: "questionmark.bubble", example: "Explain your reasoning."),
                        ConceptChip(label: "Pros & cons", symbol: "plus.forwardslash.minus", example: "List the pros and cons of each option."),
                        ConceptChip(label: "Counter-argument", symbol: "arrow.uturn.left", example: "What's the strongest argument against this?"),
                        ConceptChip(label: "Step by step", symbol: "list.number", example: "Walk me through it step by step.")
                    ],
                    tipTitle: "Learn, don't just get answers",
                    tipBody: "“Explain your reasoning” turns an answer into a lesson.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Ask for the thinking, not just the answer.",
                    withoutLabel: "JUST THE ANSWER",
                    withoutPrompt: "What's the answer to question 4?",
                    withLabel: "THE THINKING · ADDED ASK IN QUOTES",
                    before: "Walk me through question 4 step by step,",
                    added: "“but don't give me the final answer, so I can try it myself.”",
                    after: "",
                    whyTitle: "Why it's better",
                    whyBody: "You build the skill, and you can check whether AI's logic holds up.")),
                .quiz(QuizQuestion(
                    id: "l12-q1",
                    question: "Which prompt helps you think more deeply about your essay argument?",
                    options: [
                        QuizOption(id: "A", text: "Give me the strongest counter-argument to my thesis and how I could respond."),
                        QuizOption(id: "B", text: "Is my argument good?",
                                   hint: "A yes/no question won't push your thinking."),
                        QuizOption(id: "C", text: "Write a better argument for me.",
                                   hint: "AI would do the thinking for you. Ask it to challenge you instead.")
                    ],
                    correctOptionID: "A",
                    successBody: "Testing your argument against a challenge makes it stronger."))
            ]),

        Lesson(
            id: 13, title: "Spot the Bluff", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Sounding sure isn't being right",
                    body: "AI sometimes makes up facts, quotes or references that look real. Check anything you plan to use or submit.",
                    chips: [
                        ConceptChip(label: "Fake citations", symbol: "book.closed", example: "A journal article that doesn't exist."),
                        ConceptChip(label: "Wrong dates", symbol: "calendar", example: "The right event, the wrong year."),
                        ConceptChip(label: "Made-up stats", symbol: "percent", example: "“73% of students…” with no source."),
                        ConceptChip(label: "Confident tone", symbol: "speaker.wave.3", example: "It sounds certain, even when it's wrong.")
                    ],
                    tipTitle: "Verify the source",
                    tipBody: "Look up every reference in your library database before you use it.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Ask for help finding sources, not the sources themselves.",
                    withoutLabel: "TRUSTS BLINDLY",
                    withoutPrompt: "Give me 5 references for my essay.",
                    withLabel: "BUILT-IN CHECKING · ADDED ASK IN QUOTES",
                    before: "",
                    added: "“Suggest 5 search terms I can use in my library database”",
                    after: "to find peer-reviewed sources on this topic.",
                    whyTitle: "Why it's better",
                    whyBody: "You find real sources yourself instead of risking made-up ones.")),
                .quiz(QuizQuestion(
                    id: "l13-q1",
                    question: "AI gives you a reference that looks perfect. What should you do?",
                    options: [
                        QuizOption(id: "A", text: "Paste it straight into your reference list.",
                                   hint: "It might not exist. Check it first."),
                        QuizOption(id: "B", text: "Search for it in your library database to confirm it exists."),
                        QuizOption(id: "C", text: "Ask AI if it's real and trust its answer.",
                                   hint: "AI can confidently confirm its own mistakes. Check an independent source.")
                    ],
                    correctOptionID: "B",
                    successBody: "Checking the original source is the only way to be sure."))
            ]),

        Lesson(
            id: 14, title: "Using It Right", minutes: 7,
            steps: [
                .concept(ConceptContent(
                    title: "Use AI as a study partner",
                    body: "AI can explain, quiz you and give feedback. Submitting AI's work as your own can breach academic integrity.",
                    chips: [
                        ConceptChip(label: "Explain", symbol: "lightbulb", example: "Explain this concept in simpler words."),
                        ConceptChip(label: "Quiz me", symbol: "questionmark.circle", example: "Quiz me on week 3."),
                        ConceptChip(label: "Feedback", symbol: "text.bubble", example: "Give feedback on my draft."),
                        ConceptChip(label: "Brainstorm", symbol: "sparkles", example: "Suggest 5 angles I could explore.")
                    ],
                    tipTitle: "Check your unit's rules",
                    tipBody: "AI rules differ between units. If you're unsure, ask your lecturer and acknowledge AI use when required.")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "Same assignment, very different use of AI.",
                    withoutLabel: "OUTSOURCING",
                    withoutPrompt: "Write my reflection essay for me.",
                    withLabel: "LEARNING · ADDED ASK IN QUOTES",
                    before: "",
                    added: "“Ask me 5 questions to help me reflect on my placement,”",
                    after: "then give feedback on my answers.",
                    whyTitle: "Why it's better",
                    whyBody: "The thinking and writing stay yours. AI helps you do it better.")),
                .quiz(QuizQuestion(
                    id: "l14-q1",
                    question: "Which is the most responsible way to use AI on an assessed essay?",
                    options: [
                        QuizOption(id: "A", text: "Generate the full essay and submit it.",
                                   hint: "Submitting AI's work as your own is likely an academic integrity breach."),
                        QuizOption(id: "B", text: "Reword AI's essay so it's harder to detect.",
                                   hint: "Disguised AI work still isn't your own work."),
                        QuizOption(id: "C", text: "Get feedback on your own draft, following your unit's AI rules.")
                    ],
                    correctOptionID: "C",
                    successBody: "You do the work, AI helps you improve it, and you stay within the rules."))
            ]),

        Lesson(
            id: 15, title: "Module 3 Final Challenge", minutes: 7,   // Optional in the design
            steps: [
                .concept(ConceptContent(
                    title: "Think it through",
                    body: "Put Module 3 together: break the task down, think deeper, check the facts and use AI responsibly.",
                    chips: [
                        ConceptChip(label: "Break down", symbol: "square.split.2x2", example: "Start with an outline."),
                        ConceptChip(label: "Think deeper", symbol: "brain.head.profile", example: "Challenge my argument."),
                        ConceptChip(label: "Verify", symbol: "checkmark.shield", example: "I'll check the sources myself."),
                        ConceptChip(label: "Use it right", symbol: "hand.raised", example: "Follow my unit's AI rules.")
                    ],
                    tipTitle: "Ask yourself",
                    tipBody: "Would I be comfortable showing my lecturer this chat?")),
                .comparison(ComparisonContent(
                    title: "See the difference",
                    intro: "From outsourcing to a deep, responsible prompt.",
                    withoutLabel: "BEFORE",
                    withoutPrompt: "Write my essay on climate policy with references.",
                    withLabel: "AFTER · ADDED PARTS IN QUOTES",
                    before: "I'm writing an essay on climate policy.",
                    added: "“First, help me outline 3 main arguments and give the strongest counter-argument for each.”",
                    after: "I'll find and check sources myself.",
                    whyTitle: "Why it's better",
                    whyBody: "It breaks the task down, pushes your thinking and keeps the work yours.")),
                .quiz(QuizQuestion(
                    id: "l15-q1",
                    question: "Which prompt shows the most responsible, deep-thinking approach?",
                    options: [
                        QuizOption(id: "A", text: "Write my case study answer and include 5 references.",
                                   hint: "AI does the work, and the references might not be real."),
                        QuizOption(id: "B", text: "Explain the key issues in this case study, then challenge my draft analysis with 2 counter-points."),
                        QuizOption(id: "C", text: "Summarise the case study so I don't have to read it.",
                                   hint: "If you skip the reading, you can't check whether AI got it right.")
                    ],
                    correctOptionID: "B",
                    successBody: "You stay in charge of the analysis, and AI helps you think harder."))
            ])
    ]

    // MARK: - Badges (27 total: 15 lesson badges + 12 others)

    static let badges: [Badge] = {
        var list: [Badge] = []

        // Green · Learning — one per lesson, across all 3 modules
        let lessonSymbols = [
            // Module 1
            "list.bullet.rectangle", "person.crop.square", "text.badge.plus",
            "target", "tablecells", "flag.checkered",
            // Module 2
            "cpu", "square.dashed", "magnifyingglass", "arrow.triangle.2.circlepath",
            // Module 3
            "square.split.2x2", "brain.head.profile", "exclamationmark.triangle",
            "checkmark.shield", "flag.checkered.2.crossed"
        ]
        for lesson in allLessons {
            let index = lesson.id - 1
            let symbol = lessonSymbols.indices.contains(index) ? lessonSymbols[index] : "star"
            list.append(Badge(id: "lesson-\(lesson.id)", name: lesson.title,
                              detail: "Complete lesson \(lesson.id)", tier: .green, category: .lesson,
                              symbol: symbol, rule: .completeLesson(lesson.id)))
        }

        list += [
            // Module award
            Badge(id: "module-foundations", name: "Foundations Trophy", detail: "Finish all 6 lessons",
                  tier: .winged, category: .module, symbol: "trophy.fill", rule: .completeModule(1)),

            // Purple · Habits
            Badge(id: "streak-7", name: "7-Day Streak", detail: "Learn 7 days in a row",
                  tier: .purple, category: .streak, symbol: "flame.fill", rule: .streakDays(7)),
            Badge(id: "streak-30", name: "30-Day Streak", detail: "Learn 30 days in a row",
                  tier: .purple, category: .streak, symbol: "flame.circle.fill", rule: .streakDays(30)),
            Badge(id: "practice-champion", name: "Challenge Champion", detail: "Finish 10 daily challenges",
                  tier: .purple, category: .practice, symbol: "dumbbell.fill", rule: .dailyChallenges(10)),

            // Milestones
            Badge(id: "early-bird", name: "Early Bird", detail: "Finish a lesson before 9am",
                  tier: .holo, category: .milestone, symbol: "sunrise.fill", rule: .lessonBeforeHour(9)),
            Badge(id: "flawless", name: "Flawless", detail: "Score 100 on a practice challenge",
                  tier: .winged, category: .milestone, symbol: "star.fill", rule: .practiceScore(100)),
            Badge(id: "diamond-prompter", name: "Diamond Prompter", detail: "Finish every lesson in the course",
                  tier: .holo, category: .milestone, symbol: "diamond.fill", rule: .completeLessons(count: allLessons.count)),

            // Limited time · holiday editions
            Badge(id: "holiday-summer-2026", name: "Summer Holidays 2026",
                  detail: "1–31 Dec · finish 3 lessons over the break",
                  tier: .winged, category: .holiday, symbol: "sun.max.fill",
                  rule: .lessonsDuring(start: day(2026, 12, 1), end: day(2027, 1, 1), count: 3),
                  shortLabel: "1–31 Dec"),
            Badge(id: "holiday-halloween-2026", name: "Halloween 2026",
                  detail: "31 Oct · finish 1 lesson", tier: .winged, category: .holiday, symbol: "moon.stars.fill",
                  rule: .lessonsDuring(start: day(2026, 10, 31), end: day(2026, 11, 1), count: 1),
                  shortLabel: "31 Oct"),
            Badge(id: "holiday-diwali-2026", name: "Diwali 2026",
                  detail: "8 Nov · finish 1 lesson", tier: .winged, category: .holiday, symbol: "sparkles",
                  rule: .lessonsDuring(start: day(2026, 11, 8), end: day(2026, 11, 9), count: 1),
                  shortLabel: "8 Nov"),
            Badge(id: "holiday-newyear-2027", name: "New Year 2027",
                  detail: "1–7 Jan · finish 1 lesson", tier: .winged, category: .holiday, symbol: "party.popper.fill",
                  rule: .lessonsDuring(start: day(2027, 1, 1), end: day(2027, 1, 8), count: 1),
                  shortLabel: "1–7 Jan"),
            Badge(id: "holiday-lunar-2027", name: "Lunar New Year",
                  detail: "6–20 Feb · finish 1 lesson", tier: .winged, category: .holiday, symbol: "gift.fill",
                  rule: .lessonsDuring(start: day(2027, 2, 6), end: day(2027, 2, 21), count: 1),
                  shortLabel: "Feb 2027")
        ]
        return list
    }()

    // MARK: - Prompty tips (Home screen, random on tap — like SurpriseMeView)

    static let promptyTips: [String] = [
        "Be specific, not fancy!",
        "Who should AI pretend to be?",
        "Tell AI who it's for.",
        "Ask for a format: bullets, table or steps.",
        "Start with a clear verb: summarise, compare, critique.",
        "Your first prompt is a draft. Follow up to refine it!",
        "Learn to prompt, not to copy."
    ]

    // MARK: - Daily Prompt challenges (rotates daily)

    static let dailyChallenges: [DailyChallenge] = [
        DailyChallenge(scenario: "You have a 1,500-word essay on renewable energy due Friday and want feedback on your thesis statement.",
                       focus: "Give AI a clear role."),
        DailyChallenge(scenario: "You need to explain a statistics concept to your study group tomorrow.",
                       focus: "Add useful context about your audience."),
        DailyChallenge(scenario: "Your week 5 lecture notes are messy and you want to revise them.",
                       focus: "Define one clear task."),
        DailyChallenge(scenario: "You're preparing for an interview for a graduate data analyst role.",
                       focus: "Use all four building blocks."),
        DailyChallenge(scenario: "You want a reading-list summary you can skim on the tram.",
                       focus: "Shape the output format."),
        DailyChallenge(scenario: "Your group has finished a report and you want to check the conclusion.",
                       focus: "Pick a specific, not fancy, role.")
    ]

    static func challenge(for date: Date = .now) -> DailyChallenge {
        let index = Calendar.current.ordinality(of: .day, in: .era, for: date) ?? 0
        return dailyChallenges[index % dailyChallenges.count]
    }

    private static func day(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar(identifier: .gregorian).date(from: DateComponents(year: year, month: month, day: day)) ?? .distantPast
    }
}

