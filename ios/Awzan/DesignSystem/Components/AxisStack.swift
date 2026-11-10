// The column of axis groups that both the chart scope and the parse card are.

import SwiftUI

/// Axis groups one under another, 16pt apart, on one left edge. Practice's chart
/// scope and the parse card are both this stack, so a student is asked a word in
/// the shape they chose its chart in.
///
///     AxisStack {
///         AxisGroup("Tense", level: .top) { … }
///         AxisGroup("Iʿrāb", note: "select all that apply", level: .under) { … }
///     }
///
/// CHOICE: its own small view, not a VStack each caller writes, so the parse card
/// and the chart scope keep one spacing.
///
/// Used by: ParseAxes, QuizParseAnswers, ChartScope, AxisGroup's previews and the
/// gallery's AnswerBench;
/// through them, ParseAxesTests and ChartScopeTests.
public struct AxisStack<Groups: View>: View {
    private let groups: Groups

    public init(@ViewBuilder groups: () -> Groups) {
        self.groups = groups()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            groups
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
