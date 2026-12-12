// The doer a word's card marks right, read as on a card holding every chart, for the doer, Gender, Person and Number reports.

import SarfCore
@testable import SarfQuiz

/// One chart word and the pronouns its doer row marks right on a card holding
/// every chart: its own chart's pronouns spelt like it, then the other charts'.
///
///     تَكْتُبُ, drawn as هِيَ                 own [هِيَ, أَنْتَ], other charts []
///     تَرْمِي, drawn as manṣūb أَنْتِ           own [أَنْتِ], other charts [هِيَ, أَنْتَ]
///     تَكَاتَبُوا, drawn as past هُمْ          own [هُمْ], other charts [أَنْتُمْ]
///
/// Used by: DoerTipReport, GenderTipReport, PersonTipReport, NumberTipReport;
/// the doer and Gender cell checks.
struct DoerReading {
    let word: ChartWord
    /// The pronouns of the word's own chart spelt like it, in chart order.
    let ownChartSlots: [PronounSlot]
    /// The pronouns of every other chart spelt like it and not already in
    /// ownChartSlots, in chart order.
    let otherChartSlots: [PronounSlot]
    /// Another tense spells the word, so the card's Tense row marks two tenses.
    /// A row of the doer that then takes more than one value gets the two-tense tip.
    let spelledInAnotherTense: Bool

    /// Every pronoun the doer row marks right.
    var rightSlots: [PronounSlot] { ownChartSlots + otherChartSlots }

    /// The readings of every word, in the words' order.
    ///
    /// Used by: the four reports and the cell checks.
    static func everyOne(of words: [ChartWord]) -> [DoerReading] {
        // Every word of one root and form, by spelling: the readings a card would find.
        var sameSpelling: [String: [String: [ChartWord]]] = [:]
        for word in words { sameSpelling["\(word.root.key) \(word.form)", default: [:]][word.spelling, default: []].append(word) }
        return words.map { word in
            let spelt = sameSpelling["\(word.root.key) \(word.form)"]?[word.spelling] ?? []
            let own = PronounSlot.allCases.filter { slot in spelt.contains { $0.shape == word.shape && $0.slot == slot } }
            let other = PronounSlot.allCases.filter { slot in
                !own.contains(slot) && spelt.contains { $0.slot == slot }
            }
            return DoerReading(word: word, ownChartSlots: own, otherChartSlots: other,
                               spelledInAnotherTense: spelt.contains { $0.shape.tense != word.shape.tense })
        }
    }

    /// "كتب · Form I · muḍāriʿ maʿrūf marfūʿ · 3fs".
    var name: String {
        "\(word.root.key) · Form \(word.form.rawValue.uppercased()) · \(DoerReading.place(word.shape)) · \(word.slot.rawValue)"
    }

    /// "muḍāriʿ maʿrūf marfūʿ"; the amr has no voice to name.
    static func place(_ shape: ChartShape) -> String {
        guard shape.tense != .amr else { return shape.tense.term.english }
        let mood = shape.mood.map { " \($0.term.english)" } ?? ""
        return "\(shape.tense.term.english) \(shape.voice.term.english)\(mood)"
    }

    /// The landings of a Gender, Person or Number row: for each word, the cell of
    /// each value its row marks right, as if that value were the one left out.
    /// A word another tense spells, whose row takes more than one value, lands on
    /// the two-tense tip once.
    ///
    /// Used by: GenderTipReport, PersonTipReport, NumberTipReport.
    static func landings<Value: Hashable>(of readings: [DoerReading], values: (PronounSlot) -> [Value],
                                         inOrder allValues: [Value], valueName: (Value) -> String,
                                         cell: (Value, WordSpec) -> TipCell?) -> [TipLanding] {
        readings.flatMap { reading -> [TipLanding] in
            let word = reading.word
            let right = Set(reading.rightSlots.flatMap(values))
            let shown = "\(reading.name): \(word.spelling)"
            if right.count > 1 && reading.spelledInAnotherTense {
                return [TipLanding(word: word, cellName: "two tenses", tip: .doerTwoTenses, shown: shown)]
            }
            return allValues.filter(right.contains).map { value in
                let base = "\(word.shape.tense.term.english) · it was \(valueName(value))"
                guard let found = cell(value, word.wordSpec) else {
                    return TipLanding(word: word, cellName: "not written: \(base)", tip: nil, shown: shown)
                }
                guard case .byPronoun = found else {
                    return TipLanding(word: word, cellName: base, tip: found.tip(for: word.slot), shown: shown)
                }
                return TipLanding(word: word, cellName: "\(base) · \(word.slot.rawValue)", tip: found.tip(for: word.slot),
                                  shown: shown)
            }
        }
    }
}
