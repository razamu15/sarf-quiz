// One chip of the comparison's editor: what it names, and what a tap writes.

/// A choice for one axis of the right chart. Most rows start with "Same", which
/// writes nil; the others write their value.
///
///     Same      value nil,     named nil
///     majhūl    value majhūl,  named majhūl
///
/// When the left has no mood and the right is the present, nil is the marfūʿ, so
/// that chip names marfūʿ and writes nil.
///
/// Used by: ComparisonEditorRows, and the editor's chips.
struct ComparisonAxisChoice<Value: Hashable>: Identifiable, Hashable {
    /// What a tap writes into the delta. Nil puts the axis back to the left's.
    let value: Value?
    /// What the chip names. Nil names it "Same".
    let named: Value?
    let isSelected: Bool

    var id: Value? { value }
}
