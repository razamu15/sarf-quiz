// What the disclosure card draws (and how it is drawn unavailable): closed, its title, its line and its answer as pills, top to bottom, with a chevron at the right; open, its title over a hairline and its controls, ringed in the selection's line; and what a screen reader hears and how it moves.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct DisclosureCardTests {
    private static let words = DisclosureWords(expanded: "Expanded", collapsed: "Collapsed", hint: "Hint")
    private static let answer = [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")]

    private func card(title: String = "Which verbs", line: String? = "Tick one or more verb types and forms.",
                      answer: [PillLabel] = DisclosureCardTests.answer, isExpanded: Bool = false,
                      controls: String = "Verb type") throws -> RenderedView {
        try RenderedView(
            DisclosureCard(title, line: line, answer: answer, isExpanded: isExpanded, disclosure: Self.words,
                           toggle: {}) {
                Text(controls).typeStyle(.label).foregroundStyle(Midad.ink)
            }
            .frame(width: 358))
    }

    // MARK: Closed

    /// Closed: the title, then the line, then the pills, each under the one before,
    /// all 20pt in from the left edge.
    @Test func closedItReadsTitleLineAnswer() throws {
        let drawn = try card()
        // A changed first letter finds where each starts.
        let title = try #require(drawn.difference(from: card(title: "Mhich verbs")).bounds)
        let line = try #require(drawn.difference(from: card(line: "Pick one or more verb types and forms.")).bounds)
        let pills = try #require(drawn.difference(from: card(answer: [PillLabel("Sound", arabic: "سَالِم"),
                                                                      PillLabel("Forms I–IV")])).bounds)
        #expect(title.maxY < line.minY && line.maxY < pills.minY, "\(title) \(line) \(pills)")
        #expect(abs(title.minX - 20) < 2, "\(title)")
        #expect(abs(line.minX - 20) < 2, "\(line)")
    }

    /// The line is drawn only when there is one; the pills keep their place under the title.
    @Test func withNoLineThereIsNone() throws {
        let withLine = try card()
        let withoutLine = try card(line: nil)
        #expect(withLine.size.height - withoutLine.size.height > 15, "\(withLine.size) \(withoutLine.size)")
    }

    /// Each pill is drawn, left to right in the order given.
    @Test func eachPillIsDrawnInOrder() throws {
        let drawn = try card()
        let first = try #require(drawn.difference(from: card(answer: [PillLabel("Hollow", arabic: "أَجْوَف"),
                                                                     PillLabel("Forms I, II, X")])).bounds)
        let second = try #require(drawn.difference(from: card(answer: [PillLabel("Sound", arabic: "سَالِم"),
                                                                      PillLabel("Forms I, II")])).bounds)
        #expect(first.minX < second.minX, "\(first) \(second)")
    }

    /// A long answer wraps onto more lines rather than running off the card.
    @Test func aLongAnswerWraps() throws {
        let short = try card()
        let long = try card(answer: [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Doubled", arabic: "مُضَاعَف"),
                                     PillLabel("Assimilated", arabic: "مِثَال"), PillLabel("Hollow", arabic: "أَجْوَف"),
                                     PillLabel("Forms I–IV")])
        #expect(long.size.height > short.size.height + 30, "\(short.size) \(long.size)")
        #expect(long.size.width == short.size.width)
    }

    /// Closed, the controls are not drawn and the border is `lineStrong`, not the selection's.
    @Test func closedTheControlsAreNotDrawn() throws {
        let drawn = try card()
        #expect(try drawn.difference(from: card(controls: "Form")).area == 0)
        #expect(!drawn.contains(Midad.selectLine, tolerance: 2))
        #expect(drawn.contains(Midad.lineStrong, tolerance: 2))
    }

    // MARK: Open

    /// Open: the title, a hairline, then the controls; no line and no pills.
    @Test func openItReadsTitleHairlineControls() throws {
        let drawn = try card(isExpanded: true)
        let title = try #require(drawn.difference(from: card(title: "Which verb", isExpanded: true)).bounds)
        let hairline = try #require(drawn.bounds(of: Midad.line, tolerance: 1))
        let controls = try #require(drawn.difference(from: card(isExpanded: true, controls: "Form")).bounds)
        #expect(title.maxY < hairline.minY && hairline.maxY < controls.minY, "\(title) \(hairline) \(controls)")
        #expect(try drawn.difference(from: card(line: nil, answer: [PillLabel("Other")], isExpanded: true)).area == 0)
    }

    /// An open card is ringed in the selection's line.
    @Test func openItIsRingedInTheSelectionsLine() throws {
        #expect(try card(isExpanded: true).contains(Midad.selectLine, tolerance: 2))
    }

    // MARK: Read and moved

    /// A screen reader hears the answer's English, then whether the card is open.
    @Test func theSpokenValueIsTheAnswerThenTheState() {
        #expect(DisclosureCard<EmptyView>.spokenValue(answer: Self.answer, isExpanded: false, disclosure: Self.words)
            == "Sound, Forms I, II, X, Collapsed")
        #expect(DisclosureCard<EmptyView>.spokenValue(answer: [PillLabel("māḍī")], isExpanded: true,
                                                      disclosure: Self.words)
            == "māḍī, Expanded")
    }

    /// It opens with the app's ease, and with no movement under Reduce Motion.
    @Test func itMovesUnlessReduceMotionIsOn() {
        #expect(DisclosureCard<EmptyView>.motion(reduceMotion: false) == .easeInOut(duration: 0.2))
        #expect(DisclosureCard<EmptyView>.motion(reduceMotion: true) == nil)
    }

    /// At the largest text size nothing is clipped: the card grows, and keeps its width.
    @Test func atTheLargestTextSizeTheCardGrows() throws {
        func drawn(_ size: DynamicTypeSize) throws -> RenderedView {
            try RenderedView(
                DisclosureCard("Which verbs", line: "Tick one or more verb types and forms.", answer: Self.answer,
                               isExpanded: false, disclosure: Self.words, toggle: {}) { EmptyView() }
                    .frame(width: 358)
                    .environment(\.dynamicTypeSize, size))
        }
        let normal = try drawn(.large)
        let huge = try drawn(.accessibility5)
        #expect(huge.size.height > normal.size.height * 1.5, "\(normal.size) \(huge.size)")
        #expect(huge.size.width == normal.size.width)
    }

    // MARK: Unavailable

    private static let reason = "Charts do not apply to derived nouns."

    private func unavailableCard(isExpanded: Bool = false, line: String? = "Choose which tenses.",
                                 reason: String = DisclosureCardTests.reason,
                                 answer: [PillLabel] = DisclosureCardTests.answer) throws -> RenderedView {
        try RenderedView(
            DisclosureCard("Which charts", line: line, answer: answer, availability: .unavailable(reason: reason),
                           isExpanded: isExpanded, disclosure: Self.words, toggle: {}) {
                Text("Tense").typeStyle(.label).foregroundStyle(Midad.ink)
            }
            .frame(width: 358))
    }

    /// An unavailable card says its reason in the line's place, and the line it was
    /// given is not drawn.
    @Test func unavailableItSaysItsReasonInPlaceOfItsLine() throws {
        let drawn = try unavailableCard()
        let reasonBounds = try #require(drawn.difference(from: unavailableCard(reason: "Xharts do not apply to derived nouns.")).bounds)
        // The line given to it changes nothing drawn.
        #expect(try drawn.difference(from: unavailableCard(line: "A different line.")).area == 0)
        #expect(try drawn.difference(from: unavailableCard(line: nil)).area == 0)
        // The reason sits under the title and over the pills.
        let pills = try #require(drawn.difference(from: unavailableCard(answer: [PillLabel("Other")])).bounds)
        #expect(reasonBounds.maxY <= pills.minY, "\(reasonBounds) \(pills)")
        #expect(abs(reasonBounds.minX - 20) < 2, "\(reasonBounds)")
    }

    /// Whatever the screen holds, an unavailable card draws closed: no controls, no
    /// selection ring, a dashed `lineStrong` edge.
    @Test func unavailableItNeverOpens() throws {
        let held = try unavailableCard(isExpanded: true)
        let closed = try unavailableCard(isExpanded: false)
        #expect(try held.difference(from: closed).area == 0)
        #expect(!held.contains(Midad.selectLine, tolerance: 2))
        #expect(held.contains(Midad.lineStrong, tolerance: 2))
    }

    /// An unavailable card is as tall as the same card closed with a one-line line, so
    /// the page does not move when a card goes off; and it drops the chevron.
    @Test func unavailableItKeepsTheCardsHeightAndDropsTheChevron() throws {
        let available = try card(title: "Which charts", line: Self.reason)
        let off = try unavailableCard()
        #expect(available.size == off.size, "\(available.size) \(off.size)")
        // The chevron is the only thing at the title row's right end.
        let right = CGRect(x: 358 - 40, y: 0, width: 40, height: 40)
        #expect(try available.difference(from: off).bounds?.intersects(right) == true)
    }

    /// The answer is kept and drawn faint: the pills' ink is lighter than an available card's.
    @Test func unavailableItKeepsItsAnswerAndDrawsItFaint() throws {
        let available = try card(title: "Which charts", line: Self.reason)
        let off = try unavailableCard()
        #expect(try available.difference(from: off).area > 0)
        #expect(try off.difference(from: unavailableCard(answer: [PillLabel("Other")])).area > 0)
        #expect(!off.contains(Midad.ink, tolerance: 2))
        #expect(available.contains(Midad.ink, tolerance: 2))
    }

    /// Unavailable, a screen reader hears the answer with no open or closed.
    @Test func unavailableTheSpokenValueIsTheAnswerAlone() {
        #expect(DisclosureCard<EmptyView>.spokenValue(answer: Self.answer) == "Sound, Forms I, II, X")
    }

    /// The reason is nil while available, and what was given while unavailable.
    @Test func availabilityHoldsItsReason() {
        #expect(DisclosureAvailability.available.isAvailable)
        #expect(DisclosureAvailability.available.reason == nil)
        let off = DisclosureAvailability.unavailable(reason: Self.reason)
        #expect(!off.isAvailable)
        #expect(off.reason == Self.reason)
    }
}
