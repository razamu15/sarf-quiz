// The doer row's report, docs/tips/doer.md: which tip each word of the lexicon gets when its doer is missed.

import SarfCore
@testable import SarfQuiz

// CHOICE: each word lands twice where several pronouns are right: once with a wrong
// pronoun picked (the it-was grid), once with only some right ones picked (the
// written-the-same table), so the report reaches every cell a word can.
/// The doer row's report. Each word is read as on a card holding every chart.
/// With a wrong pronoun picked alone, it lands on the cell of its first right
/// pronoun in chart order; with several right and only some picked, on the
/// written-the-same cell for them.
///
///     تَكْتُبُ   →   doerMudariHiyaOrAnta, and doerSameHiyaAnta
///
/// Used by: DoerTipGridTests.
enum DoerTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .doerTwoTenses,
        .doerSameHiyaAnta, .doerSameHumaAntuma, .doerSameAntuma, .doerSameAntiAntunnaInYai, .doerSameAntiAntunna,
        .doerSameAntumAntunna, .doerSameHumHunna,
        .doerMadiHuwa, .doerMadiHuwaDefective, .doerMadiHuma, .doerMadiHumaDefective, .doerMadiHum, .doerMadiHiya,
        .doerMadiHumaFeminine, .doerMadiHunna, .doerMadiAnta, .doerMadiAntuma, .doerMadiAntum, .doerMadiAnti,
        .doerMadiAntunna, .doerMadiAna, .doerMadiNahnu,
        .doerMudariHuwa, .doerMudariHuwaDefective, .doerMudariHuma, .doerMudariHum, .doerMudariHiyaOrAnta,
        .doerMudariHiyaOrAntaDefective, .doerMudariHumaFeminineOrAntuma, .doerMudariHunna, .doerMudariHunnaDefective,
        .doerMudariAntum, .doerMudariAnti, .doerMudariAntiDefectiveYai, .doerMudariAntunna,
        .doerMudariAntunnaDefective, .doerMudariAntunnaDefectiveYai, .doerMudariAna, .doerMudariAnaHamzated,
        .doerMudariNahnu,
        .doerAmrAnta, .doerAmrAntuma, .doerAmrAntum, .doerAmrAnti, .doerAmrAntunna, .doerAmrAntunnaDefective,
    ]

    /// The whole report.
    ///
    /// Used by: DoerTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: DoerReading.everyOne(of: words))
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Who the doer can be: tips",
            about: [
                "The tip each word of the lexicon gets when its doer row is missed, read from the tables in",
                "`Tips/Tables/DoerTips*.swift` and the engine, on a card holding every chart. A word another tense",
                "also spells gets the two-tense tip. Otherwise each word lands once with a wrong pronoun picked, on",
                "the grid cell of its first right pronoun, and once more, where several pronouns are right, with only",
                "some of them picked, on the written-the-same cell. Samples list the pronouns marked right. Written by",
                "`DoerTipGridTests`; rewrite it with `AWZAN_WRITE_TIPS=1 swift test --filter DoerTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Where each word lands, in the words' order, mirroring DoerTips.cell(for:).
    ///
    /// Used by: text(of:); DoerTipGridTests.
    static func landings(of readings: [DoerReading]) -> [TipLanding] {
        readings.flatMap { reading -> [TipLanding] in
            let word = reading.word
            let right = reading.rightSlots
            let shown = "\(reading.name): \(word.spelling), right \(right.map(\.rawValue).joined(separator: " "))"
            if right.count > 1 && reading.spelledInAnotherTense {
                return [TipLanding(word: word, cellName: "two tenses", tip: .doerTwoTenses, shown: shown)]
            }
            let itWas = PronounSlot.allCases.first(where: right.contains)!
            let gridName = itWasCellName(word.shape.tense, itWas, word.root.verbType)
            var landed = [TipLanding(word: word, cellName: gridName,
                                     tip: DoerTips.itWasCell(itWas, on: word.wordSpec)?.tip(for: word.slot),
                                     shown: shown)]
            if right.count > 1 {
                let sameName = "written the same · \(right.map(\.rawValue).joined(separator: " ")) · \(word.root.verbType.rawValue)"
                landed.append(TipLanding(word: word, cellName: sameName,
                                         tip: DoerTips.writtenTheSameCell(for: Set(right), on: word.wordSpec)?
                                             .tip(for: word.slot),
                                         shown: shown))
            }
            return landed
        }
    }

    /// "muḍāriʿ · it was 3fs · salim".
    private static func itWasCellName(_ tense: Tense, _ slot: PronounSlot, _ verbType: VerbType) -> String {
        "\(tense.term.english) · it was \(slot.rawValue) · \(verbType.rawValue)"
    }

    /// Every cell of the three it-was grids written as none.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for (tense, grid) in [(Tense.madi, DoerTips.itWasInMadi), (.mudari, DoerTips.itWasInMudari),
                              (.amr, DoerTips.itWasInAmr)] {
            for slot in tense.slots {
                for verbType in VerbType.allCases where grid[slot]?[verbType] == .noTip {
                    names.append(itWasCellName(tense, slot, verbType))
                }
            }
        }
        return names
    }
}
