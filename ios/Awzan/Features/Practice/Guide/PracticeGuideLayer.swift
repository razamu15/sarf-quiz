// The Practice tour over the Practice page: the page dimmed but for one part, and the step's box; the tab bar left alone.

import SwiftUI

// CHOICE: the tour takes every tap on the page but its box's, so the quiz type and the
// ? setting cannot change under it. The tab bar stays clear and in reach; on another
// tab the tour waits, and picks up at the same step back on Practice.
// CHOICE: the page blurs its own parts by the pop-ups' blur.
// CHOICE: a step whose target is not on screen shows nothing, rather than a box that
// points nowhere; the first box is the one step that points at nothing, by its place.
/// The tour's step over the Practice page, down to the tab bar: everything dimmed but
/// the lit part, which is outlined, and the box beside it on the side with more room.
/// The first step lights nothing and puts its box in the middle. It follows the lit
/// part's real frame as the screen moves.
///
/// It fades in and out; with Reduce Motion it appears and goes at once.
///
/// Used by: RootView, over the tab pager while Practice is the tab on screen.
struct PracticeGuideLayer: View {
    let guide: PracticeGuide
    let frames: PracticeGuideFrames

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far the outline stands off the lit part.
    private static let spotMargin: CGFloat = Midad.space1

    var body: some View {
        let shown = guide.shownStep
        ZStack {
            // Nothing until the page has said where it ends, so the tab bar is never covered.
            if let shown, let pageBottom = frames.pageBottom {
                switch shown.step.place {
                case .middle:
                    layer(shown, litOnScreen: .nothing, pageBottom: pageBottom)
                case .pointsAt(let target):
                    if let frame = frames.frames[target] {
                        layer(shown, litOnScreen: lit(target, at: frame), pageBottom: pageBottom)
                    }
                case .opens(let card):
                    if let frame = frames.frames[.card(card)] {
                        layer(shown, litOnScreen: lit(.card(card), at: frame), pageBottom: pageBottom)
                    }
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: shown)
    }

    /// The dim, which takes every tap on the page, and the box, both above `pageBottom`
    /// on screen, for what the step lights on screen.
    private func layer(_ shown: PracticeGuideShownStep, litOnScreen: GuideLitArea, pageBottom: CGFloat) -> some View {
        ZStack {
            GeometryReader { proxy in
                let origin = proxy.frame(in: .global).origin
                ZStack(alignment: .topLeading) {
                    GuideSpotlight(lit: litArea(litOnScreen, from: origin))
                    // Takes the taps the box doesn't, so nothing on the page moves.
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {}
                }
                .frame(width: proxy.size.width, height: max(0, pageBottom - origin.y), alignment: .topLeading)
                .clipped()
            }
            .ignoresSafeArea()
            GeometryReader { proxy in
                let origin = proxy.frame(in: .global).origin
                let page = CGSize(width: proxy.size.width, height: max(0, pageBottom - origin.y))
                Group {
                    switch litArea(litOnScreen, from: origin) {
                    case .nothing:
                        GuideCardInMiddle { card(shown) }
                    case .around(let spot, _):
                        GuideCardBeside(spot: spot, size: page) { card(shown) }
                    }
                }
                .frame(width: page.width, height: page.height)
            }
        }
        .transition(.opacity)
    }

    /// What is lit on screen, in a layer whose top left corner sits at `origin` on screen.
    private func litArea(_ litOnScreen: GuideLitArea, from origin: CGPoint) -> GuideLitArea {
        switch litOnScreen {
        case .nothing:
            return .nothing
        case .around(let frame, let cornerRadius):
            return .around(frame.offsetBy(dx: -origin.x, dy: -origin.y), cornerRadius: cornerRadius)
        }
    }

    /// A target's frame on screen with the outline's margin, rounded as the target is:
    /// a card's corners, or a capsule for the ? and the length and Start.
    private func lit(_ target: PracticeGuideTarget, at frame: CGRect) -> GuideLitArea {
        let spot = frame.insetBy(dx: -Self.spotMargin, dy: -Self.spotMargin)
        switch target {
        case .card:                          return .around(spot, cornerRadius: Midad.radiusLg + Self.spotMargin)
        case .infoButton, .lengthAndStart:   return .around(spot, cornerRadius: spot.height / 2)
        }
    }

    private func card(_ shown: PracticeGuideShownStep) -> some View {
        GuideCard(title: shown.step.title, line: shown.step.line, number: shown.number, count: shown.count,
                  next: guide.next, skip: guide.skip)
    }
}
