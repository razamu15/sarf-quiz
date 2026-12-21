// Practice's three cards, and which one a tap leaves open.

import SarfQuiz

/// One of Practice's three cards, in the order the screen stacks them. One is open
/// at a time, or none. The third holds the chart axes, or, while the question kind is
/// derived nouns, which sit in no chart, the kinds of derived noun.
///
///     What kind of question · Which verbs · Which charts (Which derived nouns)
///
/// Used by: the Practice screen, which holds the open one; PracticeWording, for each
/// card's title and line; PracticeCardTests.
enum PracticeCard: CaseIterable, Hashable {
    case quizType
    case verbs
    case charts

    /// The card open after a tap on `tapped`: it opens and the one open closes, or it
    /// closes when it was the one open.
    ///
    ///     tap verbs, none open      verbs
    ///     tap charts, verbs open    charts
    ///     tap verbs, verbs open     none
    ///
    /// Used by: the Practice screen's cards.
    static func open(afterTapping tapped: PracticeCard, whileOpen open: PracticeCard?) -> PracticeCard? {
        tapped == open ? nil : tapped
    }

    /// The list its closed line opens; nil for the kind of question, which leaves nothing out.
    ///
    /// Used by: the Practice screen.
    var notCoveredYetTopic: NotCoveredYetTopic? {
        switch self {
        case .quizType: return nil
        case .verbs:    return .verbs
        case .charts:   return .tables
        }
    }

    // CHOICE: the closed cards drop their line while one card is open, as the design
    // draws it, so the open card's controls get the room.
    /// Whether the closed cards show their line: only while every card is closed.
    ///
    ///     none open    true
    ///     verbs open   false
    ///
    /// Used by: the Practice screen's cards.
    static func closedCardsShowTheirLine(whileOpen open: PracticeCard?) -> Bool {
        open == nil
    }
}
