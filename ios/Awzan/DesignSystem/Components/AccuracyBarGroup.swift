// A breakdown: accuracy bars stacked on one raised card, their columns lined up.

import SwiftUI

/// Bars in a raised, bordered card, `space2` apart, with one label column and one
/// percentage column so every track starts and ends together. With an action each row is a
/// button that reports its bar.
///
///     AccuracyBarGroup([formBar, tenseBar, doerBar]) { bar in open(bar.id) }
///
/// Used by: the gallery's StatsComponentsBench, and AccuracyBarTests.
public struct AccuracyBarGroup: View {
    private let bars: [AccuracyBar]
    private let action: ((AccuracyBar) -> Void)?

    /// - Parameters:
    ///   - bars: top to bottom. The screen words an empty list itself; none is drawn.
    ///   - action: when given, every row is tappable and shows a chevron.
    public init(_ bars: [AccuracyBar], action: ((AccuracyBar) -> Void)? = nil) {
        self.bars = bars
        self.action = action
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            ForEach(bars) { bar in
                AccuracyBarRow(bar, alignedWith: bars, action: action.map { act in { act(bar) } })
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Previews

#Preview("AccuracyBarGroup · six bars, with Arabic, 0% and 100%", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.barsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("AccuracyBarGroup · long labels wrap", traits: .sizeThatFitsLayout) {
    AccuracyBarGroup(StatsSamples.longLabelBars).frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("AccuracyBarGroup · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.barsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("AccuracyBarGroup · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.barsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
