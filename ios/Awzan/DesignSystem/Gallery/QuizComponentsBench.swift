// The gallery's pages for the quiz's components: the bar, the prompt card, the answer sheet, the diff, the grid and the peek.

import SwiftUI

/// The quiz's components in every state, a page at a time. Each page is about one screen
/// tall, so a screenshot of it shows all of it.
///
/// CHOICE: several pages from one file, each its own bench, because every state of the
/// quiz's components is several screens tall and a screenshot shows one screen.
/// QuizComponentsBenchTests pins their ids, which the screenshot script takes.
///
/// Used by: DesignSystemGallery, through `benches`.
struct QuizComponentsBench: View {
    /// One page, in the order the gallery shows them. The raw value is the name a
    /// screenshot asks for: `quiz-bar`.
    ///
    /// Used by: `benches`, the body's switch, and QuizComponentsBenchTests.
    enum Page: String, CaseIterable {
        case bar = "quiz-bar"
        case promptDerived = "quiz-prompt-derived"
        case promptSpec = "quiz-prompt-spec"
        case promptMeaning = "quiz-prompt-meaning"
        case sheet = "quiz-sheet"
        case sheetTyped = "quiz-sheet-typed"
        case sheetRight = "quiz-sheet-right"
        case grid = "quiz-grid"
        case gridCommand = "quiz-grid-command"
        case peek = "quiz-peek"

        /// The page's heading, short enough for one line.
        ///
        /// Used by: `benches`, for each bench's title.
        var title: String {
            switch self {
            case .bar: "Quiz · bar, word card"
            case .promptDerived: "Quiz · derived cards"
            case .promptSpec: "Quiz · the spec card"
            case .promptMeaning: "Quiz · meaning card"
            case .sheet: "Quiz · answer sheet"
            case .sheetTyped: "Quiz · a typed miss"
            case .sheetRight: "Quiz · right, and diffs"
            case .grid: "Quiz · paradigm grid"
            case .gridCommand: "Quiz · the amr's grid"
            case .peek: "Quiz · the table peek"
            }
        }
    }

    /// Every page as a gallery bench, in the page's order.
    ///
    /// Used by: DesignSystemGallery's `benches`, and QuizComponentsBenchTests.
    static var benches: [GalleryBench] {
        Page.allCases.map { page in
            GalleryBench(id: page.rawValue, title: page.title) { QuizComponentsBench(page: page) }
        }
    }

