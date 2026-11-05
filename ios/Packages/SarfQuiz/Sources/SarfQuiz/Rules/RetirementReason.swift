// Why a parse row or kind of question is not asked: the pool, or the session.

// CHOICE: a row dropped by the run during a session is retired too, with its
// own reason, so one list says everything that is not asked.
/// Why a row or kind is retired.
///
///     fewerThanTwoAnswers("only one voice reachable")   decided from the pool
///     noWordFitsEveryRow                                 dropped by the run
///
/// Used by: RetiredRule, the setup bar, the quiz bar.
public enum RetirementReason: Hashable, Sendable {
    /// The pool gives it fewer than two answers. The sentence is its rule's
    /// own, printed as it is.
    case fewerThanTwoAnswers(String)
    /// The draw kept finding no word that fits it and every other live row, so
    /// the run stopped asking it for the rest of the session.
    case noWordFitsEveryRow
}
