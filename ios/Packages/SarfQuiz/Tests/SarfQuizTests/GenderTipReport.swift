// The Gender row's report, docs/tips/gender.md: which tip each word of the lexicon gets when its gender is missed.

import SarfCore
@testable import SarfQuiz

/// The Gender row's report. Each word is read as on a card holding every chart,
/// and lands once: on the both-were-right cell where its row marks both
/// genders, and on the it-was cell of its one gender otherwise.
///
///     كَتَبَتْ   →   genderFeminineInMadi, as feminine
///     يَدْعُونَ   →   doerSameHumHunna, as both
///
/// Used by: GenderTipGridTests.
enum GenderTipReport {
    /// The row's tips, in the order the report lists them.
    static let tips: [Tip] = [.doerTwoTenses, .genderMasculineInMadi, .genderFeminineInMadi, .genderAntumaIsBoth,
        .genderFirstPersonIsBoth, .genderHiyaAntaIsBoth,
        .genderHumaAntumaIsBoth, .genderPrefixYaIsMasculine, .genderAntumIsMasculine, .genderFeminineInMudari,
        .doerSameHumHunna, .doerSameAntumAntunna, .irabMarfuAndDroppedNunAlike, .genderMasculineInAmr, .genderFeminineInAmr]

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
                "once: on the both-were-right cell where its row marks both genders, and on the it-was cell of its",
                "one gender otherwise. Written by `GenderTipGridTests`; rewrite it with",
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
        readings.map { reading in
            let word = reading.word
            let right = Set(reading.rightSlots.flatMap { $0.gender.grammaticalGenders })
            let shown = "\(reading.name): \(word.spelling)"
            if right.count > 1 && reading.spelledInAnotherTense {
                return TipLanding(word: word, cellName: "two tenses", tip: .doerTwoTenses, shown: shown)
            }
            let tense = word.shape.tense.term.english
            if right.count > 1 {
                return landing(of: word, in: "\(tense) · both were right", GenderTips.bothWereRightCell(on: word.wordSpec),
                               shown: shown)
            }
            // A word's own pronoun always has a gender, so one is right.
            let itWas = GrammaticalGender.allCases.first(where: right.contains)!
            return landing(of: word, in: "\(tense) · it was \(itWas.rawValue)", GenderTips.itWasCell(itWas, on: word.wordSpec),
                           shown: shown)
        }
    }

    /// A word's landing on a cell, named with its pronoun where the cell splits by pronoun, or on a hole.
    private static func landing(of word: ChartWord, in base: String, _ cell: TipCell?, shown: String) -> TipLanding {
        guard let cell else { return TipLanding(word: word, cellName: "not written: \(base)", tip: nil, shown: shown) }
        guard case .byPronoun = cell else {
            return TipLanding(word: word, cellName: base, tip: cell.tip(for: word.slot), shown: shown)
        }
        return TipLanding(word: word, cellName: "\(base) · \(word.slot.rawValue)", tip: cell.tip(for: word.slot), shown: shown)
    }

    /// Every cell of the grid, or pronoun of a split cell, that gives no tip.
    private static func noneCellNames() -> [String] {
        var cells: [(base: String, tense: Tense, cell: TipCell?)] = []
        for tense in Tense.allCases {
            cells.append(("\(tense.term.english) · both were right", tense, GenderTips.bothWereRight[tense]))
            for value in GrammaticalGender.allCases {
                cells.append(("\(tense.term.english) · it was \(value.rawValue)", tense, GenderTips.itWas[value]?[tense]))
            }
        }
        var names: [String] = []
        for (base, tense, cell) in cells {
            switch cell {
            case .noTip?:               names.append(base)
            case .byPronoun(let tips)?: names += tense.slots.filter { tips.tip(for: $0) == nil }.map { "\(base) · \($0.rawValue)" }
            case .tip?, nil:            continue
            }
        }
        return names
    }
}
