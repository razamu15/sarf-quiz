// The gallery's pages for the quiz's components: the bar, the prompt card, the grid and the peek.

import SwiftUI

/// The quiz's components in every state, a page at a time. Each page is about one screen
/// tall, so a screenshot of it shows all of it.
///
/// CHOICE: several pages from one file, each its own bench, because every state of the
/// quiz's components is several screens tall and a screenshot shows one screen.
/// QuizComponentsBenchTests pins their ids, which the screenshot script takes. The
/// answer sheet's pages are AnswerSheetBench's.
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
        case grid = "quiz-grid"
        case gridLeft = "quiz-grid-left"
        case gridOff = "quiz-grid-off"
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
            case .grid: "Quiz · paradigm grid"
            case .gridLeft: "Quiz · grid, labels left"
            case .gridOff: "Quiz · grid, no labels"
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
            case .grid: grid
            case .gridLeft: gridLeft
            case .gridOff: gridOff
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
            caption("spec · present, full then compact; past, full")
            PromptCard(Self.spec, size: .full)
            PromptCard(Self.spec, size: .compact)
            PromptCard(Self.specPast, size: .full)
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
        radicals: ["ظ", "ه", "ر"], gloss: "“to appear”", factsLabel: "Write the word that is all of these",
        facts: [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "present", arabic: "مُضَارِع"),
            PromptFact("Voice", english: "maʿrūf", arabic: "مَعْرُوف"),
            PromptFact("Iʿrāb", english: "marfūʿ", arabic: "مَرْفُوع"),
            PromptFact("Pronoun", english: "he", arabic: "هُوَ"),
        ]
    )
    /// A past word has no iʿrāb, so no Iʿrāb row.
    private static let specPast = PromptCardContent.spec(
        radicals: ["ك", "ت", "ب"], gloss: "“to write”", factsLabel: "Write the word that is all of these",
        facts: [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "past", arabic: "مَاضٍ"),
            PromptFact("Voice", english: "majhūl", arabic: "مَجْهُول"),
            PromptFact("Pronoun", english: "you two (f)", arabic: "أَنْتُمَا"),
        ]
    )
    private static let meaning = PromptCardContent.meaning(
        reading: "“they two (m) did not teach”", radicals: ["ع", "ل", "م"]
    )
    private static let derivedRequest = PromptCardContent.derivedRequest(
        verb: "اِسْتَمَدَّ", gloss: "“to seek help / draw from”",
        pills: [PromptPill("Form X", arabic: nil), PromptPill("doer noun", arabic: "اسْم فَاعِل")]
    )

    // MARK: - The grid and the peek

    /// A grid of the full chart or the command, drawn with a labelling.
    ///
    /// Used by: every grid page.
    private func labelled(_ layout: ParadigmGridLayout, _ cells: [ParadigmGridCell],
                          _ labelling: ParadigmGridLabelling) -> some View {
        ParadigmGrid(layout, cells: cells, columnHeads: ParadigmGridSamples.columnHeads,
                     rowHeads: ParadigmGridSamples.rowHeads, labelling: labelling)
    }

    private var grid: some View {
        Group {
            caption("نصر, Form I, muḍāriʿ, maʿrūf, marfūʿ: تَنْصُرُ is هِيَ and أَنْتَ, both outlined. Labels right, Arabic over English, m / f")
            labelled(.fullChart, Self.mudari, ParadigmGridSamples.standardLabelling)
            caption("the amr: labels right, English only, gender as colour; the met cell keeps its gold")
            labelled(.command, Self.amr, ParadigmGridLabelling(personLabels: .right, language: .english, genderMark: .colour))
        }
    }

    private var gridLeft: some View {
        Group {
            caption("labels left, Arabic over English, gender as colour: the met cells keep their gold over the tint")
            labelled(.fullChart, Self.mudari, ParadigmGridLabelling(personLabels: .left, language: .arabicOverEnglish, genderMark: .colour))
            caption("the amr: labels left, Arabic only, m / f")
            labelled(.command, Self.amr, ParadigmGridLabelling(personLabels: .left, language: .arabic, genderMark: .text))
        }
    }

    private var gridOff: some View {
        Group {
            caption("no person labels, gender as a stripe on the right edge")
            labelled(.fullChart, Self.mudari, ParadigmGridLabelling(personLabels: .off, language: .arabicOverEnglish, genderMark: .stripe))
            caption("the amr: labels right, nothing shows gender")
            labelled(.command, Self.amr, ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .none))
            caption("the amr: no person labels, m / f alone on the right")
            labelled(.command, Self.amr, ParadigmGridLabelling(personLabels: .off, language: .arabicOverEnglish, genderMark: .text))
        }
    }

    private var gridCommand: some View {
        Group {
            caption("قول, Form I, amr, met at أَنْتَ: the second-person label over both rows, with m and f")
            labelled(.command, Self.amr, ParadigmGridSamples.standardLabelling)
            caption("the same with its last word taken out, to show a cell with no word (made up)")
            labelled(.command, Array(Self.amr.dropLast())
                + [ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, mark: .plain)], ParadigmGridSamples.standardLabelling)
            caption("labels left, gender as a stripe on the left edge")
            labelled(.command, Self.amr, ParadigmGridLabelling(personLabels: .left, language: .arabicOverEnglish, genderMark: .stripe))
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
                citation: "قَالَ يَقُولُ", chartLabel: "Form I · amr", note: nil,
                layout: .command, cells: Self.amr, columnHeads: ParadigmGridSamples.columnHeads,
                rowHeads: ParadigmGridSamples.rowHeads, labelling: ParadigmGridSamples.standardLabelling,
                backLabel: "Back to the question"
            ) {}
        }
        .frame(height: 690)
    }

    /// نصر, Form I, muḍāriʿ, maʿrūf, marfūʿ, from the corpus.
    private static let mudari: [ParadigmGridCell] = [
        ("هُوَ", "يَنْصُرُ"), ("هُمَا", "يَنْصُرَانِ"), ("هُمْ", "يَنْصُرُونَ"),
        ("هِيَ", "تَنْصُرُ"), ("هُمَا", "تَنْصُرَانِ"), ("هُنَّ", "يَنْصُرْنَ"),
        ("أَنْتَ", "تَنْصُرُ"), ("أَنْتُمَا", "تَنْصُرَانِ"), ("أَنْتُمْ", "تَنْصُرُونَ"),
        ("أَنْتِ", "تَنْصُرِينَ"), ("أَنْتُمَا", "تَنْصُرَانِ"), ("أَنْتُنَّ", "تَنْصُرْنَ"),
        ("أَنَا", "أَنْصُرُ"), ("نَحْنُ", "نَنْصُرُ"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: $0.1 == "تَنْصُرُ" ? .met : .plain) }

    /// قول, Form I, amr, from the corpus.
    private static let amr: [ParadigmGridCell] = [
        ("أَنْتَ", "قُلْ"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُمْ", "قُولُوا"),
        ("أَنْتِ", "قُولِي"), ("أَنْتُمَا", "قُولَا"), ("أَنْتُنَّ", "قُلْنَ"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, mark: $0.0 == "أَنْتَ" ? .met : .plain) }

    /// A note on what a sample shows. Some name Arabic words, so their runs are isolated.
    ///
    /// Used by: every page, above each sample.
    private func caption(_ text: String) -> some View {
        RunningText(text, style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.inkMuted)
            .foregroundStyle(Midad.inkMuted)
    }
}
