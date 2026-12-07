// The Tense row's report, docs/tips/tense.md: which tip each word of the lexicon gets for each tense it can be mistaken for.

import SarfCore
@testable import SarfQuiz

// CHOICE: read on a card holding every chart, the widest pool, so the report counts
// every word two tenses spell, and each other word is listed once under each of the
// two grids its tense is in.
/// The Tense row's report. Each word is read as on a card holding every chart. A
/// word two tenses spell lands on one cell; any other word lands on a cell of
/// each grid that pairs its tense with another.
///
///     تَعَلَّمُوا   →   tenseMadiAndAmrAlikeInFormVOrVI, in cell "two tenses: māḍī and amr · Form V"
///     نَصَرَ       →   cells "māḍī and muḍāriʿ mixed up · Form I", "māḍī and amr mixed up · Form I"
///
/// Used by: TenseTipGridTests.
enum TenseTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .tenseMadiAndAmrAlike, .tenseMadiAndAmrAlikeInFormVOrVI, .tenseMadiAndMudariAlike, .tensePrefixInFront, .tenseFormIVHamza, .tenseFormVOrVITa,
        .tenseHamzatAlWasl, .tenseAmrKeepsMajzumVowels, .tenseFormVOrVIEnding, .tensePrefixKeptInJazm,
        .tenseFormIVAmr, .tenseFormVOrVIAmr,
    ]

    /// The three grids, by the two tenses each pairs and the name the report gives its cells.
    static let grids: [(tenses: Set<Tense>, name: String, grid: [VerbForm: TipCell])] = [
        ([.madi, .mudari], "māḍī and muḍāriʿ mixed up", TenseTips.madiAndMudariMixedUp),
        ([.madi, .amr], "māḍī and amr mixed up", TenseTips.madiAndAmrMixedUp),
        ([.mudari, .amr], "muḍāriʿ and amr mixed up", TenseTips.mudariAndAmrMixedUp),
    ]

    /// The two grids for a word two tenses spell, by the two tenses and the name the report gives their cells.
    static let alikeGrids: [(tenses: Set<Tense>, name: String, grid: [VerbForm: TipCell])] = [
        ([.madi, .amr], "two tenses: māḍī and amr", TenseTips.madiAndAmrAlike),
        ([.madi, .mudari], "two tenses: māḍī and muḍāriʿ", TenseTips.madiAndMudariAlike),
    ]

    /// The whole report.
    ///
    /// Used by: TenseTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: words)
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Tense tips",
            about: [
                "The tip each word of the lexicon gets when its Tense row is missed, read from the grids in",
                "`Tips/Tables/TenseTips*.swift` and the engine. A word another tense also spells reads the grid for",
                "its two tenses, keyed on its form. Every other word is counted once under each grid that pairs its tense with another,",
                "keyed on its form, so a tip's word count counts a word once for each grid it lands in. Written by",
                "`TenseTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter TenseTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Every cell each word lands on, in the words' order.
    ///
    /// Used by: text(of:); TenseTipGridTests.
    static func landings(of words: [ChartWord]) -> [TipLanding] {
        // Every tense of one root and form that writes the word: the tenses a card would mark right.
        var tenses: [String: Set<Tense>] = [:]
        for word in words { tenses["\(word.root.key) \(word.form) \(word.spelling)", default: []].insert(word.shape.tense) }
        return words.flatMap { word in
            landings(of: word, spelledIn: tenses["\(word.root.key) \(word.form) \(word.spelling)"] ?? [])
        }
    }

    /// The cells one word lands on, mirroring TenseTips.cell(for:). `readingTenses` is
    /// every tense of its root and form that writes it, its own too.
    private static func landings(of word: ChartWord, spelledIn readingTenses: Set<Tense>) -> [TipLanding] {
        let shown = "\(name(of: word)): \(word.spelling)"
        if readingTenses.count > 1 {
            // No word the engine writes is a muḍāriʿ and an amr alike, so that pair has no grid.
            guard let (_, gridName, grid) = alikeGrids.first(where: { $0.tenses == readingTenses }) else {
                let names = Tense.allCases.filter(readingTenses.contains).map(\.term.english).joined(separator: " and ")
                return [TipLanding(word: word, cellName: "two tenses: \(names)", tip: nil, shown: shown)]
            }
            let cellName = "\(gridName) · Form \(word.form.rawValue.uppercased())"
            guard let cell = grid[word.form] else {
                return [TipLanding(word: word, cellName: "not written: \(cellName)", tip: nil, shown: shown)]
            }
            return [TipLanding(word: word, cellName: cellName, tip: cell.tip(for: word.slot), shown: shown)]
        }
        return grids.filter { $0.tenses.contains(word.shape.tense) }.map { _, gridName, grid in
            let cellName = "\(gridName) · Form \(word.form.rawValue.uppercased())"
            guard let cell = grid[word.form] else {
                return TipLanding(word: word, cellName: "not written: \(cellName)", tip: nil, shown: shown)
            }
            return TipLanding(word: word, cellName: cellName, tip: cell.tip(for: word.slot), shown: shown)
        }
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

    /// Every grid cell that gives no tip, named as the landings name them.
    private static func noneCellNames() -> [String] {
        (alikeGrids + grids).flatMap { _, gridName, grid in
            VerbForm.allCases.filter { grid[$0] == .noTip }.map { "\(gridName) · Form \($0.rawValue.uppercased())" }
        }
    }
}
