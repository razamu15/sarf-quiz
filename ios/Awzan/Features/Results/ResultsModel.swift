// What Results shows of a finished quiz run: the score, the misses, By question, the vocabulary and the ways out.

import SarfCore
import SarfQuiz

// CHOICE: a struct worked out once from the run, not an observable class: a
// finished run doesn't change, and Results keeps no state of its own yet.
/// Everything Results shows, read off a finished run's answers once, when the
/// screen is made.
///
///     sessionKind · quizType   custom · identify             Custom setup · Parse the word
///     score                    7 of 10 words right
///     misses                   تَنْصُرُ, كَتَبْنَا, نُصِرَ       in the order asked
///     byQuestion               doer 7/10 · form 9/10 · …     worst first
///     vocabulary               تَنْصُرُ “she helps / will help” · …
///     exits                    drill these 3 again · same setup again · done
///
/// It starts no run. The quiz cover starts Same setup again from the run's pool,
/// and Drill these again from the questions its exit hands it.
///
/// Used by: the Results screen (makes it once from the cover's finished run) and
/// its sections.
@MainActor
struct ResultsModel {
    /// What started the session. The setup label names it.
    let sessionKind: SessionKind

    /// The quiz type the session asked. The setup label names it.
    let quizType: QuizType

    /// The words right out of the words answered. A parse card counts as one
    /// word, right only if every row is.
    let score: QuizScore

    /// One for each wrong answer, in the order asked.
    let misses: [Miss]

    // CHOICE: the rows are the app's CategoryAccuracy, the type Home's weakest
    // question row reads, not a Results type holding the same three facts.
    /// Each category the session judged, right out of answered, worst first. A
    /// parse card counts once in each of its rows.
    let byQuestion: [CategoryAccuracy]

    /// The words the session asked about, each written word once, in the order
    /// first asked.
    let vocabulary: [VocabularyEntry]

    /// The ways out, in the order the screen offers them.
    let exits: [Exit]

    // CHOICE: the model reads whatever answers the run has, and checks neither
    // that it ended nor that it has one: the quiz cover decides when Results
    // appears.
    /// Results for a run once it is over. Only its answers are read, so the next
    /// question an endless run drew and never asked is left out.
    ///
    /// Used by: the Results screen, once, in its state.
    init(finished run: QuizRun) {
        sessionKind = run.sessionKind
        quizType = run.plan.quizType
        score = run.score
        let wrongAnswers = run.answers.filter { !$0.isCorrect }
        misses = wrongAnswers.map(Miss.init)
        byQuestion = Self.byQuestion(of: run.answers)
        vocabulary = Self.vocabulary(of: run.answers)
        exits = Self.exits(missing: wrongAnswers.map(\.question))
    }

    /// Each category's verdicts, right out of answered, worst first. A category
    /// the session never judged has no row.
    ///
    ///     ten parse cards, the doer missed three times   doer 7/10 · form 10/10 · tense 10/10 · …
    ///
    /// Used by: init(finished:).
    private static func byQuestion(of answers: [Answer]) -> [CategoryAccuracy] {
        var tallies: [JudgementCategory: (correct: Int, answered: Int)] = [:]
        for answer in answers {
            for verdict in answer.verdicts {
                tallies[verdict.category, default: (correct: 0, answered: 0)].answered += 1
                if verdict.isCorrect {
                    tallies[verdict.category, default: (correct: 0, answered: 0)].correct += 1
                }
            }
        }
        // CHOICE: worst first, so the row that says what to fix leads.
        return tallies.map { category, tally in
            CategoryAccuracy(judgementCategory: category,
                             accuracy: Accuracy(correct: tally.correct, answered: tally.answered))
        }.sorted(by: isWeaker)
    }

    // FUTURE FIX, one weaker rule: StatsService orders Home's weakest question by
    // this same comparison, in a private function of its own. The two belong in
    // one place, on CategoryAccuracy.
    /// Whether `one` did worse than `other`: the lower share right, compared by
    /// cross multiplying; at a tie the one answered more often; then the category
    /// first in case order.
    ///
    ///     doer 0/2 · form 0/1 · tense 1/2 · voice 1/2   in that order
    ///
    /// Used by: byQuestion(of:).
    private static func isWeaker(_ one: CategoryAccuracy, _ other: CategoryAccuracy) -> Bool {
        let oneRight = one.accuracy.correct * other.accuracy.answered
        let otherRight = other.accuracy.correct * one.accuracy.answered
        if oneRight != otherRight {
            return oneRight < otherRight
        }
        if one.accuracy.answered != other.accuracy.answered {
            return one.accuracy.answered > other.accuracy.answered
        }
        let caseOrder = JudgementCategory.allCases
        return caseOrder.firstIndex(of: one.judgementCategory)! < caseOrder.firstIndex(of: other.judgementCategory)!
    }

    /// What makes two vocabulary words one entry: the root, and the word as
    /// Results writes it. So each written word is listed once and none is
    /// dropped: تَنْصُرُونَ (Form I) and تَسْتَنْصِرُونَ (Form X) are two entries,
    /// and تَنْصُرُ asked as she and again as you (m) is one.
    ///
    /// Used by: vocabulary(of:).
    private struct VocabularyKey: Hashable {
        let rootKey: String
        let word: String
    }

    /// One entry per root and written word, in the order first asked: the word
    /// the question was about, beside its readings. A word with no reading is
    /// left out.
    ///
    ///     تَنْصُرُ (she), يَنْصُرُ (he), then تَنْصُرُ (you m)   →   تَنْصُرُ · يَنْصُرُ
    ///
    /// Used by: init(finished:).
    private static func vocabulary(of answers: [Answer]) -> [VocabularyEntry] {
        var keysInOrder: [VocabularyKey] = []
        var entries: [VocabularyKey: VocabularyEntry] = [:]
        // CHOICE: a word with no reading has no entry and takes no place, since
        // the section lists each word beside its reading.
        for answer in answers where !answer.question.feedback.readings.isEmpty {
            let word = word(of: answer.question)
            let key = VocabularyKey(rootKey: answer.question.wordSpec.rootKey, word: word)
            if entries[key] == nil { keysInOrder.append(key) }
            // CHOICE: the same word asked again keeps its first place and takes the
            // later question's readings, as a map keyed on the two does.
            entries[key] = VocabularyEntry(word: word, readings: answer.question.feedback.readings)
        }
        return keysInOrder.compactMap { entries[$0] }
    }

    // CHOICE: in the order the buttons stack: Drill these again above Same setup
    // again, Done last.
    /// The ways out: Drill these again only when something was missed, then Same
    /// setup again and Done.
    ///
    ///     two missed   →   drillTheMisses([the two]) · sameSetupAgain · done
    ///     none missed  →   sameSetupAgain · done
    ///
    /// Used by: init(finished:).
    private static func exits(missing missedQuestions: [Question]) -> [Exit] {
        if missedQuestions.isEmpty { return [.sameSetupAgain, .done] }
        return [.drillTheMisses(missedQuestions), .sameSetupAgain, .done]
    }
}
