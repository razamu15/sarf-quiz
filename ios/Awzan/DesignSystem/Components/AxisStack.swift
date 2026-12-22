// The column of axis groups a parse card is.

import SwiftUI

/// Axis groups one under another, 24pt apart so two missed rows' outlines never touch, on one left edge: the parse card's rows.
///
///     AxisStack {
///         AxisGroup("Tense", level: .top) { … }
///         AxisGroup("Iʿrāb", aside: .howToAnswer("select all that apply"), level: .under) { … }
///     }
///
/// CHOICE: its own small view, not a VStack each caller writes, so every parse card
/// keeps one spacing.
///
/// Used by: QuizParseAnswers, AxisGroup's previews and the gallery's AnswerBench.
public struct AxisStack<Groups: View>: View {
    private let groups: Groups

    public init(@ViewBuilder groups: () -> Groups) {
        self.groups = groups()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            groups
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
