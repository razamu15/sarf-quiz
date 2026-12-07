// The Voice row's report, docs/tips/voice.md: which tip each word of the lexicon gets when its voice is missed.

import SarfCore
@testable import SarfQuiz

// CHOICE: read on a card holding every chart, the widest pool, so the report counts
// every word a two-tense tip can reach.
/// The Voice row's report. Each word is read as on a card holding every chart,
/// so a word another tense also spells counts as two tenses.
///
///     قِيلَ   →   voiceHollowFirstVowel, in cell "māḍī · Form I · ajwaf_waw · 3ms"
///
/// Used by: TipGridTests.
enum VoiceTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .voiceTwoTenses, .voiceWrittenTheSame, .voiceBeforeTheLastLetter, .voicePrefixDamma,
        .voiceHollowFirstVowel, .voiceDoubledDamma, .voiceDammaThenKasra,
    ]

    /// The whole report.
    ///
    /// Used by: TipGridTests.
    static func text(of words: [ChartWord], using conjugation: ConjugationService) -> String {
        let landings = landings(of: words, using: conjugation)
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Voice tips",
            about: [
                "The tip each word of the lexicon gets when its Voice row is missed, read from the grids in",
                "`Tips/Tables/VoiceTips*.swift` and the engine. A word another tense also spells gets the two-tense",
                "tip, and a word both voices spell gets the written-the-same tip; every other word reads its cell of",
                "the grid for its tense. Samples show the cell's maʿrūf · majhūl. Written by `TipGridTests`; rewrite it",
                "with `AWZAN_WRITE_TIPS=1 swift test --filter TipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// The tip each word gets with its voice missed, in the words' order.
    ///
    /// Used by: text(of:using:); TipGridTests.
    static func landings(of words: [ChartWord], using conjugation: ConjugationService) -> [TipLanding] {
        // Every word of one root and form, by spelling: the readings a card would find.
        var readings: [String: [String: [ChartWord]]] = [:]
        for word in words { readings["\(word.root.key) \(word.form)", default: [:]][word.spelling, default: []].append(word) }
        return words.map { word in
            landing(of: word, spelledAlsoBy: readings["\(word.root.key) \(word.form)"]?[word.spelling] ?? [],
                    using: conjugation)
        }
    }

    /// The tip one word gets with its voice missed, mirroring VoiceTips.cell(for:).
    /// `sameSpelling` is every cell of its root and form that writes it, itself too.
    private static func landing(of word: ChartWord, spelledAlsoBy sameSpelling: [ChartWord],
                                using conjugation: ConjugationService) -> TipLanding {
        let otherTenses = sameSpelling.filter { $0.shape.tense != word.shape.tense }
        let sameCell = sameSpelling.filter { $0.shape.tense == word.shape.tense && $0.shape.mood == word.shape.mood
            && $0.slot == word.slot }
        let voices = Set((sameCell + otherTenses).map(\.shape.voice))
        if voices.count > 1 && !otherTenses.isEmpty {
            let also = otherTenses.map { "\(place($0.shape)) · \($0.slot.rawValue)" }.joined(separator: ", ")
            return TipLanding(word: word, cellName: "two tenses", tip: .voiceTwoTenses,
                              shown: "\(name(of: word)): \(word.spelling), also \(also)")
        }
        if voices.count > 1 {
            return TipLanding(word: word, cellName: "written the same", tip: .voiceWrittenTheSame,
                              shown: "\(name(of: word)): \(word.spelling)")
        }
        let shown = "\(name(of: word)): \(bothVoices(of: word, using: conjugation))"
        // The amr has one voice, so its words share one cell.
        guard word.shape.tense != .amr else { return TipLanding(word: word, cellName: "amr: one voice", tip: nil, shown: shown) }
        guard let cell = VoiceTips.mixedUpCell(on: word.wordSpec) else {
            return TipLanding(word: word, cellName: "not written: \(name(of: word))", tip: nil, shown: shown)
        }
        let cellName = gridCellName(word.shape.tense, word.form, word.root.verbType, cell, word.slot)
        return TipLanding(word: word, cellName: cellName, tip: cell.tip(for: word.slot), shown: shown)
    }

    /// The cell's two words, maʿrūf first: "كَتَبَ · كُتِبَ".
    private static func bothVoices(of word: ChartWord, using conjugation: ConjugationService) -> String {
        Voice.allCases.map { voice in
            guard let shape = ChartShape(tense: word.shape.tense, voice: voice, mood: word.shape.mood) else { return "none" }
            return word.spelling(in: shape, using: conjugation) ?? "none"
        }.joined(separator: " · ")
    }

    /// "كتب · Form IV · muḍāriʿ majhūl manṣūb · 1s".
    private static func name(of word: ChartWord) -> String {
        "\(word.root.key) · Form \(word.form.rawValue.uppercased()) · \(place(word.shape)) · \(word.slot.rawValue)"
    }

    /// "muḍāriʿ majhūl manṣūb"; the amr has no voice to name.
    private static func place(_ shape: ChartShape) -> String {
        guard shape.tense != .amr else { return shape.tense.term.english }
        let mood = shape.mood.map { " \($0.term.english)" } ?? ""
        return "\(shape.tense.term.english) \(shape.voice.term.english)\(mood)"
    }

    /// A grid cell's name, with the pronoun only when the cell is split by it:
    /// "māḍī · Form I · ajwaf_waw · 3ms", "muḍāriʿ · Form IV · salim".
    private static func gridCellName(_ tense: Tense, _ form: VerbForm, _ verbType: VerbType,
                                     _ cell: TipCell, _ slot: PronounSlot) -> String {
        let name = "\(tense.term.english) · Form \(form.rawValue.uppercased()) · \(verbType.rawValue)"
        guard case .byPronoun = cell else { return name }
        return "\(name) · \(slot.rawValue)"
    }

    /// Every cell of both grids that gives no tip, named as gridCellName names it.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for (tense, grid) in [(Tense.madi, VoiceTips.mixedUpInMadi), (.mudari, VoiceTips.mixedUpInMudari)] {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases {
                    // A hole is the cell check's to report.
                    guard let cell = grid[form]?[verbType] else { continue }
                    let slots: [PronounSlot] = switch cell {
                    case .tip:       []
                    // An unsplit cell's name leaves the pronoun out, so any one names it.
                    case .noTip:     [.p3ms]
                    case .byPronoun: PronounSlot.allCases.filter { cell.tip(for: $0) == nil }
                    }
                    names += slots.map { gridCellName(tense, form, verbType, cell, $0) }
                }
            }
        }
        return names
    }
}
