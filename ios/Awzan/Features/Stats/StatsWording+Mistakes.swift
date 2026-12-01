// The stats segment's most common mistakes, worded from the figures: what was picked or written, against what was wanted.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel.Figures {
    /// The mistakes made most often, at most five, each a sentence and how often.
    ///
    ///     Voice: picked maʿrūf, was majhūl        9×
    ///     Doer: picked she, was she and you (m)   4×
    ///     Write: wrote يَنْصُرُ, was يَنْصُرَ          2×
    ///
    /// Used by: the mistakes section; StatsWordingTests.
    var mistakeLines: [StatsModel.MistakeLine] {
        mistakes.pairCounts.prefix(StatsModel.mistakeCount).map { pairCount in
            StatsModel.MistakeLine(id: pairCount.confusionPair, phrases: Self.phrases(of: pairCount.confusionPair),
                                   count: StatsWording.timesMade(pairCount.count))
        }
    }

    /// Nothing on record yet; nil when there is a mistake to show.
    ///
    /// Used by: the mistakes section.
    var mistakesEmptyLine: String? {
        mistakes.pairCounts.isEmpty ? StatsWording.noMistakes : nil
    }

    /// How many questions with a mistake this version couldn't read; nil when it read them all.
    ///
    /// Used by: the mistakes section; StatsWordingTests.
    var mistakesUnreadableLine: String? {
        mistakes.unreadableQuestionCount > 0 ? StatsWording.unreadableLine(mistakes.unreadableQuestionCount) : nil
    }

    /// That the mistakes are counted over the latest questions with one only; nil
    /// while every such question was read.
    ///
    /// Used by: the mistakes section.
    var mistakesWindowLine: String? {
        mistakeQuestionsRead == StatsSnapshot.mistakeQuestionLimit ? StatsWording.mistakesWindow : nil
    }

    // CHOICE: "picked X, was Y", not Results' "You said X — it is Y": a list of
    // mistakes reads as a tally, not as a reply to one answer. Each answer is named
    // as a miss sentence names it, and a set by the glossary's case order.
    /// One mistake's sentence.
    ///
    ///     keys(voice, {malum}, {majhul})     Voice: picked maʿrūf, was majhūl
    ///     typed(produce, يَنْصُرُ, يَنْصُرَ)   Write: wrote يَنْصُرُ, was يَنْصُرَ
    ///
    /// Used by: mistakeLines.
    private static func phrases(of pair: ConfusionPair) -> [SaidPhrase] {
        switch pair {
        case .keys(let category, let picked, let wanted):
            return [.plain("\(category.shortLabel): picked ")] + listed(picked) + [.plain(", was ")] + listed(wanted)
        case .typed(let category, let text, let acceptedWord):
            return [.plain("\(category.shortLabel): wrote "), .word(text), .plain(", was "), .word(acceptedWord)]
        }
    }

    /// The keys, each named, in the glossary's case order, joined as a sentence lists them.
    ///
    ///     {p2ms, p3fs}   she and you (m)
    ///
    /// Used by: phrases(of:).
    private static func listed(_ keys: Set<OptionKey>) -> [SaidPhrase] {
        var phrases: [SaidPhrase] = []
        let ordered = keys.sorted(by: isListedBefore)
        for (index, key) in ordered.enumerated() {
            if index > 0 {
                phrases.append(.plain(index == ordered.count - 1 ? " and " : ", "))
            }
            phrases.append(WhatWasSaid.phrase(naming: key, behind: nil))
        }
        return phrases
    }

    /// Whether one key of a mistake is listed before another: in its type's case
    /// order, a word by its letters. The keys of one mistake are of one kind.
    ///
    /// Used by: listed(_:).
    private static func isListedBefore(_ one: OptionKey, _ other: OptionKey) -> Bool {
        switch (one, other) {
        case (.form(let one), .form(let other)):
            return VerbForm.allCases.firstIndex(of: one)! < VerbForm.allCases.firstIndex(of: other)!
        case (.tense(let one), .tense(let other)):
            return Tense.allCases.firstIndex(of: one)! < Tense.allCases.firstIndex(of: other)!
        case (.irabState(let one), .irabState(let other)):
            return IrabState.allCases.firstIndex(of: one)! < IrabState.allCases.firstIndex(of: other)!
        case (.voice(let one), .voice(let other)):
            return Voice.allCases.firstIndex(of: one)! < Voice.allCases.firstIndex(of: other)!
        case (.pronounSlot(let one), .pronounSlot(let other)):
            return PronounSlot.allCases.firstIndex(of: one)! < PronounSlot.allCases.firstIndex(of: other)!
        case (.grammaticalGender(let one), .grammaticalGender(let other)):
            return GrammaticalGender.allCases.firstIndex(of: one)! < GrammaticalGender.allCases.firstIndex(of: other)!
        case (.grammaticalPerson(let one), .grammaticalPerson(let other)):
            return GrammaticalPerson.allCases.firstIndex(of: one)! < GrammaticalPerson.allCases.firstIndex(of: other)!
        case (.grammaticalNumber(let one), .grammaticalNumber(let other)):
            return GrammaticalNumber.allCases.firstIndex(of: one)! < GrammaticalNumber.allCases.firstIndex(of: other)!
        case (.derivedNounType(let one), .derivedNounType(let other)):
            return DerivedNounType.allCases.firstIndex(of: one)! < DerivedNounType.allCases.firstIndex(of: other)!
        case (.word(let one), .word(let other)):
            return one < other
        case (.form, _), (.tense, _), (.irabState, _), (.voice, _), (.pronounSlot, _), (.grammaticalGender, _),
             (.grammaticalPerson, _), (.grammaticalNumber, _), (.derivedNounType, _), (.word, _):
            preconditionFailure("one mistake holds keys of two kinds: \(one) and \(other)")
        }
    }
}
