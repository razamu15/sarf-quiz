// Home's stats card: streak, this week and accuracy, and the weakest question under them.

import SwiftUI

/// Three numbers in tabular figures (day streak, this week, accuracy) and, under a
/// hairline, the weakest question with its accuracy and a meter. Before any history
/// one line replaces it all. It only shows: nothing in it takes a tap.
///
///     StatStrip(streak: StatFigure("5", label: "day streak"),
///               thisWeek: StatFigure("86", label: "this week"),
///               accuracy: StatFigure("71%", label: "accuracy"),
///               weakest: nil)
///     StatStrip(noHistory: "No drills yet", explanation: "Your streak, …")
///
/// CHOICE: two inits over one internal state, so the empty strip cannot carry a
/// weakest row or a number.
///
/// Used by: HomeStatsSection (Home's stats), the gallery's PracticeHomeBench, and
/// StatStripTests.
public struct StatStrip: View {
    /// The state the init made: history, or none yet.
    ///
    /// Used by: StatStrip's body; StatStripTests, to check each init.
    let content: StatStripContent

    /// The strip with history.
    ///
    /// - Parameter weakest: the weakest question, or nil while no question has enough
    ///   answers to say; the row is then not drawn.
    public init(streak: StatFigure, thisWeek: StatFigure, accuracy: StatFigure, weakest: WeakestQuestion?) {
        self.content = .history(streak: streak, thisWeek: thisWeek, accuracy: accuracy, weakest: weakest)
    }

    /// The strip before the first drill: `No drills yet`, and a line under it.
    public init(noHistory title: String, explanation: String) {
        self.content = .noHistory(title: title, explanation: explanation)
    }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space3) {
            switch content {
            case .history(let streak, let thisWeek, let accuracy, let weakest):
                // Three equal columns, 8pt apart.
                HStack(alignment: .top, spacing: Midad.space2) {
                    figure(streak)
                    figure(thisWeek)
                    figure(accuracy)
                }
                if let weakest {
                    weakestRow(weakest)
                }
            case .noHistory(let title, let explanation):
                VStack(alignment: .leading, spacing: 2) {
                    Text(title.bidiIsolated)
                        // CHOICE: `numeral` (32/38), as the numbers it stands in for; the
                        // design sets it at 28/32.
                        .typeStyle(.numeral)
                        .foregroundStyle(Midad.ink)
                    Text(explanation.bidiIsolated)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
        .environment(\.layoutDirection, .leftToRight)
    }

    private func figure(_ stat: StatFigure) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(stat.figure.bidiIsolated)
                // CHOICE: `numeral` (32/38, tabular), the style for stat numbers; the
                // design sets them at 28/32.
                .typeStyle(.numeral)
                .foregroundStyle(Midad.ink)
            Text(stat.label.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func weakestRow(_ weakest: WeakestQuestion) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            // CHOICE: the heading is a section label in sentence case, as the type
            // tokens ask; the design sets it in tracked capitals at 10pt.
            SectionLabel(weakest.heading)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(weakest.question.bidiIsolated)
                    // CHOICE: `headline` (17/600), the nearest style; the design sets
                    // the name at 15/600, which no style holds.
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                Text(weakest.accuracyText.bidiIsolated)
                    .typeStyle(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Midad.inkMuted)
            }
            Meter(weakest.accuracy, weight: .light)
                .padding(.top, 2)
        }
        // 12pt under the hairline that parts it from the numbers.
        .padding(.top, Midad.space3)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Midad.line)
                .frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews

#Preview("StatStrip · with the weakest question", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.statsWithWeakest.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("StatStrip · too few answers for a weakest", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.statsWithoutWeakest.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("StatStrip · no drills yet", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.statsBeforeTheFirstDrill.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("StatStrip · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.statsWithWeakest.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("StatStrip · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.statsWithWeakest.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
