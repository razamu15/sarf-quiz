// The "differing rows only" tick on the comparison bar: a box and words that flip a binding.

import SwiftUI

/// The answering chip's many-row look (a box before the words, gold once ticked), so it reads
/// as the checkbox it is and not as a system switch.
///
/// Used by: ComparisonBar; ComparisonBarTests.
struct ComparisonDifferingOnlyTick: View {
    private let label: String
    private let isTicked: Binding<Bool>

    init(label: String, isTicked: Binding<Bool>) {
        self.label = label
        self.isTicked = isTicked
    }

    /// What a tap does: ticked becomes unticked and the other way round.
    ///
    /// Used by: the chip's action; ComparisonBarTests.
    func flip() { isTicked.wrappedValue.toggle() }

    var body: some View {
        Chip(ChipLabel(english: label), answer: isTicked.wrappedValue ? .picked : .untouched, picking: .many) { flip() }
    }
}
