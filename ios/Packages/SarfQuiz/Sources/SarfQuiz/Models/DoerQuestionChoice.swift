// What the student picked for how a parse card asks the doer: a fixed way, or the setup decides.

/// The student's choice of how a parse card asks the doer. A run and a count hold the
/// resolved `DoerQuestionStyle`, never this.
///
///     decidedBySetup       Auto: the full pronoun when the card asks three or more things, else split
///     pronoun              always the full pronoun
///     genderPersonNumber   always Gender · Person · Number
///
/// The raw values are saved in the app's settings; the last two are the ones
/// `DoerQuestionStyle` has always written.
///
/// Used by: the app's setting, the Practice model and the counter (a count keeps the
/// choice it was made for), the app's quiz opening (resolves it for a pool).
public enum DoerQuestionChoice: String, CaseIterable, Codable, Sendable {
    case decidedBySetup
    case pronoun
    case genderPersonNumber

    /// How many live rows the card that asks the doer by pronoun needs before Auto
    /// asks the full pronoun. The pronoun row counts as one of them.
    public static let fewestRowsForTheFullPronoun = 3

    /// The style a pool is asked in under this choice.
    ///
    ///     decidedBySetup, Form · Tense · Pronoun             3 rows    .pronoun
    ///     decidedBySetup, Form · Pronoun                     2 rows    .genderPersonNumber
    ///     decidedBySetup, Form · Tense · Voice · Pronoun     4 rows    .pronoun
    ///     genderPersonNumber, any pool                                 .genderPersonNumber
    ///
    /// Used by: the counter (each count), the app's quiz opening (each session and drill).
    public func resolved(for pool: WordPool) -> DoerQuestionStyle {
        switch self {
        case .pronoun:
            return .pronoun
        case .genderPersonNumber:
            return .genderPersonNumber
        case .decidedBySetup:
            switch Relevance(of: pool, droppedForSession: [], doerQuestionStyle: .pronoun) {
            case .parseCard(let live, _):
                return live.count >= Self.fewestRowsForTheFullPronoun ? .pronoun : .genderPersonNumber
            case .questionKinds:
                // Not a parse card: it has no doer row, so its style plays no part.
                return .pronoun
            }
        }
    }
}
