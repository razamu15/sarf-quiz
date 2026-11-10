// The two ways a session begins: drawing its questions from a pool, or asking the questions it is given.

import Foundation

extension QuizRun {
    /// A session that draws its questions from `pool`: all of them now for a set
    /// length, or one at a time for endless. It tells the recorder it has begun.
    /// Nil when the pool gives no question.
    ///
    ///     first-open pool, fixed(10), as custom     →   ten parse cards now, the first on screen
    ///     the same plan endless, as endless          →   one card; the next is drawn when it is checked
    ///
    /// Used by: the quiz cover's run starter, for Practice's Start (custom,
    /// endless), Home's drills (preset) and Same setup again (replay).
    public static func start(drawingFrom pool: WordPool, as sessionKind: SessionKind,
                             recorder: any SessionRecorder, random: some RandomSource,
                             now: @escaping () -> Date) -> QuizRun? {
        // What started the session and its plan's length go together; a pair that doesn't is a mistake in the caller.
        switch (sessionKind, pool.plan.length) {
        case (.drillTheMisses, _):
            preconditionFailure("Drill these again asks the questions it is given, and draws none")
        case (.custom, .endless), (.preset, .endless):
            preconditionFailure("a \(sessionKind.rawValue) session has a set length, but its plan is endless")
        case (.endless, .fixed):
            preconditionFailure("an endless session's plan has a set length")
        case (.custom, .fixed), (.preset, .fixed), (.endless, .endless), (.replay, _):
            break
        }

        var stream = QuestionStream(random: random)
        switch pool.plan.length {
        case .fixed(let count):
            let questions = drawnAtStart(count, from: pool, using: &stream)
            // A pool that gives no question starts no session.
            if questions.isEmpty { return nil }
            return begin(sessionKind, pool: pool, source: .drawnAtStart(droppedForSession: stream.droppedForSession),
                         questions: questions, recorder: recorder, now: now)
        case .endless:
            guard let first = stream.next(from: pool) else { return nil }
            return begin(sessionKind, pool: pool, source: .drawnOneAtATime(stream),
                         questions: [first], recorder: recorder, now: now)
        }
    }

    /// A session of the questions given, asked exactly as they were, saved as
    /// drillTheMisses with the pool's plan. It tells the recorder it has begun.
    ///
    ///     the تَنْصُرُ card and the يَنْصُرَ question missed   →   those two, the same options in the same order
    ///
    /// Used by: the quiz cover's Drill these again, through its run starter.
    public static func start(asking questions: [Question], from pool: WordPool,
                             recorder: any SessionRecorder, now: @escaping () -> Date) -> QuizRun {
        // Drill these again shows only after a miss, so an empty list is a mistake in the caller.
        precondition(!questions.isEmpty, "a session was asked to ask no questions")
        return begin(.drillTheMisses, pool: pool, source: .given, questions: questions, recorder: recorder, now: now)
    }

    /// Up to `count` questions from the stream, as many as it gives. If the stream
    /// drops a row on the way, all of them are drawn again without it, so no card
    /// of the run asks a row the bar says is gone.
    ///
    ///     ten asked, Voice dropped at the sixth   →   ten drawn again, none asking Voice
    ///
    /// Used by: start(drawingFrom:as:recorder:random:now:), for a set length.
    private static func drawnAtStart(_ count: Int, from pool: WordPool,
                                     using stream: inout QuestionStream) -> [Question] {
        // CHOICE: drawn again until a whole pass drops nothing new, so a second row
        // dropped while drawing again is gone from every card too.
        while true {
            let droppedBefore = stream.droppedForSession
            var questions: [Question] = []
            while questions.count < count, let question = stream.next(from: pool) {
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
    private static func begin(_ sessionKind: SessionKind, pool: WordPool, source: QuestionSource,
                              questions: [Question], recorder: any SessionRecorder,
                              now: @escaping () -> Date) -> QuizRun {
        guard let first = questions.first else { preconditionFailure("a run begins with a question") }
        let run = QuizRun(sessionKind: sessionKind, pool: pool, source: source, questions: questions,
                          currentIndex: 0, submission: Submission(blankFor: first.response), answers: [],
                          endedAt: nil, recorder: recorder, now: now)
        recorder.open(sessionKind, plan: pool.plan, startedAt: now())
        return run
    }
}
