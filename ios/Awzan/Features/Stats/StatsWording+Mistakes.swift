// The stats segment's most common mistakes, worded from the figures as cards: what was said against what it was, how often, a word and a tip.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel.Figures {
    /// The mistakes made most often, at most `StatsModel.mistakeCount`, each worded
    /// as a card, most often first.
    ///
    ///     VOICE   maʿrūf → majhūl   14× of 38 voice mistakes   يُنْصَرُ  Form I · muḍāriʿ · هُوَ   tip
    ///     WRITE   يَنْصُرُ → يَنْصُرَ   4× of 12 write mistakes    no word: the card asked for it
    ///
    /// Used by: the mistakes section; StatsWordingTests.
    func mistakeCards(doerRowName: DoerRowName) -> [StatsModel.MistakeCardEntry] {
        var totals: [JudgementCategory: Int] = [:]
        for pairCount in mistakes.pairCounts {
            totals[pairCount.confusionPair.category, default: 0] += pairCount.count
        }
        return mistakes.pairCounts.prefix(StatsModel.mistakeCount).map { pairCount in
            let pair = pairCount.confusionPair
            let total = totals[pair.category]!
            let example = pairCount.latestExample
            let (said, was) = Self.sides(of: pair)
            let content = MistakeCard.Content(
                category: pair.category.shortLabel(doerRowName: doerRowName),
                count: StatsWording.timesMade(pairCount.count),
                share: StatsWording.ofKind(total, pair.category, doerRowName: doerRowName),
                said: said, was: was,
                example: example.shownWord.map { MistakeCard.Example(word: $0, whereFrom: StatsWording.whereFrom(example.wordSpec)) },
                tip: example.tip?.english,
                spoken: StatsWording.mistakeSpoken(pair.category, said: said, was: was, count: pairCount.count,
                                                   total: total, doerRowName: doerRowName))
            return StatsModel.MistakeCardEntry(id: pair, content: content)
        }
    }

    /// Nothing on record yet, or none since the reset; nil when there is a mistake to show.
    ///
    /// Used by: the mistakes section.
    var mistakesEmptyLine: String? {
        guard mistakes.pairCounts.isEmpty else { return nil }
        return countedFrom == nil ? StatsWording.noMistakes : StatsWording.noMistakesSinceReset
    }

    /// Whether Reset has anything to clear: a weak spot or a common mistake.
    ///
    /// Used by: the weak spots section's reset button.
    var offersReset: Bool {
        !weakSpots.rows.isEmpty || !mistakes.pairCounts.isEmpty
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

    /// The two sides of a mistake: what was picked or written, then what it was.
    ///
    ///     keys(voice, {malum}, {majhul})           terms maʿrūf → terms majhūl
    ///     keys(doer, {p3fs}, {p3fs, p2ms})         terms she → terms she and you (m)
    ///     typed(produce, يَنْصُرُ, يَنْصُرَ)          arabic يَنْصُرُ → arabic يَنْصُرَ
    ///
    /// Used by: mistakeCards.
    private static func sides(of pair: ConfusionPair) -> (said: MistakeCard.Side, was: MistakeCard.Side) {
        switch pair {
        case .keys(_, let picked, let wanted):
            return (side(picked), side(wanted))
        case .typed(_, let text, let acceptedWord):
            return (.arabic(text), .arabic(acceptedWord))
        }
    }

    // CHOICE: each key named as a miss sentence names it, and a set in the glossary's
    // case order, so a mistake reads the same on every screen.
    /// One side's keys, named and listed: English as a sentence lists it, Arabic
    /// words with the Arabic comma.
    ///
    ///     {p2ms, p3fs}            terms "she and you (m)"
    ///     {word يَنْصُرُ}           arabic "يَنْصُرُ"
    ///
    /// Used by: sides(of:).
    private static func side(_ keys: Set<OptionKey>) -> MistakeCard.Side {
        // A row can't be checked blank, so a saved side always holds a key.
        precondition(!keys.isEmpty, "a mistake saved with no key on one side")
        let phrases = keys.sorted(by: isListedBefore).map { WhatWasSaid.phrase(naming: $0, behind: nil) }
        var terms: [String] = []
        var words: [String] = []
        for phrase in phrases {
            switch phrase {
            case .term(let term): terms.append(term)
            case .word(let word): words.append(word)
            case .plain(let text): preconditionFailure("a key named as plain words: \(text)")
            }
        }
        // The keys of one side are of one kind: all named in English, or all Arabic words.
        precondition(terms.isEmpty || words.isEmpty, "one side holds both English and Arabic keys")
        if words.isEmpty {
            return .terms(listedInEnglish(terms))
        }
        return .arabic(words.joined(separator: "، "))
    }

    /// English names joined as a sentence lists them: `she`, `she and you (m)`, `I, she and you (m)`.
    ///
    /// Used by: side(_:).
    private static func listedInEnglish(_ names: [String]) -> String {
        guard names.count > 1 else { return names[0] }
        return names.dropLast().joined(separator: ", ") + " and " + names[names.count - 1]
    }

    /// Whether one key of a mistake is listed before another: in its type's case
    /// order, a word by its letters. The keys of one mistake are of one kind.
    ///
    /// Used by: side(_:).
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
