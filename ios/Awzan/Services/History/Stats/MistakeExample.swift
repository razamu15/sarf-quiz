// The last time a mistake was made: the word it was made on, and the tip that answers it.

import SarfQuiz
import SarfTips

/// The latest answer a mistake was made on, kept so the mistake can be shown on a
/// real word with the rule behind it.
///
///     voice picked {malum} wanted {majhul}   يُنْصَرُ · Form I muḍāriʿ · "A ḍamma on the prefix means majhūl.…"
///
/// Used by: ConfusionPairCount (one per mistake), the Stats mistake cards.
struct MistakeExample: Hashable, Sendable {
    /// The word the question was about: its form, tense and the rest.
    let wordSpec: WordSpec
    /// The Arabic the card showed; nil when it showed none, as Write the word and
    /// Match the meaning don't.
    let shownWord: String?
    /// The tip the answer sheet gives this mistake; nil when its cell says none.
    let tip: Tip?

    /// The example of `confusion`, made on `answer`.
    ///
    /// Used by: StatsService.confusionPairs(in:), for the latest answer of each mistake.
    init(_ confusion: Confusion, in answer: Answer) {
        wordSpec = answer.question.wordSpec
        shownWord = Self.shownWord(of: answer.question.prompt)
        tip = Tip.answering(confusion, in: answer.question)
    }

    /// The Arabic a prompt shows, when it shows one.
    ///
    ///     word(تَنْصُرُ)              تَنْصُرُ
    ///     derivedRequest(نَصَرَ)      نَصَرَ
    ///     spec, meaning             nil   the card shows no Arabic: it is the answer
    ///
    /// Used by: init(_:in:).
    private static func shownWord(of prompt: Prompt) -> String? {
        switch prompt {
        case .word(let text, _):             return text
        case .derivedWord(let text, _):      return text
        case .derivedRequest(let verb, _):   return verb
        case .spec, .meaning:                return nil
        }
    }

    /// An example made by hand, for tests and previews.
    ///
    /// Used by: StatsWordingTests, StatsModelDrillTests, ConfusionPairsTests, the gallery.
    init(wordSpec: WordSpec, shownWord: String?, tip: Tip?) {
        self.wordSpec = wordSpec
        self.shownWord = shownWord
        self.tip = tip
    }
}
