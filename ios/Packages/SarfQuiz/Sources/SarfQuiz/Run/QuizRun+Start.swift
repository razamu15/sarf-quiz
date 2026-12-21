// The two ways a session begins: drawing its questions from a pool, or asking the questions it is given.

import Foundation

extension QuizRun {
    /// A session that draws its questions from `pool`: all of them now for a set
    /// length, or one at a time for endless. Its parse cards ask the doer as
    /// `doerQuestionStyle` says. It tells the recorder it has begun. Nil when the
    /// pool gives no question.
    ///
    ///     first-open pool, fixed(10), as custom, pronoun   →   ten parse cards now, the first on screen
    ///     the same plan endless, as endless                 →   one card; the next is drawn when it is checked
    ///     the same, genderPersonNumber                      →   cards asking Gender, Person and Number
    ///
    /// Used by: the quiz cover's run starter, for Practice's Start (custom,
    /// endless), Home's drills (preset) and mix (coveredMix), Same setup again (replay) and the stats'
    /// Drill these now (drillTheWeakSpot).
    public static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind,
                             doerQuestionStyle: DoerQuestionStyle,
                             recorder: any SessionRecorder, random: some RandomSource,
                             now: @escaping () -> Date) -> QuizRun? {
        // What started the session and its plan's length go together; a pair that doesn't is a mistake in the caller.
        switch (sessionKind, pool.plan.length) {
        case (.drillTheMisses, _):
            preconditionFailure("Drill these again asks the questions it is given, and draws none")
        case (.custom, .endless), (.preset, .endless), (.coveredMix, .endless),
             (.drillTheWeakSpot, .endless):
            preconditionFailure("a \(sessionKind.rawValue) session has a set length, but its plan is endless")
        case (.endless, .fixed):
            preconditionFailure("an endless session's plan has a set length")
        case (.custom, .fixed), (.preset, .fixed), (.coveredMix, .fixed), (.drillTheWeakSpot, .fixed),
             (.endless, .endless), (.replay, _):
            break
        }

        var stream = QuestionStream(random: random)
        switch pool.plan.length {
        case .fixed(let count):
            let questions = drawnAtStart(count, from: pool, doerQuestionStyle: doerQuestionStyle, using: &stream)
            // A pool that gives no question starts no session.
            if questions.isEmpty { return nil }
            return begin(sessionKind, pool: pool, doerQuestionStyle: doerQuestionStyle,
                         source: .drawnAtStart(droppedForSession: stream.droppedForSession),
                         questions: questions, recorder: recorder, now: now)
        case .endless:
            guard let first = stream.next(from: pool, doerQuestionStyle: doerQuestionStyle) else { return nil }
            return begin(sessionKind, pool: pool, doerQuestionStyle: doerQuestionStyle,
                         source: .drawnOneAtATime(stream), questions: [first], recorder: recorder, now: now)
        }
    }

    /// A session of the questions given, asked exactly as they were, saved as
    /// drillTheMisses with the pool's plan. It keeps the doer style of the session
    /// they came from, for its own Same setup again. It tells the recorder it has
    /// begun.
    ///
    ///     the تَنْصُرُ card and the يَنْصُرَ question missed   →   those two, the same options in the same order
    ///
    /// Used by: QuizCover.drillAgain, through its run starter; the debug history seeder.
    public static func start(asking questions: [Question], from pool: WordPool,
                             doerQuestionStyle: DoerQuestionStyle,
                             recorder: any SessionRecorder, now: @escaping () -> Date) -> QuizRun {
        // Drill these again shows only after a miss, so an empty list is a mistake in the caller.
        precondition(!questions.isEmpty, "a session was asked to ask no questions")
        return begin(.drillTheMisses, pool: pool, doerQuestionStyle: doerQuestionStyle, source: .given,
                     questions: questions, recorder: recorder, now: now)
    }

    /// Up to `count` questions from the stream, as many as it gives. If the stream
    /// drops a row on the way, all of them are drawn again without it, so no card
    /// of the run asks a row the bar says is gone.
    ///
    ///     ten asked, Voice dropped at the sixth   →   ten drawn again, none asking Voice
    ///
    /// Used by: start(drawingFrom:as:doerQuestionStyle:recorder:random:now:), for a set length.
    private static func drawnAtStart(_ count: Int, from pool: WordPool, doerQuestionStyle: DoerQuestionStyle,
                                     using stream: inout QuestionStream) -> [Question] {
        // CHOICE: drawn again until a whole pass drops nothing new, so a second row
        // dropped while drawing again is gone from every card too.
        while true {
            let droppedBefore = stream.droppedForSession
            var questions: [Question] = []
            while questions.count < count,
                  let question = stream.next(from: pool, doerQuestionStyle: doerQuestionStyle) {
                questions.append(question)
            }
            if stream.droppedForSession == droppedBefore { return questions }
            // The cards thrown away were never asked, so none of them counts as recent.
            stream = QuestionStream(droppedForSession: stream.droppedForSession, recentQuestions: [],
                                    random: stream.random)
        }
    }

    /// A run with its first question on screen, nothing picked and nothing
    /// answered, whose recorder has been told it began.
    ///
    /// Used by: the two starts above.
    private static func begin(_ sessionKind: SessionKind, pool: WordPool, doerQuestionStyle: DoerQuestionStyle,
                              source: QuestionSource, questions: [Question], recorder: any SessionRecorder,
                              now: @escaping () -> Date) -> QuizRun {
        guard let first = questions.first else { preconditionFailure("a run begins with a question") }
        let run = QuizRun(sessionKind: sessionKind, pool: pool, doerQuestionStyle: doerQuestionStyle, source: source,
                          questions: questions, currentIndex: 0, submission: Submission(blankFor: first.response),
                          answers: [], endedAt: nil, recorder: recorder, now: now)
        // FUTURE FIX, saved doer style: the recorder is told the plan and not the doer
        // style, so history keeps it only in each answer's rows. A replay from history
        // that should ask as the session did needs it saved with the session.
        recorder.open(sessionKind, plan: pool.plan, startedAt: now())
        return run
    }
}
