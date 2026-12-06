// The Which derivative it is row's report, docs/tips/derived-kind.md: which tip each noun gets when its type is missed.

import SarfCore
@testable import SarfQuiz

/// The Which derivative it is row's report. Each noun is read once for every
/// other noun type it can be mistaken for: one its verb spells another way.
///
///     مُكْرَم, ism fāʿil said   →   derivedKindKasraOrFatha, in cell "participles mixed up · Form IV · salim"
///
/// Used by: DerivedKindTipGridTests.
enum DerivedKindTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .derivedKindFormIParticiples, .derivedKindKasraOrFatha, .derivedKindHollowYaOrAlif,
        .derivedKindFormIMasdar, .derivedKindFormIIIMasdar, .derivedKindParticiplesOpenWithMu,
    ]

    /// The whole report.
    ///
    /// Used by: DerivedKindTipGridTests.
    static func text(of words: [DerivedNounWord]) -> String {
        let landings = landings(of: words)
        let reached = Set(landings.map(\.cellName))
        return DerivedNounTipReport.text(
            title: "Which derivative it is: tips",
            about: [
                "The tip each derived noun of the lexicon gets when its type is missed, read from the grids in",
                "`Tips/Tables/DerivedKindTips*.swift` and the engine. A noun counts once for every other type its",
                "verb spells another way. The Pick the derivative row reads the same grids when another noun of",
                "the same verb is picked. Written by `DerivedKindTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter DerivedKindTip`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Every type each noun can be mistaken for, with the cell it lands on.
    ///
    /// Used by: text(of:); DerivedKindTipGridTests.
    static func landings(of words: [DerivedNounWord]) -> [DerivedNounTipLanding] {
        // Every noun of one root and form, by type: the spellings a card's options stand for.
        var spellings: [String: [DerivedNounType: String]] = [:]
        for word in words { spellings["\(word.root.key) \(word.form)", default: [:]][word.type] = word.spelling }
        var landings: [DerivedNounTipLanding] = []
        for word in words {
            let ofVerb = spellings["\(word.root.key) \(word.form)"] ?? [:]
            // A type its verb spells the same way is right too: مُمَاسّ is both participles.
            for said in DerivedNounType.allCases where said != word.type && ofVerb[said] != word.spelling {
                let cell = DerivedKindTips.mixedUpCell(said, word.type, on: word.wordSpec)
                let name = cellName(said, word.type, word.form, word.root.verbType)
                landings.append(DerivedNounTipLanding(word: word, cellName: cell == nil ? "not written: \(name)" : name,
                                                      tip: cell?.tip(for: nil)))
            }
        }
        return landings
    }

    /// "participles mixed up · Form IV · salim".
    private static func cellName(_ one: DerivedNounType, _ other: DerivedNounType, _ form: VerbForm,
                                 _ verbType: VerbType) -> String {
        let grid = one == .masdar || other == .masdar ? "maṣdar and a participle mixed up" : "participles mixed up"
        return "\(grid) · \(form.name) · \(verbType.rawValue)"
    }

    /// Every cell of both grids that gives no tip, named as cellName names it.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for (one, grid) in [(DerivedNounType.ismMaful, DerivedKindTips.participlesMixedUp),
                            (.masdar, DerivedKindTips.masdarAndParticipleMixedUp)] {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases where grid[form]?[verbType] == TipCell.noTip {
                    names.append(cellName(one, .ismFail, form, verbType))
                }
            }
        }
        return names
    }
}
