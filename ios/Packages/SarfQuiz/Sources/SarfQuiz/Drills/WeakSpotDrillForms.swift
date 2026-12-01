// Which forms a weak-spot drill draws from: the spot's alone, or the spot's beside the forms played.

// CHOICE: drawing beside the forms played is a case of its own, not a flag.
/// Which forms a weak-spot drill draws its words from.
///
///     spotFormAlone            voice · VII   Form VII words
///     spotFormAndFormsPlayed   form · VII    Form VII beside every form played: "which form?" needs two
///
/// Used by: JudgementCategoryInForm.drillForms (each category's),
/// JudgementCategoryInForm.drillPlan (reads it).
enum WeakSpotDrillForms: Hashable, Sendable {
    /// The spot's form and no other.
    case spotFormAlone
    /// The spot's form and every other form the student has played.
    case spotFormAndFormsPlayed
}
