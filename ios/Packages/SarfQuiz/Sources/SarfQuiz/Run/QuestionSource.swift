// How a run gets its questions: all drawn at the start, drawn one at a time, or given.

// CHOICE: the case says whether the run is endless; it is never read off the
// plan's length, because Drill these again after an endless session is a run of
// a set length whose plan says endless.
/// Where a run's questions come from, and so whether it has a set length.
///
///     drawnAtStart      Practice for 10 questions, a Home drill, Same setup again after either
///     drawnOneAtATime   Practice endless, Same setup again after it
///     given             Drill these again
///
/// Used by: QuizRun (its length, and where an endless run's next question comes
/// from).
enum QuestionSource: Sendable {
    /// Every question drawn from the pool when the run began, as many as the
    /// plan asks or the pool gives. No card of the run asks a row in
    /// `droppedForSession`.
    case drawnAtStart(droppedForSession: Set<ParseAxis>)

    /// Drawn one at a time, each when the one before it is answered, until the
    /// student ends the run or the pool runs dry.
    case drawnOneAtATime(QuestionStream)

    /// Given, and asked exactly as they were: the same options, in the same
    /// order.
    case given
}
