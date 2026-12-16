// Where a guide's card sits: beside what it lights, on the side with more room, or in the middle of the screen.

import SwiftUI

/// A guide's card above or below the lit spot, on the side with more room, so it never
/// covers the spot. A card taller than its room scrolls.
///
///     spot near the top      the card below it
///     spot on the bottom     the card above it
///
/// Used by: QuizGuideLayer, PracticeGuideLayer.
struct GuideCardBeside<Card: View>: View {
    /// The lit spot, in the layer's space.
    let spot: CGRect
    /// The layer's size.
    let size: CGSize
    @ViewBuilder let card: () -> Card

    /// The gap between the spot's outline and the card.
    private static var cardGap: CGFloat { Midad.space3 }

    var body: some View {
        let roomAbove = spot.minY - Self.cardGap - Midad.space2
        let roomBelow = size.height - spot.maxY - Self.cardGap - Midad.space2
        let isBelow = roomBelow >= roomAbove
        VStack(spacing: 0) {
            if isBelow {
                Spacer(minLength: 0).frame(height: max(0, spot.maxY + Self.cardGap))
            }
            ViewThatFits(in: .vertical) {
                card()
                ScrollView { card() }
            }
            .frame(maxHeight: max(0, isBelow ? roomBelow : roomAbove))
            if !isBelow {
                Spacer(minLength: 0).frame(height: max(0, size.height - spot.minY + Self.cardGap))
            }
        }
        .padding(.horizontal, Midad.space4)
        .frame(width: size.width, height: size.height, alignment: isBelow ? .top : .bottom)
    }
}

/// A guide's card in the middle of the screen, for a step that points at nothing.
/// A card taller than the screen scrolls.
///
/// Used by: PracticeGuideLayer, for the tour's first box.
struct GuideCardInMiddle<Card: View>: View {
    @ViewBuilder let card: () -> Card

    var body: some View {
        ViewThatFits(in: .vertical) {
            card()
            ScrollView { card() }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space6)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
