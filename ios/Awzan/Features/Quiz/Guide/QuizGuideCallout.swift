// One callout: what it points at, its bold line and its sentence.

/// One callout on the Quiz screen: the part it points at, a bold line, and one plain
/// sentence under it.
///
///     firstParseRow   Pick one chip in each row   Each row is one fact about the word.
///
/// Used by: QuizGuideStep (each holds one, or one per checked answer), QuizGuideWording
/// (writes them), QuizGuideLayer (draws one); QuizGuideWordingTests.
struct QuizGuideCallout: Equatable, Sendable {
    let target: QuizGuideTarget
    /// The bold line.
    let title: String
    /// The plain sentence under it.
    let line: String
}
