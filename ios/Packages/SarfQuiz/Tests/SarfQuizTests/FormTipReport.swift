// The Form row's report, docs/tips/form.md: which tip each word of the lexicon gets when its form is missed.

import SarfCore
@testable import SarfQuiz

// CHOICE: read on a card holding every form of the word's root, the widest pool, so
// the report counts every word that two forms spell.
/// The Form row's report. Each word is read as on a card holding every form its
/// root has, so a word another form also spells counts as several forms.
///
///     عَلَّمَ    →   formIIOrV, in cell "māḍī · Form II · salim"
///     يُكْتَبُ   →   formIOrIVInMudari, in cell "several forms: I, IV"
///
/// Used by: FormTipGridTests.
enum FormTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .formIAddsNothing, .formIHollow, .formDoubledShadda, .formIInAmr, .formIOrIVInMudari,
        .formIIOrV, .formIIOrVInMudari, .formIIIOrVI, .formIIIOrVIInMudari, .formIIIOrVIHollow,
        .formIIIOrVIHollowInMudari, .formIIIOrIVHamzaFirst, .formIVHamzaInFront, .formVII, .formVIIInMudari,
        .formVIII, .formVIIIAssimilated, .formX,
    ]

    /// The three grids, by the tense the report names their cells with.
    static let grids: [(tense: Tense, grid: [VerbForm: [VerbType: TipCell]])] = [
        (.madi, FormTips.wrongFormInMadi), (.mudari, FormTips.wrongFormInMudari), (.amr, FormTips.wrongFormInAmr),
    ]

    /// The whole report.
    ///
    /// Used by: FormTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: words)
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Form tips",
            about: [
                "The tip each word of the lexicon gets when its Form row is missed, read from the grids in",
                "`Tips/Tables/FormTips*.swift` and the engine. A word another form of its root also spells gets",
                "the tip for several forms; every other word reads its cell of the grid for its tense, by the form",
                "it was and its verb type. The tip is the same whichever form was said. Written by",
                "`FormTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter FormTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// The tip each word gets with its form missed, in the words' order.
    ///
    /// Used by: text(of:); FormTipGridTests.
    static func landings(of words: [ChartWord]) -> [TipLanding] {
        // Every form of one root that writes one chart cell alike: the forms a card would mark right.
        var forms: [String: [VerbForm]] = [:]
        for word in words { forms[sameCellKey(of: word), default: []].append(word.form) }
        return words.map { word in landing(of: word, spelledBy: forms[sameCellKey(of: word)] ?? []) }
    }

    /// The root, chart, pronoun and spelling of a word, which the forms that spell it share.
    private static func sameCellKey(of word: ChartWord) -> String {
        "\(word.root.key) \(place(word.shape)) \(word.slot.rawValue) \(word.spelling)"
    }

    /// The tip one word gets with its form missed, mirroring FormTips.cell(for:).
    /// `forms` is every form of its root that writes it, its own too.
    private static func landing(of word: ChartWord, spelledBy forms: [VerbForm]) -> TipLanding {
        let shown = "\(name(of: word)): \(word.spelling)"
        if forms.count > 1 {
            let names = forms.map { $0.rawValue.uppercased() }.joined(separator: ", ")
            let tip: Tip? = forms.contains(.i) && forms.contains(.iv) ? .formIOrIVInMudari : nil
            return TipLanding(word: word, cellName: "several forms: \(names)", tip: tip, shown: shown)
        }
        guard let cell = FormTips.wrongFormCell(on: word.wordSpec) else {
            return TipLanding(word: word, cellName: "not written: \(name(of: word))", tip: nil, shown: shown)
        }
        return TipLanding(word: word, cellName: cellName(word.shape.tense, word.form, word.root.verbType),
                          tip: cell.tip(for: word.slot), shown: shown)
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

    /// A grid cell's name: "māḍī · Form II · salim".
    private static func cellName(_ tense: Tense, _ form: VerbForm, _ verbType: VerbType) -> String {
        "\(tense.term.english) · Form \(form.rawValue.uppercased()) · \(verbType.rawValue)"
    }

    /// Every cell of the three grids that gives no tip, named as cellName names it.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for (tense, grid) in grids {
            for form in VerbForm.allCases {
                for verbType in VerbType.allCases where grid[form]?[verbType] == .noTip {
                    names.append(cellName(tense, form, verbType))
                }
            }
        }
        return names
    }
}
