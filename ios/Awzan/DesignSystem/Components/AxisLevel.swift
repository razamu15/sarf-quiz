// Whether a group of chips stands on its own, or belongs to the group above it.

/// Where an axis group sits in its stack. Iʿrāb belongs to the muḍāriʿ, so its
/// group sits under Tense, indented behind a rule, on Practice and on the parse
/// card alike.
///
///     Tense    past · present · command       top
///     ┃ Iʿrāb  marfūʿ · manṣūb · majzūm        under
///     Voice    maʿrūf · majhūl                top
///
/// CHOICE: an enum every group must give, not an `isUnder` flag that defaults to
/// false, so no group sits where it does by leaving something out.
///
/// Used by: AxisGroup, which indents an `under` group; ParseRow; QuizModel.ShownParseRow,
/// each row's level on the parse card; AxisGroupTests and ParseAxesTests.
public enum AxisLevel: CaseIterable, Sendable {
    /// A group of its own: Form, Tense, Voice, Who the doer can be.
    case top
    /// A group that belongs to the one above it: Iʿrāb, under Tense.
    case under
}
