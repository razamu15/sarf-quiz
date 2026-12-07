// The words Home writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation

/// Home's own sentences and labels. The drills' names are the glossary's.
///
/// Used by: the Home screen and its sections; the Stats wording (a count and an
/// accuracy); HomeWordingTests.
enum HomeWording {
    static let screenTitle = "Abwab"

    /// The one sentence under the wordmark.
    static let tagline = "The easiest way to learn ṣarf"

    // MARK: Quick practice

    static let quickPracticeTitle = "Quick practice"
    static let quickPracticeLine = "Pick a set of verbs, then press Start."
    static let start = "Start"

    // MARK: Counts and accuracy

    // FUTURE FIX, shared number wording: only the Stats wording writes counts and
    // percentages now. These three belong in a wording file both can own.
    /// A count with a thousands comma: `1,204`.
    ///
    /// Used by: the Stats wording, for its tiles, lines and counts.
    static func count(_ count: Int) -> String {
        count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    /// An accuracy in whole percent, a half rounded up: 24 of 25 is 96, 1 of 8 is 13.
    ///
    /// Used by: percent(_:); the Stats map's figures.
    static func wholePercent(_ accuracy: Accuracy) -> Int {
        (accuracy.correct * 200 + accuracy.answered) / (accuracy.answered * 2)
    }

    /// An accuracy in whole percent with its sign: `71%`.
    ///
    /// Used by: the Stats wording, for its accuracy tile, lines and map.
    static func percent(_ accuracy: Accuracy) -> String {
        "\(wholePercent(accuracy))%"
    }
}

extension HomeDestination {
    /// The title of the row that leads here.
    ///
    ///     practice   Build your own quiz
    ///     stats      See my weak spots
    ///
    /// Used by: the Home destinations section.
    var title: String {
        switch self {
        case .practice: "Build your own quiz"
        case .tables:   "Look up a verb"
        case .stats:    "See my weak spots"
        }
    }
}

extension HomeModel.CannotStartReason {
    /// Why Start is off, in one line under it.
    ///
    /// Used by: the Quick practice section.
    var explanation: String {
        switch self {
        case .noWords:        "None of this drill's verbs can be drawn yet."
        case .gaveNoQuestion: "This drill could not make a question."
        }
    }
}

extension HomeQuote.SourceKind {
    /// The kind of source, printed before it.
    ///
    ///     quran   Qurʾān      hadith    Ḥadīth
    ///     athar   Athar       scholar   Said by
    ///
    /// Used by: the Home quote section.
    var label: String {
        switch self {
        case .quran:   "Qurʾān"
        case .hadith:  "Ḥadīth"
        case .athar:   "Athar"
        case .scholar: "Said by"
        }
    }
}
