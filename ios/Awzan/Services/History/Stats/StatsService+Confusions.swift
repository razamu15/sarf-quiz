// The confusion pairs: the mistakes made most often, read from the saved answers themselves.

import Foundation
import SarfQuiz
import SwiftData

extension StatsService {
    // FUTURE FIX, decoding refuses a mismatched saved record: a saved answer given in
    // another mode than its question's decodes, and Confusion.all stops the app on it.
    // Once Answer's decoding refuses one, it reads back as unreadable here and is counted.
    /// The mistakes made most often, at most `count`: each wrong verdict of every
    /// saved answer, read back as what was picked against what was wanted, and
    /// counted. Ties go to the one made last, then to the category first in case
    /// order. An answer with a wrong verdict that this version can't read is
    /// skipped, and counted in `unreadableQuestionCount`.
    ///
    ///     upTo 2   →   doer picked {2ms} wanted {3fs} 14 · voice picked {malum} wanted {majhul} 9
    ///
    /// Used by: the stats tests, which check the stats segment's mistakes against it.
    func confusionPairs(upTo count: Int) throws -> ConfusionPairs {
        precondition(count >= 1, "a list of \(count) mistakes")
        let every = Self.confusionPairs(in: try context.fetch(Self.questionsWithAMistake()).map { $0.read() })
        return ConfusionPairs(pairCounts: Array(every.pairCounts.prefix(count)),
                              unreadableQuestionCount: every.unreadableQuestionCount)
    }

    /// Every saved question with at least one wrong verdict: only those are opened, as a
    /// right one has no mistake to read.
    ///
    /// Used by: confusionPairs(upTo:); StatsSnapshot.read, which takes the latest few.
    nonisolated static func questionsWithAMistake() -> FetchDescriptor<SavedAnswer> {
        FetchDescriptor<SavedAnswer>(predicate: #Predicate { $0.savedVerdicts.contains { !$0.isCorrect } })
    }

    /// Every mistake in these questions, counted, most often first, each with the
    /// last answer it was made on, and how many of them this version couldn't read.
    ///
    /// Used by: confusionPairs(upTo:); StatsSnapshot.read, over the latest questions with a mistake.
    nonisolated static func confusionPairs(in readings: [SavedAnswerReading]) -> ConfusionPairs {
        var tallies: [ConfusionPair: (count: Int, lastMadeAt: Date, latestExample: MistakeExample)] = [:]
        var unreadableQuestionCount = 0
        for reading in readings {
            switch reading {
            case .unreadable:
                unreadableQuestionCount += 1
            case .readable(let answer):
                for confusion in Confusion.all(in: answer) {
                    let pair = confusionPair(of: confusion)
                    guard let tally = tallies[pair] else {
                        tallies[pair] = (count: 1, lastMadeAt: answer.answeredAt,
                                         latestExample: MistakeExample(confusion, in: answer))
                        continue
                    }
                    // A later answer replaces the example; an earlier one only adds to the count.
                    let isLater = answer.answeredAt > tally.lastMadeAt
                    tallies[pair] = (count: tally.count + 1,
                                     lastMadeAt: isLater ? answer.answeredAt : tally.lastMadeAt,
                                     latestExample: isLater ? MistakeExample(confusion, in: answer) : tally.latestExample)
                }
            }
        }
        let pairCounts = tallies.map { pair, tally in
            ConfusionPairCount(confusionPair: pair, count: tally.count, lastMadeAt: tally.lastMadeAt,
                               latestExample: tally.latestExample)
        }.sorted(by: isMadeMoreOften)
        return ConfusionPairs(pairCounts: pairCounts, unreadableQuestionCount: unreadableQuestionCount)
    }

    /// One wrong verdict as the pairs count it: its keys as sets, a typed word as
    /// it was typed.
    ///
    /// Used by: confusionPairs(in:).
    private nonisolated static func confusionPair(of confusion: Confusion) -> ConfusionPair {
        switch confusion {
        case .keys(let category, let picked, let wanted):
            return .keys(category: category, picked: Set(picked), wanted: Set(wanted))
        case .typed(let category, let text, let acceptedWord, _):
            return .typed(category: category, text: text, acceptedWord: acceptedWord)
        }
    }

    /// Whether `one` goes before `other` in the most common mistakes: made more
    /// often, then made last, then its category first in case order.
    ///
    /// Used by: confusionPairs(in:).
    private nonisolated static func isMadeMoreOften(_ one: ConfusionPairCount, _ other: ConfusionPairCount) -> Bool {
        if one.count != other.count {
            return one.count > other.count
        }
        if one.lastMadeAt != other.lastMadeAt {
            return one.lastMadeAt > other.lastMadeAt
        }
        let categories = JudgementCategory.allCases
        return categories.firstIndex(of: category(of: one.confusionPair))!
            < categories.firstIndex(of: category(of: other.confusionPair))!
    }

    /// The category a pair's verdict counts in.
    ///
    /// Used by: isMadeMoreOften.
    private nonisolated static func category(of pair: ConfusionPair) -> JudgementCategory {
        switch pair {
        case .keys(let category, _, _):  return category
        case .typed(let category, _, _): return category
        }
    }
}
