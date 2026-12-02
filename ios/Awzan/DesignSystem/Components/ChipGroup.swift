// A labelled row of choosing chips, with an optional line under them: one group of an open Practice card.

import SwiftUI

/// One group of choices in an open card: its label, its chips wrapping onto more
/// lines, and an optional muted line under them. Every group in Practice's open cards
/// is one, so their spacing is the same.
///
///     Verb type
///     Sound سَالِم   Doubled مُضَاعَف   …
///     Hamzated and lafīf verbs arrive in a later version.
///
///     ChipGroup("Verb type", hint: "Hamzated and lafīf verbs arrive in a later version.") {
///         Chip(ChipLabel(english: "Sound", arabic: "سَالِم"), isSelected: true) { … }
///     }
///
/// Used by: ChartScope, for its three axes; Practice's verb-type and form sections; the
/// gallery's PracticeHomeBench; and ChipGroupTests.
public struct ChipGroup<Chips: View>: View {
    private let label: String
    private let hint: String?
    private let chips: Chips

    /// - Parameter hint: a line under the chips; nil draws none.
    public init(_ label: String, hint: String?, @ViewBuilder chips: () -> Chips) {
        self.label = label
        self.hint = hint
        self.chips = chips()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(label)
            FlowLayout { chips }
            Hint(hint)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("ChipGroup · with and without a line", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheMadiAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}
