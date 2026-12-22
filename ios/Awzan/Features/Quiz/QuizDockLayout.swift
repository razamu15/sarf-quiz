// How the Quiz screen's dock takes its room: up to the pinned card, with anything taller drawn over the card.

import SwiftUI

/// Lays out one view at its own height, but asks the screen for no more than `limit`. What
/// is taller stands on the same bottom edge and rises over what is above it.
///
///     limit 560, a short sheet 220 tall    takes 220
///     limit 560, an open sheet 640 tall    takes 560, and its top 80 cover the card
///
/// CHOICE: without it, a sheet and a pinned card taller than the screen together would push
/// the whole quiz up under the status bar.
///
/// Used by: the Quiz screen, round its dock.
struct QuizDockLayout: Layout {
    /// The room under the pinned card; nil until the screen is measured, and the view takes all it wants.
    let limit: CGFloat?

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let size = subviews[0].sizeThatFits(ProposedViewSize(width: proposal.width, height: nil))
        return CGSize(width: size.width, height: limit.map { min(size.height, max($0, 0)) } ?? size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        subviews[0].place(at: CGPoint(x: bounds.midX, y: bounds.maxY), anchor: .bottom,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
    }
}
