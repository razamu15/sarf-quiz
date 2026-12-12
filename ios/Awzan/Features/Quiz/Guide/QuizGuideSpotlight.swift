// The dimmed screen behind a callout, with a hole and an outline round what it points at.

import SwiftUI

// CHOICE: a darker dim than the Explain card's, so the bright target stands out in both
// appearances; no token holds a scrim yet (the Full table peek's FUTURE FIX, scrim token).
/// Everything dimmed but `spot`, which is outlined in the select colour. It takes no
/// touches and is hidden from VoiceOver, so the quiz under it stays in reach.
///
/// Used by: QuizGuideLayer.
struct QuizGuideSpotlight: View {
    /// The target's frame, with its margin, in the layer's space.
    let spot: CGRect

    /// Reaches past the layer's edges, so the status bar and home indicator dim too.
    private static let reach: CGFloat = 2000

    var body: some View {
        let hole = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        ZStack(alignment: .topLeading) {
            Path { path in
                path.addRect(spot.insetBy(dx: -Self.reach, dy: -Self.reach))
                path.addPath(hole.path(in: spot))
            }
            .fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true))
            hole
                .stroke(Midad.select, lineWidth: 2)
                .frame(width: spot.width, height: spot.height)
                .offset(x: spot.minX, y: spot.minY)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
