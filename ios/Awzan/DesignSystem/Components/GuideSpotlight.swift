// The dimmed screen behind a guide's callout, with a hole and an outline round what it points at.

import SwiftUI

// CHOICE: its own dim, darker than the pop-ups' `scrim` on Paper, so the bright target
// stands out in both appearances; it is a hole in a dim, not a scrim behind a pop-up.
/// Everything dimmed but the lit area, which is outlined in the select colour. It
/// takes no touches and is hidden from VoiceOver. A screen that wants a blur too blurs
/// its own parts under it.
///
///     .around(Check's frame, cornerRadius: 14)    a quiz's callout
///     .nothing                  the Practice tour's first box
///
/// Used by: QuizGuideLayer, PracticeGuideLayer.
struct GuideSpotlight: View {
    let lit: GuideLitArea

    /// Reaches past the layer's edges, so the status bar and home indicator dim too.
    private static let reach: CGFloat = 2000

    var body: some View {
        ZStack(alignment: .topLeading) {
            shade.fill(Color.black.opacity(0.5), style: FillStyle(eoFill: true))
            switch lit {
            case .nothing:
                EmptyView()
            case .around(let spot, let cornerRadius):
                hole(cornerRadius)
                    .stroke(Midad.select, lineWidth: 2)
                    .frame(width: spot.width, height: spot.height)
                    .offset(x: spot.minX, y: spot.minY)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func hole(_ cornerRadius: CGFloat) -> RoundedRectangle {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
    }

    /// The whole screen, with the lit area cut out when there is one.
    private var shade: Path {
        Path { path in
            switch lit {
            case .nothing:
                path.addRect(CGRect(x: -Self.reach, y: -Self.reach, width: 2 * Self.reach, height: 2 * Self.reach))
            case .around(let spot, let cornerRadius):
                path.addRect(spot.insetBy(dx: -Self.reach, dy: -Self.reach))
                path.addPath(hole(cornerRadius).path(in: spot))
            }
        }
    }
}
