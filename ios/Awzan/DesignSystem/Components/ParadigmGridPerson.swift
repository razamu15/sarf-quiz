// The grammatical person a row of the paradigm grid is in: third, second or first.

/// Whose forms a row holds: the third person (he, she), the second ("you") or the first
/// (I, we).
///
///     هُوَ هُمَا هُمْ   →   .third
///
/// CHOICE: it is the grid's own type, not the engine's, so the design system names no
/// domain type.
///
/// Used by: ParadigmGridRow, which declares one; ParadigmGridLayout, for where a heavier
/// rule falls and which rows a label spans; ParadigmGridRowHeads, which words each.
public enum ParadigmGridPerson: CaseIterable, Equatable, Hashable, Sendable {
    /// غَائِب: he and she.
    case third
    /// مُخَاطَب: the two "you" rows.
    case second
    /// مُتَكَلِّم: I and we.
    case first
}
