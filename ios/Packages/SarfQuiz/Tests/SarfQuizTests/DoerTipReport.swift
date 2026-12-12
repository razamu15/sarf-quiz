// The doer row's report, docs/tips/doer.md: which tip each word of the lexicon gets when its doer is missed.

import SarfCore
@testable import SarfQuiz

// CHOICE: each word lands on the it-was cell of its own pronoun, which the doer row
// shows when that pronoun alone is right and which Pick the verb from its meaning
// reads for a wrong doer. Where several pronouns are right it lands once more, on
// the written-the-same cell the doer row shows, so the report reaches every cell a word can.
/// The doer row's report. Each word is read as on a card holding every chart.
/// It lands on the it-was cell of its own pronoun, and, where several pronouns
/// are right, on the written-the-same cell for them.
///
///     تَكْتُبُ   →   doerMudariHiyaOrAnta, and doerSameHiyaAnta
///
/// Used by: DoerTipGridTests.
enum DoerTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [
        .doerTwoTenses,
        .doerSameHiyaAnta, .doerSameHumaAntuma, .doerSameAntuma, .doerSameAntiAntunnaInYai, .doerSameAntiAntunna,
        .doerSameAntumAntunna, .doerSameHumHunna, .irabMarfuAndDroppedNunAlike,
        .doerMadiHuwa, .doerMadiHuwaDefective, .doerMadiHuma, .doerMadiHumaDefective, .doerMadiHum, .doerMadiHiya,
        .doerMadiHumaFeminine, .doerMadiHunna, .doerMadiAnta, .doerMadiAntuma, .doerMadiAntum, .doerMadiAnti,
        .doerMadiAntunna, .doerMadiAna, .doerMadiNahnu,
        .doerMudariHuwa, .doerMudariHuwaDefective, .doerMudariHuma, .doerMudariHumaDefective, .doerMudariHum,
        .doerMudariHiyaOrAnta, .doerMudariHiyaOrAntaDefective, .doerMudariHumaFeminineOrAntuma,
        .doerMudariHumaFeminineOrAntumaDefective, .doerMudariHunna, .doerMudariHunnaDefective,
        .doerMudariAntum, .doerMudariAnti, .doerMudariAntiDefectiveYai, .doerMudariAntunna,
        .doerMudariAntunnaDefective, .doerMudariAntunnaDefectiveYai, .doerMudariAna, .doerMudariAnaHamzated,
        .doerMudariNahnu,
        .doerAmrAnta, .doerAmrAntuma, .doerAmrAntumaDefective, .doerAmrAntum, .doerAmrAnti, .doerAmrAntunna, .doerAmrAntunnaDefective,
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
                "also spells gets the two-tense tip. Otherwise each word lands on the grid cell of its own pronoun,",
                "which the doer row shows when that pronoun alone is right and Pick the verb from its meaning reads",
                "for a wrong doer, and once more, where several pronouns are right, on the written-the-same cell the",
                "doer row then shows. Samples list the pronouns marked right. Written by",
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
            let itWas = word.slot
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
