// One count of a Practice setup: the words its plan admits, what they are worth asking, and how many questions that makes.

// CHOICE: a count keeps the pool it walked, so Start plays the words the setup
// bar counted, with no second walk.
/// One count of a Practice setup: the pool its plan admits, what that pool is
/// worth asking, and how many questions it gives. The setup bar shows the last
/// one that landed, until the next lands.
///
///     plan           identify · madi, mudari · malum · raf · I, II, X · salim · 10
///     pool           50 verbs, 1,400 cells
///     relevance      parseCard   live form · tense · doer   retired mood · voice
///     questionCount  words(1400)                            "≈ 1,400 words"
///
/// Used by: the counter (it makes one for each count), the Practice model (it
/// shows the last one, and Start plays its pool), the setup bar (the count, the
/// ticks, the retired lines, and whether Start is enabled).
public struct CountedSetup: Sendable {
    /// The words the plan admits, found in one walk.
    public let pool: WordPool
    /// What the student had chosen when this count was made. The Practice model
    /// compares it with the choice now to tell whether the count is current.
    public let doerQuestionChoice: DoerQuestionChoice
    /// How the card this count read asks the doer, as the choice resolved for this
    /// pool: one pronoun row, or Gender, Person and Number.
    public let doerQuestionStyle: DoerQuestionStyle
    /// What the pool is worth asking, with nothing dropped, for a card that asks
    /// the doer as `doerQuestionStyle` says.
    public let relevance: Relevance
    /// How many questions the pool gives, in the unit the setup bar names.
    public let questionCount: QuestionCount

    // CHOICE: internal. The counter makes a count from the pool it walked; tests
    // make one by hand.
    init(pool: WordPool, doerQuestionChoice: DoerQuestionChoice, doerQuestionStyle: DoerQuestionStyle,
         relevance: Relevance, questionCount: QuestionCount) {
        self.pool = pool
        self.doerQuestionChoice = doerQuestionChoice
        self.doerQuestionStyle = doerQuestionStyle
        self.relevance = relevance
        self.questionCount = questionCount
    }

    // CHOICE: a count says which plan it counted, read off its pool. The Practice
    // model shows a count only while that plan is still the draft's.
    /// The plan this count was made from, its length included.
    ///
    /// Used by: the Practice model (a count that lands after the draft has moved
    /// on is dropped), Start (the plan the quiz runs).
    public var plan: QuizPlan { pool.plan }

    // CHOICE: read off the count, not the live kinds. Write the word is always
    // live, yet a setup with no words gives no question.
    /// Whether the setup gives no question at all: its pool has no word, or
    /// nothing in it is worth asking.
    ///
    ///     Write the word · no tense ticked     questions(0)   empty
    ///
    /// Used by: the setup bar ("Nothing — widen the selection", Start disabled),
    /// Start.
    public var isEmpty: Bool {
        switch questionCount {
        case .words(let count), .questions(let count): return count == 0
        }
    }
}
