// The callout over the Quiz screen: the screen dimmed with the target left bright, and the card beside it.

import SwiftUI

// CHOICE: the dim lets every touch through, so the bright target, and the rest of the
// quiz, can still be used while a callout is up; only the card takes taps.
// CHOICE: a step whose target is not drawn shows nothing, rather than a card that
// points nowhere.
// FUTURE FIX, a target below the fold: at the largest text sizes the first row can sit
// below the fold; the card shows and the student scrolls the quiz to bring the row up.
// Scrolling the target into view when its step shows would save that scroll.
/// The guide's step for the screen's stage, drawn over the Quiz screen: everything
/// dimmed but the target, which is outlined, and the card above or below it, on the
/// side with more room, so it never covers the target. It follows the target's real
/// frame at every text size. A card taller than its room scrolls.
///
/// It fades in and out; with Reduce Motion it appears and goes at once. Nothing moves.
///
/// Used by: the Quiz screen, as an overlay that reads the targets' anchors.
struct QuizGuideLayer: View {
    let guide: QuizGuide
    let stage: QuizGuideStage
    let anchors: [QuizGuideTarget: Anchor<CGRect>]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far the outline stands off the target.
    private static let spotMargin: CGFloat = Midad.space1
    /// The gap between the outline and the card.
    private static let cardGap: CGFloat = Midad.space3

    var body: some View {
        let shown = guide.shownStep(at: stage)
        GeometryReader { proxy in
            if let shown, let anchor = anchors[shown.callout.target] {
                let spot = proxy[anchor].insetBy(dx: -Self.spotMargin, dy: -Self.spotMargin)
                ZStack(alignment: .topLeading) {
                    QuizGuideSpotlight(spot: spot)
                    card(shown, spot: spot, in: proxy.size)
                }
                .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: shown)
    }

    /// The card on the side of the spot with more room, kept clear of it.
    private func card(_ shown: QuizGuideShownStep, spot: CGRect, in size: CGSize) -> some View {
        let roomAbove = spot.minY - Self.cardGap - Midad.space2
        let roomBelow = size.height - spot.maxY - Self.cardGap - Midad.space2
        let isBelow = roomBelow >= roomAbove
        return VStack(spacing: 0) {
            if isBelow {
                Spacer(minLength: 0).frame(height: max(0, spot.maxY + Self.cardGap))
            }
            ViewThatFits(in: .vertical) {
                cardView(shown)
                ScrollView { cardView(shown) }
            }
            .frame(maxHeight: max(0, isBelow ? roomBelow : roomAbove))
            if !isBelow {
                Spacer(minLength: 0).frame(height: max(0, size.height - spot.minY + Self.cardGap))
            }
        }
        .padding(.horizontal, Midad.space4)
        .frame(width: size.width, height: size.height, alignment: isBelow ? .top : .bottom)
    }

    private func cardView(_ shown: QuizGuideShownStep) -> some View {
        QuizGuideCard(shown: shown, next: { guide.next(at: stage) }, skip: guide.skip)
    }
}
