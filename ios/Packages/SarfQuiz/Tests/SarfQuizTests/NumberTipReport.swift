// The Number row's report, docs/tips/number.md: which tip each word of the lexicon gets when its number is missed.

import SarfCore
@testable import SarfQuiz

/// The Number row's report. Each word is read as on a card holding every chart,
/// and lands once for each number its row marks right, as if that one were left
/// out.
///
///     تَرْمِينَ   →   numberSingularInMudari as singular, numberPluralInMudari as plural
///
/// Used by: NumberTipGridTests.
enum NumberTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [.numberAntiAntunnaIsBoth, .numberSingularInMadi, .numberDualInMadi, .numberPluralInMadi, .numberSingularInMudari,
        .numberDualInMudari, .numberPluralInMudari, .numberSingularInAmr, .numberDualInAmr, .numberPluralInAmr]

    /// The whole report.
    ///
    /// Used by: NumberTipGridTests.
    static func text(of words: [ChartWord]) -> String {
        let landings = landings(of: DoerReading.everyOne(of: words))
        let reached = Set(landings.map(\.cellName))
        return TipGridReport.text(
            title: "Number: tips",
            about: [
                "The tip each word of the lexicon gets when its Number row is missed, read from",
                "`Tips/Tables/NumberTips.swift` and the engine, on a card holding every chart. A word another tense",
                "also spells, whose row takes more than one value, gets the two-tense tip. A word that is singular",
                "and plural at once gets the tip that says so. Otherwise each word lands on the cell of its one",
                "number. Written by `NumberTipGridTests`; rewrite it with",
                "`AWZAN_WRITE_TIPS=1 swift test --filter NumberTipGridTests`.",
            ],
            tips: tips,
            landings: landings,
            noneCellsNoWordReaches: noneCellNames().filter { !reached.contains($0) })
    }

    /// Where each word lands, in the words' order, mirroring NumberTips.cell(for:).
    ///
    /// Used by: text(of:); NumberTipGridTests.
    static func landings(of readings: [DoerReading]) -> [TipLanding] {
        readings.flatMap { reading -> [TipLanding] in
            let right = Set(reading.rightSlots.flatMap { $0.number.grammaticalNumbers })
            // أَنْتِ and أَنْتُنَّ written the same, in one tense: تَرْمِينَ.
            if right.contains(.singular) && right.contains(.plural) && !reading.spelledInAnotherTense {
                return [TipLanding(word: reading.word, cellName: "singular and plural both right", tip: .numberAntiAntunnaIsBoth,
                                   shown: "\(reading.name): \(reading.word.spelling)")]
            }
            return DoerReading.landings(of: [reading], values: { $0.number.grammaticalNumbers },
                                        inOrder: GrammaticalNumber.allCases, valueName: \.rawValue,
                                        cell: NumberTips.itWasCell(_:on:))
        }
    }

    /// Every cell of the grid, or pronoun of a split cell, that gives no tip.
    private static func noneCellNames() -> [String] {
        var names: [String] = []
        for value in GrammaticalNumber.allCases {
            for tense in Tense.allCases {
                let base = "\(tense.term.english) · it was \(value.rawValue)"
                switch NumberTips.itWas[value]?[tense] {
                case .noTip?:               names.append(base)
                case .byPronoun(let tips)?: names += tense.slots.filter { tips.tip(for: $0) == nil }.map { "\(base) · \($0.rawValue)" }
                case .tip?, nil:            continue
                }
            }
        }
        return names
    }
}
