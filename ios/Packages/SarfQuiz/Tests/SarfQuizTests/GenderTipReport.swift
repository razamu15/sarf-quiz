// The Gender row's report, docs/tips/gender.md: which tip each word of the lexicon gets when its gender is missed.

import SarfCore
@testable import SarfQuiz

/// The Gender row's report. Each word is read as on a card holding every chart,
/// and lands once for each gender its row marks right, as if that one were left
/// out.
///
///     كَتَبَتْ   →   genderFeminineInMadi, as feminine
///
/// Used by: GenderTipGridTests.
enum GenderTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [.doerTwoTenses, .genderMasculineInMadi, .genderFeminineInMadi, .genderAntumaIsBoth, .genderHiyaAntaIsBoth,
        .genderHumaAntumaIsBoth, .genderPrefixYaIsMasculine, .genderAntumIsMasculine, .genderFeminineInMudari,
        .doerSameHumHunna, .doerSameAntumAntunna, .genderMasculineInAmr, .genderFeminineInAmr]

    /// The whole report.
    ///
    /// Used by: GenderTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: DoerReading.everyOne(of: words))
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Gender: tips",
            about: [
                "The tip each word of the lexicon gets when its Gender row is missed, read from",
                "`Tips/Tables/GenderTips.swift` and the engine, on a card holding every chart. A word another tense",
                "also spells, whose row takes more than one value, gets the two-tense tip. Otherwise each word lands",
                "once for each value its row marks right. Written by `GenderTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter GenderTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Where each word lands, in the words' order, mirroring GenderTips.cell(for:).
    ///
    /// Used by: text(of:); GenderTipGridTests.
    static func landings(of readings: [DoerReading]) -> [TipLanding] {
        DoerReading.landings(of: readings, values: { $0.gender.grammaticalGenders }, inOrder: GrammaticalGender.allCases,
                             valueName: \.rawValue, cell: GenderTips.itWasCell(_:on:))
    }

    /// Every cell of the grid, or pronoun of a split cell, that gives no tip.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for value in GrammaticalGender.allCases {
            for tense in Tense.allCases {
                let base = "\(tense.term.english) · it was \(value.rawValue)"
                switch GenderTips.itWas[value]?[tense] {
                case .noTip?:               names.append(base)
                case .byPronoun(let tips)?: names += tense.slots.filter { tips.tip(for: $0) == nil }.map { "\(base) · \($0.rawValue)" }
                case .tip?, nil:            continue
                }
            }
        }
        return names
    }
}
