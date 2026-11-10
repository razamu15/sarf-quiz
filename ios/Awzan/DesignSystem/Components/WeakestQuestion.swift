// The stat strip's second row: the question a student gets wrong most, and how often they get it right.

/// The weakest question, as the stat strip's second row shows it: a heading, the
/// question's name, its accuracy in words, and the same accuracy as a fraction for
/// the meter.
///
///     WeakestQuestion(heading: "Weakest question", question: "Iʿrāb",
///                     accuracyText: "58% of 40 answers", accuracy: 0.58)
///
/// CHOICE: the screen passes the accuracy twice, as words and as a fraction, both
/// worked out from the same counts; the strip formats nothing.
///
/// Used by: StatStrip; HomeStatsSection, which makes Home's; the gallery's
/// PracticeHomeBench; and StatStripTests, HomeStatsSectionTests.
public struct WeakestQuestion: Equatable, Sendable {
    /// The row's heading: `Weakest question`.
    public let heading: String
    /// The question's name: `Iʿrāb`, `Who the doer is`.
    public let question: String
    /// Its accuracy and how many answers that is from: `58% of 40 answers`.
    public let accuracyText: String
    /// The same accuracy, 0 to 1, which fills the meter.
    public let accuracy: Double

    public init(heading: String, question: String, accuracyText: String, accuracy: Double) {
        self.heading = heading
        self.question = question
        self.accuracyText = accuracyText
        self.accuracy = accuracy
    }
}
