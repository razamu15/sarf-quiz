// The Iʿrāb row's report, docs/tips/irab.md: which tip each word of the lexicon gets for each way its iʿrāb can be missed.

import SarfCore
@testable import SarfQuiz

// CHOICE: read on a card holding every chart, the widest pool, so the report counts
// every word a two-tense tip can reach, and each word is listed once under every grid
// whose two states its ending tells apart.
/// The Iʿrāb row's report. Each word is read as on a card holding every chart.
/// A mabnī word lands on one cell; a muḍāriʿ that takes iʿrāb lands on a cell of
/// each grid it can reach.
///
///     يَكْتُبُ   →   mabnī said for a state · 3ms · salim, marfūʿ and manṣūb mixed up · 3ms · salim,
///                  marfūʿ and majzūm mixed up · 3ms · salim
///
/// Used by: IrabTipGridTests.
enum IrabTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .irabTwoTenses, .irabMarfuAndMabniAlike, .irabMarfuAndDroppedNunAlike, .irabPastAndCommandMabni, .irabNunAlNiswaMabni, .irabMudariTakesIrab,
        .irabDammaOrFatha, .irabDammaOrSukun, .irabFathaOrSukun, .irabNunKeptOrDropped, .irabNunDroppedInBoth,
        .irabNaqisJazmDrops, .irabNaqisFatha, .irabNaqisAlif, .irabDoubledJazm,
    ]

    /// Which words of a muḍāriʿ that takes iʿrāb a grid is reached by.
    enum Reach {
        /// Every word: mabnī can be said for any of them.
        case everyWord
        /// A word that is one of the two states and not the other.
        case wordTellsApart(IrabState, IrabState)
        /// A word that is more than one state.
        case wordIsSeveralStates
    }

    /// The grids for a muḍāriʿ that takes iʿrāb, by the name the report gives
    /// their cells, with the words each is reached by.
    ///
    /// Used by: landings(of:using:), noneCellNames(); IrabTipGridTests, for the cell check.
    static let murabGrids: [(name: String, reach: Reach, grid: [PronounSlot: [VerbType: TipCell]])] = [
        ("mabnī said for a state", .everyWord, IrabTips.mabniSaidForAState),
        ("marfūʿ and manṣūb mixed up", .wordTellsApart(.raf, .nasb), IrabTips.marfuAndMansubMixedUp),
        ("marfūʿ and majzūm mixed up", .wordTellsApart(.raf, .jazm), IrabTips.marfuAndMajzumMixedUp),
        ("manṣūb and majzūm mixed up", .wordTellsApart(.nasb, .jazm), IrabTips.mansubAndMajzumMixedUp),
        ("several right on one ending", .wordIsSeveralStates, IrabTips.severalRightOnOneEnding),
    ]

    /// The name the report gives the nūn al-niswa grid's cells.
    static let nunAlNiswaGridName = "nūn al-niswa answered as a state"

    /// The whole report.
    ///
    /// Used by: IrabTipGridTests.
    static func text(of words: [ChartWord], using conjugation: ConjugationService) -> String {
        let landings = landings(of: words, using: conjugation)
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Iʿrāb tips",
            about: [
                "The tip each word of the lexicon gets when its Iʿrāb row is missed, read from the grids in",
                "`Tips/Tables/IrabTips*.swift` and the engine. A word another tense also spells gets the two-tense",
                "tip. A muḍāriʿ whose letters are a marfūʿ pronoun and هُنَّ or أَنْتُنَّ alike gets the tip that says so,",
                "and so does one whose letters are the marfūʿ هِيَ and أَنْتَ and أَنْتِ without its nūn.",
                "A māḍī or amr answered as a state gets one tip, and a muḍāriʿ of هُنَّ or أَنْتُنَّ reads its",
                "grid. A muḍāriʿ that takes iʿrāb is counted once under mabnī said for it, once under each pair of",
                "states its ending tells apart, and once under several right where it is more than one state, so",
                "a tip's word count counts a word once for each grid it lands in. Samples show the muḍāriʿ's",
                "marfūʿ · manṣūb · majzūm. Written by `IrabTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter IrabTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Every cell each word lands on, in the words' order.
    ///
    /// Used by: text(of:using:); IrabTipGridTests.
    static func landings(of words: [ChartWord], using conjugation: ConjugationService) -> [TipLanding] {
        // Every word of one root and form, by spelling: the readings a card would find.
        var readings: [String: [String: [ChartWord]]] = [:]
        for word in words { readings["\(word.root.key) \(word.form)", default: [:]][word.spelling, default: []].append(word) }
        return words.flatMap { word in
            landings(of: word, spelledAlsoBy: readings["\(word.root.key) \(word.form)"]?[word.spelling] ?? [],
                     using: conjugation)
        }
    }

    /// The māḍī and the amr take no iʿrāb, and nūn al-niswa fixes a muḍāriʿ's ending: يَنْصُرْنَ.
    ///
    /// Used by: landings(of:using:); IrabTipGridTests, to split the words between the grids.
    static func isMabni(_ word: ChartWord) -> Bool {
        switch word.shape.tense {
        case .madi, .amr: return true
        case .mudari:     return word.slot.mudariEndingClass == .mabni
        }
    }

    /// The cells one word lands on, mirroring IrabTips.cell(for:). `sameSpelling`
    /// is every cell of its root and form that writes it, itself too.
    private static func landings(of word: ChartWord, spelledAlsoBy sameSpelling: [ChartWord],
                                 using conjugation: ConjugationService) -> [TipLanding] {
        let otherTenses = sameSpelling.filter { $0.shape.tense != word.shape.tense }
        let states = Set(sameSpelling.map(state(of:)))
        if states.count > 1 && !otherTenses.isEmpty {
            let also = otherTenses.map { "\(place($0.shape)) · \($0.slot.rawValue)" }.joined(separator: ", ")
            return [TipLanding(word: word, cellName: "two tenses", tip: .irabTwoTenses,
                               shown: "\(name(of: word)): \(word.spelling), also \(also)")]
        }
        if states.contains(.mabni) && states.contains(.raf) {
            return [TipLanding(word: word, cellName: "marfūʿ and mabnī alike", tip: .irabMarfuAndMabniAlike,
                               shown: "\(name(of: word)): \(word.spelling)")]
        }
        // أَنْتِ shares its letters with a marfūʿ هِيَ: تَرْمِي.
        if sameSpelling.contains(where: { $0.slot == .p3fs }) && sameSpelling.contains(where: { $0.slot == .p2fs }) {
            return [TipLanding(word: word, cellName: "marfūʿ and أَنْتِ without its nūn alike",
                               tip: .irabMarfuAndDroppedNunAlike, shown: "\(name(of: word)): \(word.spelling)")]
        }
        if states.contains(.mabni) {
            let cell = IrabTips.mabniAnsweredAsAStateCell(on: word.wordSpec)
            let cellName = word.shape.tense == .mudari
                ? "\(nunAlNiswaGridName) · \(word.slot.rawValue) · \(word.root.verbType.rawValue)"
                : "māḍī and amr answered as a state"
            return [landing(of: word, in: cellName, cell, shown: "\(name(of: word)): \(word.spelling)")]
        }
        let shown = "\(name(of: word)): \(threeMoods(of: word, using: conjugation))"
        var landed: [TipLanding] = []
        for (gridName, reach, grid) in murabGrids {
            let reached = switch reach {
            case .everyWord:                          true
            case .wordTellsApart(let one, let other): states.contains(one) != states.contains(other)
            case .wordIsSeveralStates:                states.count > 1
            }
            guard reached else { continue }
            let cellName = "\(gridName) · \(word.slot.rawValue) · \(word.root.verbType.rawValue)"
            landed.append(landing(of: word, in: cellName, IrabTips.cell(in: grid, on: word.wordSpec), shown: shown))
        }
        return landed
    }

    /// A word's landing on a cell, or on a hole when the cell is not written.
    private static func landing(of word: ChartWord, in cellName: String, _ cell: TipCell?, shown: String) -> TipLanding {
        guard let cell else { return TipLanding(word: word, cellName: "not written: \(cellName)", tip: nil, shown: shown) }
        return TipLanding(word: word, cellName: cellName, tip: cell.tip(for: word.slot), shown: shown)
    }

    /// The state one reading names: mabnī, or its chart's mood.
    private static func state(of reading: ChartWord) -> IrabState {
        if isMabni(reading) { return .mabni }
        guard let mood = reading.shape.mood else { preconditionFailure("a muḍāriʿ chart always has a mood") }
        return IrabState(mood)
    }

    /// The muḍāriʿ's three moods, marfūʿ first: "يَكْتُبُ · يَكْتُبَ · يَكْتُبْ".
    private static func threeMoods(of word: ChartWord, using conjugation: ConjugationService) -> String {
        Mood.allCases.map { mood in
            guard let shape = ChartShape(tense: .mudari, voice: word.shape.voice, mood: mood) else { return "none" }
            return word.spelling(in: shape, using: conjugation) ?? "none"
        }.joined(separator: " · ")
    }

    /// "كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3ms".
    private static func name(of word: ChartWord) -> String {
        "\(word.root.key) · Form \(word.form.rawValue.uppercased()) · \(place(word.shape)) · \(word.slot.rawValue)"
    }

    /// "muḍāriʿ maʿrūf marfūʿ"; the amr has no voice to name.
    private static func place(_ shape: ChartShape) -> String {
        guard shape.tense != .amr else { return shape.tense.term.english }
        let mood = shape.mood.map { " \($0.term.english)" } ?? ""
        return "\(shape.tense.term.english) \(shape.voice.term.english)\(mood)"
    }

    /// Every grid cell that gives no tip, named as the landings name them.
    private static func noneCellNames() -> [String] {
        let grids = [(nunAlNiswaGridName, IrabTips.nunAlNiswaAnsweredAsAState)] + murabGrids.map { ($0.name, $0.grid) }
        var names: [String] = []
        for (gridName, grid) in grids {
            for slot in PronounSlot.allCases {
                guard let row = grid[slot] else { continue }
                for verbType in VerbType.allCases where row[verbType] == .noTip {
                    names.append("\(gridName) · \(slot.rawValue) · \(verbType.rawValue)")
                }
            }
        }
        return names
    }
}
