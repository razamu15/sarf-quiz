// The Which form it is from row's report, docs/tips/derived-form.md: which tip each noun gets when its form is missed.

import SarfCore
@testable import SarfQuiz

/// The Which form it is from row's report. Each noun is read once: every wrong
/// form lands on the cell for the form it was in.
///
///     مُسْتَخْرِج, Form IV said   →   derivedFormXParticiple, in cell "ism fāʿil · Form X · salim"
///
/// Used by: DerivedFormTipGridTests.
enum DerivedFormTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .derivedFormIParticiple, .derivedFormIIParticiple, .derivedFormIIIParticiple, .derivedFormIVParticiple,
        .derivedFormVParticiple, .derivedFormVIParticiple, .derivedFormVIIParticiple, .derivedFormVIIIParticiple,
        .derivedFormXParticiple,
        .derivedFormIMasdar, .derivedFormIIMasdar, .derivedFormIIIMasdar, .derivedFormIVMasdar, .derivedFormVMasdar,
        .derivedFormVIMasdar, .derivedFormVIIMasdar, .derivedFormVIIIMasdar, .derivedFormXMasdar,
    ]

    /// The whole report.
    ///
    /// Used by: DerivedFormTipGridTests.
    static func text(of words: [DerivedNounWord]) -> String {
        let landings = landings(of: words)
        let reached = Set(landings.map(\.cellName))
        return DerivedNounTipReport.text(
            title: "Which form it is from: tips",
            about: [
                "The tip each derived noun of the lexicon gets when its form is missed, read from the grids in",
                "`Tips/Tables/DerivedFormTips*.swift` and the engine. Every wrong form lands on the cell for the",
                "form the noun was in. The Pick the derivative row reads the same grids when the same type from",
                "another form is picked. Written by `DerivedFormTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter DerivedFormTip`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// The cell each noun lands on, in the nouns' order.
    ///
    /// Used by: text(of:); DerivedFormTipGridTests.
    static func landings(of words: [DerivedNounWord]) -> [DerivedNounTipLanding] {
        words.map { word in
            let name = cellName(word.type, word.form, word.root.verbType)
            let cell = DerivedFormTips.cell(on: word.wordSpec)
            return DerivedNounTipLanding(word: word, cellName: cell == nil ? "not written: \(name)" : name,
                                         tip: cell?.tip(for: nil))
        }
    }

    /// "ism fāʿil · Form X · salim".
    private static func cellName(_ type: DerivedNounType, _ form: VerbForm, _ verbType: VerbType) -> String {
        "\(type.term.english) · \(form.name) · \(verbType.rawValue)"
    }

    /// Every cell of the three grids that gives no tip, named as cellName names it.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for (type, grid) in [(DerivedNounType.ismFail, DerivedFormTips.formOfIsmFail),
                             (.ismMaful, DerivedFormTips.formOfIsmMaful), (.masdar, DerivedFormTips.formOfMasdar)] {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases where grid[form]?[verbType] == TipCell.noTip {
                    names.append(cellName(type, form, verbType))
                }
            }
        }
        return names
    }
}
