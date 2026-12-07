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
        case sheetTips = "quiz-sheet-tips"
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
            case .sheet: "Quiz · answer sheet"
            case .sheetTyped: "Quiz · a typed miss"
            case .sheetRight: "Quiz · right, and diffs"
            case .sheetTips: "Quiz · a sheet's tips"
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
            case .sheet: sheet
            case .sheetTyped: sheetTyped
            case .sheetRight: sheetRight
            case .sheetTips: sheetTips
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
            PromptFact("Doer", english: "he", arabic: "هُوَ"),
        ]
    )
    /// A past word has no iʿrāb, so no Iʿrāb row.
    private static let specPast = PromptCardContent.spec(
        radicals: ["ك", "ت", "ب"], gloss: "“to write”", factsLabel: "Write the word that is all of these",
        facts: [
            PromptFact("Form", english: "I", arabic: nil),
            PromptFact("Tense", english: "past", arabic: "مَاضٍ"),
            PromptFact("Voice", english: "majhūl", arabic: "مَجْهُول"),
            PromptFact("Doer", english: "you two (f)", arabic: "أَنْتُمَا"),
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
            caption("a parse card with two rows missed, short: the verdict, the line that opens it, Quit and Continue")
            parseMissSheet(.short(open: AnswerSheetButton("Show the explanation") {}))
            caption("the same, tall: two readings, the facts, and a tip under each missed row's name")
            parseMissSheet(Self.tall)
        }
    }

    /// تَنْصُرُ with the Tense and doer rows missed, at the height given.
    ///
    /// Used by: the sheet page, short and tall.
    private func parseMissSheet(_ height: AnswerSheetHeight) -> some View {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Three rows right · "), .axisName("Tense"), .plain(" and "),
                          .axisName("Who the doer can be"), .plain(" missed.")],
            openLine: "Drag up to see why",
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            facts: AnswerSheetFacts(
                word: "تَنْصُرُ", source: "from نَصَرَ يَنْصُرُ · Form I",
                line: [
                    AnswerSheetFact(arabic: "مُضَارِع", english: "present"),
                    AnswerSheetFact(arabic: "مَعْرُوف", english: "maʿrūf"),
                    AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ"),
                    AnswerSheetFact(arabic: "هِيَ", english: "she"),
                ],
                notes: [
                    "It follows نَصَرَ يَنْصُرُ, fatḥa / ḍamma.",
                    "One written form, several readings: who the doer can be.",
                ]),
            tips: [
                AnswerSheetTip(rowName: "Tense", line: TipLine(
                    rule: "In Forms I, II and III, one of أ ن ي ت in front of the root means a muḍāriʿ. "
                        + "A māḍī puts nothing there.",
                    arabicExample: ["نَصَرَ", "يَنْصُرُ"])),
                AnswerSheetTip(rowName: "Who the doer can be", line: TipLine(
                    rule: "In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. "
                        + "Both are right.",
                    arabicExample: ["تَكْتُبُ"])),
            ],
            continueButton: AnswerSheetButton("Continue") {},
            quitButton: AnswerSheetButton("Quit") {},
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
                facts: AnswerSheetFacts(
                    word: "يَظْهَرُ", source: "from ظَهَرَ يَظْهَرُ · Form I",
                    line: [AnswerSheetFact(arabic: nil, english: "to appear")],
                    notes: []),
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
                facts: AnswerSheetFacts(
                    word: "مُسْتَمِدّ", source: "from اِسْتَمَدَّ يَسْتَمِدُّ · Form X",
                    line: [AnswerSheetFact(arabic: "اسْم فَاعِل", english: "doer noun")],
                    notes: []),
                tips: [],
                continueButton: AnswerSheetButton("Continue") {},
                height: .short(open: AnswerSheetButton("Show the explanation") {}),
                room: AnswerSheetRoom(short: 400, tall: nil)
            )
            caption("diff: three ḥarakāt wrong, each letter marked")
            AnswerDiff(typed: "يُنْصِرُ", typedLabel: "You wrote", expected: "يَنْصُرَ", expectedLabel: "Correct",
                       marking: [0, 2, 3], note: "It diverges at letter 1.")
            caption("diff: the typed word stops short, so only the right one is marked")
            AnswerDiff(typed: "نَصَرَ", typedLabel: "You wrote", expected: "نَصَرَتْ", expectedLabel: "Correct",
                       marking: [3], note: "It diverges at letter 4.")
        }
    }

    /// The sheet's details for يَكْتُبَانِ read as يَكْتُبُ with four rows missed: Arabic
    /// inside the rules, a pair with a particle, and the facts' frame with no rule after it.
    private var sheetTips: some View {
        Group {
            caption("four tips: Arabic in the rules, pairs read right to left, لَنْ kept with its verb")
            AnswerSheetDetails(
                diff: nil,
                facts: AnswerSheetFacts(
                    word: "يَكْتُبَانِ", source: "from كَتَبَ يَكْتُبُ · Form I",
                    line: [
                        AnswerSheetFact(arabic: "مُضَارِع", english: "present"),
                        AnswerSheetFact(arabic: "مَعْرُوف", english: "maʿrūf"),
                        AnswerSheetFact(arabic: "مَرْفُوع", english: "marfūʿ"),
                        AnswerSheetFact(arabic: "هُمَا", english: "they two (m)"),
                    ],
                    notes: []),
                tips: [
                    AnswerSheetTip(rowName: "Gender", line: TipLine(
                        rule: "The prefix يـ is masculine, unless the word ends in ـْنَ for هُنَّ.",
                        arabicExample: ["يَكْتُبُونَ", "يَكْتُبْنَ"])),
                    AnswerSheetTip(rowName: "Person", line: TipLine(
                        rule: "The prefix يـ is 3rd person, and so is تـ in هِيَ and هُمَا (f).",
                        arabicExample: ["يَكْتُبُ", "تَكْتُبُ"])),
                    AnswerSheetTip(rowName: "Number", line: TipLine(
                        rule: "The ending ـَانِ, or ـَا once the nūn drops, is dual.",
                        arabicExample: ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"])),
                    AnswerSheetTip(rowName: "Voice", line: TipLine(
                        rule: "In Forms II, III and IV the prefix has a ḍamma in both voices. Look before the "
                            + "last letter: kasra is maʿrūf, fatḥa is majhūl.",
                        arabicExample: ["يُكْتِبُ", "يُكْتَبُ"])),
                ])
        }
    }

    private static let diffOneHarakaOff = AnswerDiff(
        typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
        marking: [3], note: "It diverges at letter 4."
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
                + [ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, isHit: false)], ParadigmGridSamples.standardLabelling)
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
                citation: "قَالَ يَقُولُ", chartLabel: "Form I · amr",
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
