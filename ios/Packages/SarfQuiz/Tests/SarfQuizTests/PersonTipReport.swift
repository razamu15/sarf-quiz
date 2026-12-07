// The Person row's report, docs/tips/person.md: which tip each word of the lexicon gets when its person is missed.

import SarfCore
@testable import SarfQuiz

/// The Person row's report. Each word is read as on a card holding every chart,
/// and lands once for each person its row marks right, as if that one were left
/// out.
///
///     تَكْتُبُ   →   personSecondInMudari as 2nd, personThirdInMudari as 3rd
///
/// Used by: PersonTipGridTests.
enum PersonTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [.doerTwoTenses, .personFirstInMadi, .personSecondInMadi, .personThirdInMadi, .personFirstInMudari,
        .personSecondInMudari, .personThirdInMudari, .personSecondInAmr]

    /// The whole report.
    ///
    /// Used by: PersonTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: DoerReading.everyOne(of: words))
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Person: tips",
            about: [
                "The tip each word of the lexicon gets when its Person row is missed, read from",
                "`Tips/Tables/PersonTips.swift` and the engine, on a card holding every chart. A word another tense",
                "also spells, whose row takes more than one value, gets the two-tense tip. Otherwise each word lands",
                "once for each value its row marks right. Written by `PersonTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter PersonTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Where each word lands, in the words' order, mirroring PersonTips.cell(for:).
    ///
    /// Used by: text(of:); PersonTipGridTests.
    static func landings(of readings: [DoerReading]) -> [TipLanding] {
        DoerReading.landings(of: readings, values: { [$0.person] }, inOrder: GrammaticalPerson.allCases,
                             valueName: \.rawValue, cell: PersonTips.itWasCell(_:on:))
    }

    /// Every cell of the grid, or pronoun of a split cell, that gives no tip.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for value in GrammaticalPerson.allCases {
            for tense in Tense.allCases {
                let base = "\(tense.term.english) · it was \(value.rawValue)"
                switch PersonTips.itWas[value]?[tense] {
                case .noTip?:               names.append(base)
                case .byPronoun(let tips)?: names += tense.slots.filter { tips.tip(for: $0) == nil }.map { "\(base) · \($0.rawValue)" }
                case .tip?, nil:            continue
                }
            }
        }
        return names
    }
}
