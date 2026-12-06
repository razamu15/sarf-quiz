// Every derived noun the engine makes for the lexicon, for the derived-noun rows' cell checks and reports.

import SarfCore
@testable import SarfQuiz

/// One derived noun of one root in one form, and how the engine writes it.
///
///     خرج · Form X · ism fāʿil   →   مُسْتَخْرِج
///
/// Used by: DerivedKindTipGridTests, DerivedKindTipReport, DerivedFormTipGridTests,
/// DerivedFormTipReport, DerivedNounTipReport.
struct DerivedNounWord {
    let root: Root
    let form: VerbForm
    let type: DerivedNounType
    let spelling: String

    /// The noun as the quiz names it.
    var wordSpec: WordSpec { WordSpec(root: root, form: form, position: .derivedNoun(type: type)) }

    /// "خرج · Form X · ism fāʿil: مُسْتَخْرِج".
    var shown: String { "\(root.key) · \(form.name) · \(type.term.english): \(spelling)" }

    /// Every noun of every root's recorded forms, in lexicon order. A noun the
    /// engine does not make is skipped: Form IX's, lafīf's, and an ism mafʿūl
    /// a verb has none of.
    ///
    /// Used by: the derived-noun rows' grid tests and reports.
    static func everyOne(in lexicon: LexiconService, using conjugation: ConjugationService) -> [DerivedNounWord] {
        var words: [DerivedNounWord] = []
        for root in lexicon.roots {
            for form in root.recordedForms {
                for type in DerivedNounType.allCases {
                    guard let spelling = conjugation.derivedNoun(root, form: form, type: type) else { continue }
                    words.append(DerivedNounWord(root: root, form: form, type: type, spelling: spelling))
                }
            }
        }
        return words
    }
}

/// Where one derived noun lands in a row's lookup, with the tip it gets.
///
///     مُسْتَخْرِج, Form IV said   →   cell "ism fāʿil · Form X · salim", tip derivedFormXParticiple
///
/// Used by: DerivedNounTipReport, DerivedKindTipReport, DerivedFormTipReport.
struct DerivedNounTipLanding {
    let word: DerivedNounWord
    /// The cell the noun reads, named for a person. Nouns of one cell share it.
    let cellName: String
    /// The tip the cell gives this noun. Nil for none.
    let tip: Tip?
}

/// The page a derived-noun row's report is laid out on: each tip with its
/// sentence, example, noun count and three sample nouns; then each none cell
/// with its noun count and a sample; then the none cells no noun reaches.
///
/// Used by: DerivedKindTipReport, DerivedFormTipReport.
enum DerivedNounTipReport {
    static func text(title: String, about: [String], tips: [Tip], landings: [DerivedNounTipLanding],
                     noneCellsNoWordReaches: [String]) -> String {
        var lines = ["# \(title)", ""] + about + [""]
        lines += ["## Tips", ""]
        var byTip: [String: [DerivedNounTipLanding]] = [:]
        for landing in landings { if let tip = landing.tip { byTip[tip.id, default: []].append(landing) } }
        for tip in tips {
            let landed = byTip[tip.id] ?? []
            lines += ["### \(tip.id)", "", "> \(tip.english)", "", "Example: \(tip.arabicExample ?? "none")", "",
                      "Nouns: \(landed.count)", ""]
            lines += samples(of: landed).map { "- \($0.cellName) · \($0.word.root.key): \($0.word.spelling)" }
            lines.append("")
        }
        lines += ["## Cells written as none", "", "| Cell | Nouns | Sample |", "|---|---|---|"]
        var noneByCell: [String: [DerivedNounTipLanding]] = [:]
        var noneOrder: [String] = []
        for landing in landings where landing.tip == nil {
            if noneByCell[landing.cellName] == nil { noneOrder.append(landing.cellName) }
            noneByCell[landing.cellName, default: []].append(landing)
        }
        for cellName in noneOrder {
            let landed = noneByCell[cellName] ?? []
            lines.append("| \(cellName) | \(landed.count) | \(landed[0].word.shown) |")
        }
        lines.append("")
        lines += ["## Cells written as none that no noun reaches", ""]
        lines += noneCellsNoWordReaches.map { "- \($0)" }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    /// Up to three nouns, each from a different cell where the tip has them,
    /// then from different roots, so the sample shows how far the tip reaches.
    private static func samples(of landings: [DerivedNounTipLanding]) -> [DerivedNounTipLanding] {
        var picked: [DerivedNounTipLanding] = []
        var cells: Set<String> = []
        for landing in landings where picked.count < 3 {
            if cells.insert(landing.cellName).inserted { picked.append(landing) }
        }
        for landing in landings where picked.count < 3 && !picked.contains(where: { $0.word.root.key == landing.word.root.key }) {
            picked.append(landing)
        }
        return picked
    }
}
