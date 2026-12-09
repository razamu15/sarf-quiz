// The words Home writes that the glossary doesn't have, kept apart from the views so they can be tested without drawing anything.

import Foundation

/// Home's own sentences and labels. The drills' names are the glossary's.
///
/// Used by: the Home screen and its sections; HomeWordingTests.
enum HomeWording {
    // MARK: Quick practice

    static let quickPracticeTitle = "Quick practice"
    static let quickPracticeLine = "Pick a set of verbs, then press Start."
    static let start = "Start"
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
