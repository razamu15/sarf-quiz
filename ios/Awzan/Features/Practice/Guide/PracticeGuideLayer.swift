// The Practice tour over the tabs: the screen dimmed but for one part, the tab bar blurred, and the step's box.

import SwiftUI

// CHOICE: the tour takes every tap but its box's, unlike the quiz's callouts, so the
// quiz type, the ⓘ setting and the tab cannot change under it.
// CHOICE: the page blurs its own parts by the pop-ups' blur; only the tab bar, which the
// pager draws outside SwiftUI, gets the system's thinnest material instead.
// CHOICE: a step whose target is not on screen shows nothing, rather than a box that
// points nowhere; the first box is the one step that points at nothing, by its place.
/// The tour's step over the tabs and the tab bar: everything dimmed but the lit part,
/// which is outlined, the tab bar blurred, and the box beside the lit part on the side
/// with more room. The first step lights nothing and puts its box in the middle. It
/// follows the lit part's real frame as the screen moves.
///
/// It fades in and out; with Reduce Motion it appears and goes at once.
///
/// Used by: RootView, over the tab pager.
struct PracticeGuideLayer: View {
    let guide: PracticeGuide
    let frames: PracticeGuideFrames

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// How far the outline stands off the lit part.
    private static let spotMargin: CGFloat = Midad.space1

    var body: some View {
        let shown = guide.shownStep
        ZStack {
            if let shown {
                switch shown.step.place {
                case .middle:
                    layer(shown, litOnScreen: .nothing)
                case .pointsAt(let target):
                    if let frame = frames.frames[target] { layer(shown, litOnScreen: lit(target, at: frame)) }
                case .opens(let card):
                    if let frame = frames.frames[.card(card)] { layer(shown, litOnScreen: lit(.card(card), at: frame)) }
                }
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: shown)
    }

    /// The dim, which takes every tap, and the box, for what the step lights on screen.
    private func layer(_ shown: PracticeGuideShownStep, litOnScreen: GuideLitArea) -> some View {
        ZStack {
            GeometryReader { proxy in
                let origin = proxy.frame(in: .global).origin
                ZStack(alignment: .topLeading) {
                    if let pageBottom = frames.pageBottom {
                        Rectangle()
                            .fill(.ultraThinMaterial)
                            .frame(height: max(0, proxy.size.height - (pageBottom - origin.y)))
                            .offset(y: pageBottom - origin.y)
                    }
                    GuideSpotlight(lit: litArea(litOnScreen, from: origin))
                }
            }
            .ignoresSafeArea()
            // Takes the taps the box doesn't, so nothing under the tour moves.
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {}
                .ignoresSafeArea()
            GeometryReader { proxy in
                switch litArea(litOnScreen, from: proxy.frame(in: .global).origin) {
                case .nothing:
                    GuideCardInMiddle { card(shown) }
                case .around(let spot, _):
                    GuideCardBeside(spot: spot, size: proxy.size) { card(shown) }
                }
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
    /// a card's corners, or a capsule for the ⓘ and the length and Start.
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
