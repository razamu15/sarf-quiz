// The column of chip groups an open Practice card holds.

import SwiftUI

/// Chip groups one under another, 20pt apart, on one left edge. Every open Practice
/// card that holds chip groups is this stack, so they are spaced alike.
///
///     ChipGroupStack {
///         ChipGroup("Verb type", sentence: "Select verb types you want to include.", hint: nil) { … }
///         ChipGroup("Form", sentence: "Select which forms you want to include.", hint: nil) { … }
///     }
///
/// Used by: ChartScope; the Practice screen's Which verbs card; ChipGroupTests.
public struct ChipGroupStack<Groups: View>: View {
    private let groups: Groups

    public init(@ViewBuilder groups: () -> Groups) {
        self.groups = groups()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space5) {
            groups
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
