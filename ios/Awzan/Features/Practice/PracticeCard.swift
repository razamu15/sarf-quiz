// Practice's three cards, which one a tap leaves open, and whether each can be used.

import SarfQuiz

/// One of Practice's three cards, in the order the screen stacks them. One is open
/// at a time, or none.
///
///     What kind of question · Which verbs · Which charts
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

    // CHOICE: every card is written out, with no default, so a new card has to say
    // whether the draft can switch it off.
    /// Whether the card can be used for the draft as it is now. The charts card is
    /// unavailable while the question kind asks about words that sit in no chart
    /// (`PlanDraft.chartAxesApply`); the draft keeps its chart choices meanwhile.
    ///
    ///     derived nouns    charts   .unavailable(reason: "Charts do not apply to derived nouns.")
    ///     any other kind   charts   .available
    ///
    /// Used by: the Practice screen's cards; PracticeCardTests.
    static func availability(of card: PracticeCard, for draft: PlanDraft) -> DisclosureAvailability {
        switch card {
        case .quizType: return .available
        case .verbs:    return .available
        case .charts:
            return draft.chartAxesApply ? .available : .unavailable(reason: PracticeWording.chartsDoNotApplyToDerivedNouns)
        }
    }

    /// The card shown open: the one the screen holds open, unless it is unavailable,
    /// when none is.
    ///
    ///     charts held open, derived nouns   nil
    ///     charts held open, identify        charts
    ///
    /// Used by: the Practice screen, for each card's open state and for the closed
    /// cards' lines; PracticeCardTests.
    static func shownOpen(_ held: PracticeCard?, for draft: PlanDraft) -> PracticeCard? {
        guard let held, availability(of: held, for: draft).isAvailable else { return nil }
        return held
    }
}
