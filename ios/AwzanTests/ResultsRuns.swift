// Quiz runs drawn from real pools with a seeded source and played to the end, for the Results model's tests.

import Foundation
import SarfCore
import SarfQuiz
import Testing

/// 21:30:00 UTC on 4 Nov 2026, the clock every drawn run reads.
private let nineThirty = Date(timeIntervalSince1970: 1_793_827_800)

/// A plan of each quiz type over sound verbs, a run drawn from one, and how to
/// answer the question on screen right or wrong.
///
/// Used by: ResultsModelTests.
@MainActor
enum ResultsRuns {
    /// Break down the word over Forms I and X, past and present, both voices, marfūʿ.
    ///
    /// Used by: ResultsModelTests.
    static func parsePlan(_ length: QuizPlan.Length) -> QuizPlan {
        QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf],
                 forms: [.i, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
    }

    /// Write the word in Form I, past and present active, marfūʿ and manṣūb.
    ///
    /// Used by: ResultsModelTests.
    static func writePlan(_ length: QuizPlan.Length) -> QuizPlan {
        QuizPlan(quizType: .produce, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf, .nasb],
                 forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
    }

    /// Match the meaning in Form I, past and present active, in all three moods.
    ///
    /// Used by: ResultsModelTests.
    static func meaningPlan(_ length: QuizPlan.Length) -> QuizPlan {
        QuizPlan(quizType: .fromMeaning, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf, .nasb, .jazm],
                 forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
    }

    /// A run drawn from `plan`'s pool with a seeded source, telling a recorder
    /// that keeps nothing.
    ///
    /// Used by: ResultsModelTests.
    static func drawn(_ plan: QuizPlan, as sessionKind: SessionKind, seed: UInt64) throws -> QuizRun {
        let pool = WordPool(plan: plan, lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
        return try #require(QuizRun.start(drawingFrom: pool, as: sessionKind, recorder: NoHistoryRecorder(),
                                          random: SeededRandomSource(seed: seed), now: { nineThirty }))
    }

    /// Answers the question on screen and checks it. Right picks every right
    /// option or chip, or types the accepted word. Wrong picks the first wrong
    /// option, or types the accepted word short of its last letter; a wrong parse
    /// card is wrong on its first row alone.
    ///
    ///     يَنْصُرَ, wrong   →   typed يَنْصُ
    ///
    /// Used by: play(_:right:), ResultsModelTests.
    static func answer(_ run: QuizRun, right: Bool) throws {
        switch run.currentQuestion.response {
        case .choice(_, let options):
            let picked = right ? options.filter(\.isCorrect) : [try #require(options.first { !$0.isCorrect })]
            for option in picked { run.pick(option.key) }
        case .typed(let acceptedWord):
            run.enterText(right ? acceptedWord : String(acceptedWord.dropLast()))
        case .parse(let rows):
            for (index, row) in rows.enumerated() {
                if index == 0 && !right {
                    let wrongChip = try #require(row.options.first { !$0.isCorrect }, "the \(row.axis) row has no wrong chip")
                    run.pick(wrongChip.key, in: row.axis)
                } else {
                    for key in row.correctKeys { run.pick(key, in: row.axis) }
                }
            }
        }
        run.check()
    }

    /// Answers every question of a set-length run, each right or wrong as `right`
    /// says for its place, then ends the run as See results does.
    ///
    ///     right: { $0.isMultiple(of: 2) }   →   the first right, the second wrong, …
    ///
    /// Used by: ResultsModelTests.
    static func play(_ run: QuizRun, right: (Int) -> Bool) throws {
        while true {
            try answer(run, right: right(run.answers.count))
            guard run.hasNext else { break }
            run.advance()
        }
        run.end(.finished)
    }
}
