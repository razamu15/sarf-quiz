// How an accuracy bar row's parts sit on one line: the label, the track, the percentage and a chevron.

import SwiftUI

/// Lays out an accuracy bar row's label, track, percentage and, when it opens, chevron on one
/// line, in that order, `spacing` apart. The label column is as wide as its widest label wants,
/// but never wider than `labelShare` of the row and never so wide that the track is left less
/// than `minimumTrackWidth`; a label wider than its column wraps. The track takes what is
/// left, and the parts are centred on the line, which is as tall as the tallest of them.
///
///     AccuracyBarRowLayout(spacing: Midad.space3) { labelColumn; track; percentColumn; chevron }
///
/// CHOICE: 45% for the label, so a long label wraps to two lines before the track is squeezed
/// to a stub.
///
/// Used by: AccuracyBarRow, in its one-line arrangement; AccuracyBarTests.
struct AccuracyBarRowLayout: Layout {
    let spacing: CGFloat
    /// The most of the row's width the label column may take.
    var labelShare: CGFloat = 0.45
    /// The least the track is left, if the label and the percentage allow it.
    var minimumTrackWidth: CGFloat = 48

    /// The widths of the label column and the track, and the height of the line, for a row
    /// `width` wide.
    private struct Measure {
        let labelWidth: CGFloat
        let trackWidth: CGFloat
        let height: CGFloat
    }

    // The parts are, in order: the label column, the track, the percentage and, when the row
    // opens, the chevron.
    private func measure(_ subviews: Subviews, width: CGFloat) -> Measure {
        let label = subviews[0]
        let percentAndChevron = subviews.dropFirst(2)
        let fixedWidth = percentAndChevron.map { $0.sizeThatFits(.unspecified).width }.reduce(0, +)
        let gaps = spacing * CGFloat(subviews.count - 1)
        let labelWantsWidth = label.sizeThatFits(.unspecified).width
        let leavingTheTrack = width - fixedWidth - gaps - minimumTrackWidth
        let labelWidth = max(0, min(labelWantsWidth, labelShare * width, leavingTheTrack))
        let trackWidth = max(0, width - fixedWidth - gaps - labelWidth)
        let heights = [label.sizeThatFits(ProposedViewSize(width: labelWidth, height: nil)).height,
                       subviews[1].sizeThatFits(ProposedViewSize(width: trackWidth, height: nil)).height]
            + percentAndChevron.map { $0.sizeThatFits(.unspecified).height }
        return Measure(labelWidth: labelWidth, trackWidth: trackWidth, height: heights.max() ?? 0)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        // With no width to fit (a row on its own), as wide as its parts want.
        let width = proposal.width ?? wantedWidth(subviews)
        return CGSize(width: width, height: measure(subviews, width: width).height)
    }

    /// The width a row wants when nobody proposes one: the label's, a minimal track, the rest.
    private func wantedWidth(_ subviews: Subviews) -> CGFloat {
        let wanted = subviews.enumerated().map { index, subview in
            index == 1 ? minimumTrackWidth : subview.sizeThatFits(.unspecified).width
        }
        return wanted.reduce(0, +) + spacing * CGFloat(subviews.count - 1)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let measured = measure(subviews, width: bounds.width)
        var x = bounds.minX
        for (index, subview) in subviews.enumerated() {
            let width: CGFloat
            switch index {
            case 0:  width = measured.labelWidth
            case 1:  width = measured.trackWidth
            default: width = subview.sizeThatFits(.unspecified).width
            }
            subview.place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading,
                          proposal: ProposedViewSize(width: width, height: nil))
            x += width + spacing
        }
    }
}
