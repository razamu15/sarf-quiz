// One quiz session from its first question to its last answer: what it asks, what was answered, and what started it.

import Foundation
import Observation

// CHOICE: an observed class here in SarfQuiz, on the main actor. Observation is
// not SwiftUI, and the Quiz and Results screens' models read the same run.
/// One session of the quiz, from its first question to its last answer. The
/// Quiz screen's model reads it and calls it; Results reads it once it is over.
///
///     sessionKind         custom
///     pool                sound verbs · I, II, X · past and present active marfūʿ · 1,400 cells · 10 asked
///     doerQuestionStyle   pronoun
///     source              drawnAtStart: all ten drawn when it began, nothing dropped
///     questions           تَنْصُرُ, كَتَبْنَا, … ten parse cards
///     currentIndex        2
///     submission          parse: form I · tense present; the doer not picked yet
///     answers             تَنْصُرُ ✕, كَتَبْنَا ✓
///     endedAt             nil
///
/// Only grade() judges an answer. The run tells its recorder each answer the
/// moment it is graded, and knows nothing of how history is kept.
///
/// Used by: the quiz cover's run starter (starts one for Practice's Start, Home's
/// drills and Results' two buttons), the quiz cover (ends it), the Quiz screen's
/// model (drives it), Results' model (reads it when it is over).
@MainActor @Observable
public final class QuizRun {
    /// What started the session. Results names the setup by it.
    public let sessionKind: SessionKind

    // CHOICE: the run keeps the pool its plan made, and reads the plan off it.
    /// The words the session draws from, and through it the plan. Same setup
    /// again starts from the same pool.
    public let pool: WordPool

    /// How the session's parse cards ask the doer, decided when it started.
    /// Same setup again and Drill these again ask it the same way.
    public let doerQuestionStyle: DoerQuestionStyle

    // CHOICE: every field an intent changes has an internal setter, so the
    // run's starts and intents, each in its own file of SarfQuiz, can set it.
    // The app only reads.
    /// Where the questions come from, and so whether the run is endless.
    var source: QuestionSource

    /// Every question drawn or given so far, in the order asked. A run of a set
    /// length has all of them from its start. An endless run draws the next one
    /// when the one on screen is answered. A run always has at least one.
    public internal(set) var questions: [Question]

    /// Where the question on screen sits in `questions`.
    public internal(set) var currentIndex: Int

    // CHOICE: the picks so far are the run's, as the Submission grade() takes,
    // so the rule that one pick replaces and many toggle has one owner.
    /// What the student has picked or typed for the question on screen, not yet
    /// checked. Once checked, it is what was graded.
    public internal(set) var submission: Submission

    /// One answer for each question checked, in the order asked.
    public internal(set) var answers: [Answer]

    /// When the session ended: Results appeared or the student quit. Nil while
    /// it goes on.
    public internal(set) var endedAt: Date?

    /// How the session ended: finished, or quit with questions left. Nil while it goes on.
    public internal(set) var ending: QuizRunEnding?

    /// Told when the session begins, of each answer the moment it is graded,
    /// and when the session ends.
    let recorder: any SessionRecorder

    // CHOICE: the run is handed a clock once; grade() and the recorder are
    // handed the dates it reads.
    /// The clock every date in the session is read from.
    let now: () -> Date

    // CHOICE: internal. A run is started from a pool or from given questions;
    // tests make one by hand.
    init(
        sessionKind: SessionKind, pool: WordPool, doerQuestionStyle: DoerQuestionStyle, source: QuestionSource,
        questions: [Question], currentIndex: Int, submission: Submission, answers: [Answer], endedAt: Date?,
        recorder: any SessionRecorder, now: @escaping () -> Date
    ) {
        self.sessionKind = sessionKind
        self.pool = pool
        self.doerQuestionStyle = doerQuestionStyle
        self.source = source
        self.questions = questions
        self.currentIndex = currentIndex
        self.submission = submission
        self.answers = answers
        self.endedAt = endedAt
        self.recorder = recorder
        self.now = now
    }
}

// What the screens read, each read off the fields above.
extension QuizRun {
    /// The plan the session draws from.
    ///
    /// Used by: Results (the setup label's quiz type), the recorder (the plan it
    /// saves).
    public var plan: QuizPlan { pool.plan }

    /// The question on screen.
    ///
    /// Used by: the Quiz screen's model (the card, the ask, the options).
    public var currentQuestion: Question { questions[currentIndex] }

    /// The answer to the question on screen, once it is checked. Nil until then.
    ///
    /// Used by: the Quiz screen's model (the option states and the answer sheet).
    public var currentAnswer: Answer? {
        currentIndex < answers.count ? answers[currentIndex] : nil
    }

    /// Whether the run goes on until the student ends it.
    ///
    /// Used by: the Quiz screen's model (the bar shows the score and End quiz), the
    /// quiz cover's finish() (only an endless run ends early).
    public var isEndless: Bool {
        switch source {
        case .drawnAtStart, .given: return false
        case .drawnOneAtATime:      return true
        }
    }

    /// How many questions the run asks. Nil for an endless run, which has no
    /// total.
    ///
    /// Used by: the Quiz screen's model (the bar's "3 of 10" and its ticks).
    public var total: Int? {
        switch source {
        case .drawnAtStart, .given: return questions.count
        case .drawnOneAtATime:      return nil
        }
    }

    /// Whether another question follows the one on screen. Read once the one
    /// on screen is answered: an endless run draws its next question then.
    ///
    /// Used by: the Quiz screen's model (Next, or See results).
    public var hasNext: Bool { currentIndex + 1 < questions.count }

    /// The words right out of the words answered.
    ///
    /// Used by: the Quiz screen's model (an endless run's ✓ and ✕), Results'
    /// score.
    public var score: QuizScore {
        QuizScore(correct: answers.count(where: \.isCorrect), answered: answers.count)
    }

    /// The parse rows the session stopped asking because no word fitted them and
    /// every other live row. A run of given questions drops none: it asks each
    /// one as it was.
    ///
    /// Used by: the Quiz screen's model (the quiz bar says which, and why).
    public var droppedForSession: Set<ParseAxis> {
        switch source {
        case .drawnAtStart(let dropped): return dropped
        case .drawnOneAtATime(let stream): return stream.droppedForSession
        case .given:                     return []
        }
    }
}
