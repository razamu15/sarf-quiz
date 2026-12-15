// What Results shows of a finished quiz run: the score, the misses, By question, the vocabulary, the streak and the ways out.

import Foundation
import SarfCore
import SarfQuiz

// CHOICE: a struct worked out once from the run, not an observable class: a
// finished run doesn't change, and Results keeps no state of its own yet.
/// Everything Results shows, read off a finished run's answers once, when the
/// screen is made.
///
///     sessionKind · quizType   custom · identify             Custom setup · Break down the word
///     score                    7 of 10 words right
///     stoppedEarly             7 of 20 answered, when the quiz was quit; nil when finished
///     misses                   تَنْصُرُ, كَتَبْنَا, نُصِرَ       in the order asked
///     byQuestion               doer 7/10 · form 9/10 · …     worst first
///     vocabulary               تَنْصُرُ “she helps / will help” · …
///     dayStreak                5 days, read once the session is saved
///     exits                    same setup again · done
///     doerRowName              Pronoun, as the setting says; names the doer row in By question and the misses
///
/// It starts no run. The quiz cover starts Same setup again from the run's pool.
///
/// Used by: the Results screen (makes it once from the cover's finished run) and
/// its sections.
@MainActor
struct ResultsModel {
    /// What started the session. The setup label names it.
    let sessionKind: SessionKind

    /// The quiz type the session asked. The setup label names it, and a replay of
    /// Write the word waits for the Arabic keyboard.
    let quizType: QuizType

    /// The words right out of the words answered. A parse card counts as one
    /// word, right only if every row is.
    let score: QuizScore

    /// How far a quiz that was quit got: questions answered out of its length. Nil for a
    /// finished quiz, and for an endless one, which has no length to stop short of.
    let stoppedEarly: StoppedEarly?

    /// One for each wrong answer, in the order asked.
    let misses: [Miss]

    /// Each category the session judged, right out of answered, worst first. A
    /// parse card counts once in each of its rows.
    let byQuestion: [CategoryAccuracy]

    /// The words the session asked about, each written word once, in the order
    /// first asked.
    let vocabulary: [VocabularyEntry]

    /// Local days in a row with an answer, today's included, read once when
    /// Results is made. Nil when the read failed, so the streak line is left out
    /// rather than showing a made-up number.
    let dayStreak: Int?

    /// The ways out, in the order the screen offers them.
    let exits: [Exit] = [.sameSetupAgain, .done]

    /// The word on the doer's row, from the setting when Results was made.
    let doerRowName: DoerRowName

    /// Results for a run once it is over, with the streak read from saved history
    /// as of `now`. Every answer is saved as it is given, so the session's own
    /// answers already count.
    ///
    ///     ResultsModel(finished: run, doerRowName: .pronoun, stats: appModel.stats, now: .now).dayStreak   5
    ///
    /// Used by: the Results screen, once, in its state; the streak tests.
    init(finished run: QuizRun, doerRowName: DoerRowName, stats: StatsService, now: Date) {
        self.init(finished: run, doerRowName: doerRowName, readDayStreak: { try stats.dayStreak(asOf: now) })
    }

    // CHOICE: the model reads whatever answers the run has, and checks neither
    // that it ended nor that it has one: the quiz cover decides when Results
    // appears.
    // CHOICE: the streak's read is handed in as a function, so a test can make it
    // fail.
    /// Results for a run once it is over. Only its answers are read, so the next
    /// question an endless run drew and never asked is left out. The streak is
    /// read once, and is nil if the read throws.
    ///
    /// Used by: init(finished:stats:now:); the Results model's tests, which hand
    /// in a streak or a read that fails.
    init(finished run: QuizRun, doerRowName: DoerRowName, readDayStreak: () throws -> Int) {
        self.doerRowName = doerRowName
        sessionKind = run.sessionKind
        quizType = run.plan.quizType
        score = run.score
        stoppedEarly = switch run.ending {
        case .quit where !run.isEndless: StoppedEarly(answered: run.answers.count, length: run.questions.count)
        case .quit, .finished, nil: nil
        }
        let wrongAnswers = run.answers.filter { !$0.isCorrect }
        misses = wrongAnswers.map { Miss($0, doerRowName: doerRowName) }
        byQuestion = Self.byQuestion(of: run.answers)
        vocabulary = Self.vocabulary(of: run.answers)
        dayStreak = try? readDayStreak()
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
        }.sorted(by: CategoryAccuracy.isWeaker)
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
}