    let page: Page

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            switch page {
            case .bar: bar
            case .promptDerived: promptDerived
            case .promptSpec: promptSpec
            case .promptMeaning: promptMeaning
            case .sheet: sheet
            case .sheetTyped: sheetTyped
            case .sheetRight: sheetRight
            case .grid: grid
            case .gridCommand: gridCommand
            case .peek: peek
            }
        }
    }

    // MARK: - The bar and the prompt card

    private var bar: some View {
        Group {
            caption("2 of 5, the first of 20, the last of 10, then endless")
            QuizBar(.fixedLength(now: 1, total: 5, count: "2 of 5"), quitLabel: "Quit") {}
            QuizBar(.fixedLength(now: 0, total: 20, count: "1 of 20"), quitLabel: "Quit") {}
            QuizBar(.fixedLength(now: 9, total: 10, count: "10 of 10"), quitLabel: "Quit") {}
            QuizBar(.endless(right: 12, wrong: 3, endLabel: "End quiz") {}, quitLabel: "Quit") {}
            caption("word · full, then compact")
            PromptCard(.word(text: "تَنْصُرُ", gloss: "“to help”"), size: .full)
            PromptCard(.word(text: "تَنْصُرُ", gloss: "“to help”"), size: .compact)
        }
    }

    private var promptDerived: some View {
        Group {
            caption("derivedWord · full, then compact")
            PromptCard(.derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”"), size: .full)
            PromptCard(.derivedWord(text: "اِسْتِظْلَال", gloss: "“to seek shade”"), size: .compact)
            caption("derivedRequest · full")
            PromptCard(Self.derivedRequest, size: .full)
        }
    }

    private var promptSpec: some View {
        Group {
            caption("spec · full, then compact")
            PromptCard(Self.spec, size: .full)
            PromptCard(Self.spec, size: .compact)
        }
    }

    private var promptMeaning: some View {
        Group {
            caption("meaning · full, then compact")
            PromptCard(Self.meaning, size: .full)
            PromptCard(Self.meaning, size: .compact)
            caption("derivedRequest · compact")
            PromptCard(Self.derivedRequest, size: .compact)
        }
    }

    private static let spec = PromptCardContent.spec(
        radicals: ["ظ", "ه", "ر"], gloss: "“to appear”",
        pills: [
            PromptPill("Form I", arabic: nil),
            PromptPill("present", arabic: "مُضَارِع"),
            PromptPill("maʿrūf", arabic: "مَعْرُوف"),
            PromptPill("marfūʿ", arabic: "مَرْفُوع"),
            PromptPill("he", arabic: "هُوَ"),
        ]
    )
    private static let meaning = PromptCardContent.meaning(
        reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"]
    )
    private static let derivedRequest = PromptCardContent.derivedRequest(
        verb: "اِسْتَمَدَّ", gloss: "“to seek help / draw from”",
        pills: [PromptPill("Form X", arabic: nil), PromptPill("doer noun", arabic: "اسْم فَاعِل")]
    )

    // MARK: - The answer sheet and the diff

    private var sheet: some View {
        Group {
            caption("a parse card with one row missed, short: the verdict, the note and the handle")
            parseMissSheet(.short(open: AnswerSheetButton("Show the explanation") {}))
            caption("the same, tall: two readings, the explanation and two tips")
            parseMissSheet(Self.tall)
        }
    }

    /// تَنْصُرُ with the doer row missed, at the height given.
    ///
    /// Used by: the sheet page, short and tall.
    private func parseMissSheet(_ height: AnswerSheetHeight) -> some View {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")],
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            explanation: "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike. One written form, two pronouns.",
            tips: [
                "The تـ prefix serves both هِيَ and أَنْتَ — only context separates them.",
                "Every muḍāriʿ opens with one of أ ن ي ت, remembered as one word: أَنَيْتُ.",
            ],
            continueButton: AnswerSheetButton("Continue") {},
            height: height,
            room: Self.room
        )
    }

    /// The tall height, its handle closing nothing here.
    private static let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("Hide the explanation") {})

    /// Too little short room for the parse card's every block, and no limit when tall, so
    /// the bench shows every block.
    private static let room = AnswerSheetRoom(short: 120, tall: nil)

    private var sheetTyped: some View {
        Group {
            caption("tall: the diff one ḥaraka off, no tips, See results")
            AnswerSheet(
                verdict: .cross, verdictWord: "Not quite",
                verdictNote: nil,
                readings: ["“he appears / will appear”"],
                fullTable: AnswerSheetButton("Full table") {},
                diff: Self.diffOneHarakaOff,
                explanation: "يَظْهَرُ is فِعْل مُضَارِع مَرْفُوع, Form I, from ظَهَرَ يَظْهَرُ.",
                tips: [],
                continueButton: AnswerSheetButton("See results") {},
                height: Self.tall,
                room: Self.room
            )
        }
    }

    private var sheetRight: some View {
        Group {
            caption("right, no chart, short: every block fits, so no handle")
            AnswerSheet(
                verdict: .tick, verdictWord: "Correct",
                verdictNote: nil,
                readings: [],
                fullTable: nil,
                diff: nil,
                explanation: "مُسْتَمِدّ is the اسْم فَاعِل of اِسْتَمَدَّ, Form X.",
                tips: [],
                continueButton: AnswerSheetButton("Continue") {},
                height: .short(open: AnswerSheetButton("Show the explanation") {}),
                room: AnswerSheetRoom(short: 400, tall: nil)
            )
            caption("diff: the typed word stops short, so only the right one is marked")
            AnswerDiff(typed: "نَصَرَ", typedLabel: "You wrote", expected: "نَصَرَتْ", expectedLabel: "Correct",
                       divergeAt: 3, note: "It diverges at letter 4.")
            caption("diff: nothing to mark, and no note")
            AnswerDiff(typed: "يَنْصُرُ", typedLabel: "You wrote", expected: "يَنْصُرُ", expectedLabel: "Correct",
                       divergeAt: nil, note: nil)
        }
    }

    private static let diffOneHarakaOff = AnswerDiff(
        typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
        divergeAt: 3, note: "It diverges at letter 4."
    )

    // MARK: - The grid and the peek

    private var grid: some View {
        Group {
            caption("نصر, Form I, muḍāriʿ, maʿrūf, marfūʿ: تَنْصُرُ is هِيَ and أَنْتَ, both outlined")
            ParadigmGrid(.fullChart, cells: Self.mudari, columnHeads: Self.heads)
        }
    }

    private var gridCommand: some View {
        Group {
            caption("قول, Form I, amr, met at أَنْتَ")
            ParadigmGrid(.command, cells: Self.amr, columnHeads: Self.heads)
            caption("the same with its last word taken out, to show a cell with no word (made up)")
            ParadigmGrid(.command, cells: Array(Self.amr.dropLast())
                + [ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, isHit: false)], columnHeads: Self.heads)
        }
    }

    private var peek: some View {
        ZStack {
            // A stand-in for the quiz behind the peek.
            VStack(spacing: Midad.space2) {
                QuizBar(.fixedLength(now: 0, total: 4, count: "1 of 4"), quitLabel: "Quit") {}
                PromptCard(.word(text: "قُلْ", gloss: "“to say”"), size: .compact)
                Spacer()
            }
            // CHOICE: the command's chart, so the dimmed quiz shows above it. The full chart's
            // peek is FullTablePeek's preview.
            FullTablePeek(
                citation: "قَالَ يَقُولُ", chartLabel: "Form I · amr",
                layout: .command, cells: Self.amr, columnHeads: Self.heads,
                backLabel: "Back to the question"
            ) {}
        }
        .frame(height: 690)
    }

    private static let heads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]

    /// نصر, Form I, muḍāriʿ, maʿrūf, marfūʿ, from the corpus.
    private static let mudari: [ParadigmGridCell] = [
        ("هُوَ", "يَنْصُرُ"), ("هُمَا", "يَنْصُرَانِ"), ("هُمْ", "يَنْصُرُونَ"),
        ("هِيَ", "تَنْصُرُ"), ("هُمَا", "تَنْصُرَانِ"), ("هُنَّ", "يَنْصُرْنَ"),
        ("أَنْتَ", "تَنْصُرُ"), ("أَنْتُمَا", "تَنْصُرَانِ"), ("أَنْتُمْ", "تَنْصُرُونَ"),
        ("أَنْتِ", "تَنْصُرِينَ"), ("أَنْتُمَا", "تَنْصُرَانِ"), ("أَنْتُنَّ", "تَنْصُرْنَ"),
        ("أَنَا", "أَنْصُرُ"), ("نَحْنُ", "نَنْصُرُ"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.1 == "تَنْصُرُ") }

    /// قول, Form I, amr, from the corpus.
    private static let amr: [ParadigmGridCell] = [
        ("أَنْتَ", "قُلْ"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُمْ", "قُولُوا"),
        ("أَنْتِ", "قُولِي"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُنَّ", "قُلْنَ"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.0 == "أَنْتَ") }

    /// A note on what a sample shows. Some name Arabic words, so their runs are isolated.
    ///
    /// Used by: every page, above each sample.
    private func caption(_ text: String) -> some View {
        RunningText(text, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.inkMuted)
            .foregroundStyle(Midad.inkMuted)
    }
}
