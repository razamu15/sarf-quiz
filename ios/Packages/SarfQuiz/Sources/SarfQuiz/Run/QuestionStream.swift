// Where a run draws its questions from, one at a time: what the session stopped asking, what it asked lately, and its random source.

/// What drawing questions from a pool remembers between one question and the
/// next: the parse rows the session has stopped asking, the questions asked
/// lately so none comes back too soon, and the source of every random pick.
///
///     droppedForSession   []                    nothing dropped
///     recentQuestions     parse · نصر I present active marfūʿ 3fs, …   at most 30, oldest first
///     random              the system's generator; a seeded one in tests
///
/// It holds values only, so the drawing can move off the main thread with the
/// pool if a measurement ever says it must.
///
/// Used by: QuizRun (draws a run of a set length at its start, and an endless
/// run's questions one at a time).
struct QuestionStream: Sendable {
    /// The parse rows this session no longer asks: no word fitted them and every
    /// other live row. Relevance retires each one for the rest of the session.
    var droppedForSession: Set<ParseAxis>

    /// The questions handed out lately, oldest first, at most
    /// `recentQuestionLimit`. A draw that matches one of them is drawn again.
    var recentQuestions: [RecentQuestion]

    /// Where every random pick of every draw comes from: the kind, the word,
    /// each option and its place.
    var random: any RandomSource

    // CHOICE: the two numbers are data, beside what they limit.
    /// How many recent questions a new one must differ from.
    ///
    /// Used by: QuestionStream's next question.
    static let recentQuestionLimit = 30

    /// How many draws in a row may find nothing new before the pool counts as
    /// dry. When every one of them found no word that fits every live parse row,
    /// a row is dropped instead.
    ///
    /// Used by: QuestionStream's next question.
    static let failuresBeforeGivingUp = 250
}
