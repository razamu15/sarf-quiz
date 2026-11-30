// One row of a parse card: which axis it asks, how it is picked, and its chips in order.

/// One row of a parse card, as offered.
///
///     doer   many   he هُوَ · she هِيَ ✓ · you (m) أَنْتَ ✓ · you (f) أَنْتِ
///
/// Every reading the word's spelling admits is a right chip: تَنْصُرُ is هِيَ and
/// أَنْتَ.
///
/// Only SarfQuiz makes one.
///
/// Used by: Response.parse, the parse builder, the parse answer sheet, grade(),
/// the tips, Results' miss cards, the full-table peek (through
/// doerSlotsMarkedRight, the slots the card's rows mark right are outlined).
public struct AxisRow: Hashable, Sendable, Codable {
    public let axis: ParseAxis

    /// The axis's own rule, copied when the card was made.
    public let selectionRule: SelectionRule

    /// The chips in the order they were shown.
    public let options: [AnswerOption]

    init(axis: ParseAxis, selectionRule: SelectionRule, options: [AnswerOption]) {
        self.axis = axis
        self.selectionRule = selectionRule
        self.options = options
    }

    /// The right chips' keys, in the order shown.
    ///
    /// Used by: grade() (the set a row must match), doerSlotsMarkedRight (the
    /// slots the readings and the full-table peek name), Results' miss cards ("it
    /// is she and you (m)"), the tips and the confusion pairs (what was wanted).
    public var correctKeys: [OptionKey] {
        options.filter(\.isCorrect).map(\.key)
    }
}
