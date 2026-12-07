// How a disabled segment of a segmented row is drawn.

/// How a disabled segment looks. Both are faint; a screen asks for the strike
/// when the option does not exist for what is shown, rather than being off for now.
///
///     maʿrūf | majhūl, struck through      a verb with no majhūl
///
/// Used by: Segment and SegmentedRow; Tables' voice row asks for `.struckThrough`.
public enum DisabledSegmentLook: CaseIterable, Sendable {
    /// The label turns faint.
    case faint
    /// The label turns faint and is struck through.
    case struckThrough
}
