// One chip of a parse row before Check: what it says, whether it is picked, and what a tap does.

/// One chip of a parse row, as the screen hands it over each time the card draws.
///
///     ParseChip(ChipLabel(english: "she", arabic: "هِيَ"), isPicked: true) { model.tap(…) }
///
/// CHOICE: each chip carries its own tap, so the screen ties it to the chip's key
/// and nothing here picks by position.
///
/// Used by: ParseRow, which holds a row's chips; ParseAxes, which draws them; and
/// ParseChipTests.
public struct ParseChip {
    public let label: ChipLabel
    /// Picked so far, before Check.
    public let isPicked: Bool
    public let action: () -> Void

    public init(_ label: ChipLabel, isPicked: Bool, action: @escaping () -> Void) {
        self.label = label
        self.isPicked = isPicked
        self.action = action
    }

    /// The chip's state, worked out from `isPicked` each time it draws: picked or
    /// untouched. A parse card's chips are not graded yet.
    ///
    /// Used by: ParseAxes, which draws the chip in it; ParseChipTests.
    var state: AnswerState {
        .ungraded(isPicked: isPicked)
    }
}
