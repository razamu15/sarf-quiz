// The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.

import SwiftUI

/// The paradigm grid in a panel over the quiz, which is dimmed behind it: the verb's
/// citation and the chart's label on top, a note when there is one, the grid, and one
/// button back. A tap on the dimmed quiz also goes back, and so does dragging the panel
/// down: it follows the finger, goes back once let go past half its height (the finger's speed counted),
/// and springs back up short of that. It never ends the quiz.
///
///     كَتَبَ يَكْتُبُ · Form I · muḍāriʿ · majhūl · manṣūb
///     (the note, tinted)
///     (the grid, the cells met outlined)
///     [      Back to the question      ]
///
/// It fills the space it is given: lay it over the whole quiz.
///
/// CHOICE: the peek rises as it appears and goes back down itself, with the answer sheet's
/// spring stretched for the longer way it goes, and calls `onBack` once that motion is done; the screen only
/// puts it in and takes it out, with no transition of its own. A drag that sends it back
/// carries on at the finger's speed. As it comes and goes the dimming fades where it is,
/// as long as the panel slides, and the panel goes all the way below the screen with its
/// shadow, so no band of dimming is left at the foot. Under Reduce Motion it comes and
/// goes at once, and a drag springs back at once.
///
/// Where it is too tall for the screen, the grid's rows close up first, which is enough
/// for a note on an iPhone 17 Pro. On a screen still too short, the heading, the note and
/// the grid scroll between the grab bar and the button.
///
/// CHOICE: a drag starts anywhere on the panel, but only on its grab bar while it scrolls,
/// where a finger on the grid moves the grid.
///
/// Opened from an Explain card, it keeps room over the panel for the card's strip, closing the
/// grid's rows up if that makes them both fit, and shrinks the card to it as it rises. Where
/// they don't both fit, it takes the whole screen and the card is hidden until it goes back.
///
/// Used by: QuizTablePeekSection, for the sheet's Full table and an Explain card's; the Results
/// screen's See the table, over Results; the History question's Full table; the gallery's
/// QuizComponentsBench and FullTablePeekBench.
public struct FullTablePeek: View {
    private let citation: String
    private let chartLabel: String
    private let note: String?
    private let layout: ParadigmGridLayout
    private let cells: [ParadigmGridCell]
    private let columnHeads: [ParadigmGridColumnHead]
    private let rowHeads: ParadigmGridRowHeads
    private let labelling: ParadigmGridLabelling
    private let backLabel: String
    private let ground: FullTablePeekGround
    private let onBack: () -> Void

    /// The finger's travel while it drags the panel, down positive; 0 once it lifts.
    @GestureState private var dragTranslation: CGFloat = 0
    /// The panel's height, half of which a release must carry it to go back. Nil until
    /// it is first laid out.
    @State private var panelHeight: CGFloat?
    /// How far down the panel was let go when the drag sent it back, which holds it
    /// there as it slides away; nil while it is open.
    @State private var closedAt: CGFloat?
    /// The finger's speed as a drag sent the panel back, as a fraction of the way out a
    /// second, down positive; 0 for any other way back.
    @State private var closeVelocity: Double = 0
    /// How far the motion now under way carries the panel: the way back up or the way
    /// out, from where the finger let go. Nil for the whole way in or out.
    @State private var settleTravel: CGFloat?
    /// Whether the peek has risen and is not going back: the quiz dimmed and the panel up.
    /// False as it first appears and once it starts back down.
    @State private var isUp = false
    /// Whether the screen is too short for the whole panel, so what is over the button scrolls.
    @State private var scrolls = false
    /// The panel's height with its rows closed up, measured on a hidden copy when the peek is
    /// opened from an Explain card. Nil until then, and over a plain screen.
    @State private var closedUpHeight: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - citation: the verb, past and present: `كَتَبَ يَكْتُبُ`.
    ///   - chartLabel: which chart: `Form I · muḍāriʿ · majhūl · manṣūb`.
    ///   - note: a line about the outlined cells, above the grid; nil draws none.
    ///   - layout, cells, columnHeads, rowHeads, labelling: the grid, as ParadigmGrid takes it.
    ///   - backLabel: the button's label: `Back to the question`.
    ///   - ground: what the peek rises over: a screen it dims, or an Explain card.
    ///   - onBack: what the screen does once the peek has gone back down: take it out.
    public init(
        citation: String,
        chartLabel: String,
        note: String?,
        layout: ParadigmGridLayout,
        cells: [ParadigmGridCell],
        columnHeads: [ParadigmGridColumnHead],
        rowHeads: ParadigmGridRowHeads,
        labelling: ParadigmGridLabelling,
        backLabel: String,
        over ground: FullTablePeekGround = .screen,
        onBack: @escaping () -> Void
    ) {
        self.citation = citation
        self.chartLabel = chartLabel
        self.note = note
        self.layout = layout
        self.cells = cells
        self.columnHeads = columnHeads
        self.rowHeads = rowHeads
        self.labelling = labelling
        self.backLabel = backLabel
        self.ground = ground
        self.onBack = onBack
    }

    /// The line over the grid: the citation, then the chart's label.
    ///
    /// Used by: the body, and FullTablePeekTests.
    nonisolated static func heading(citation: String, chartLabel: String) -> String {
        "\(citation) · \(chartLabel)"
    }

    public var body: some View {
        // Read in the same pass as the panel is placed, so its first frame is already below.
        GeometryReader { screen in
            ZStack(alignment: .bottom) {
                // FUTURE FIX, scrim token: the design dims the quiz with black at 14% in both
                // themes, and no colour token holds it. The one literal colour outside the tokens.
                // Faded by its colour, not hidden, so it keeps catching taps while the peek goes back
                // down and none reach the quiz under it.
                // An Explain card has dimmed the quiz already; there this only takes the tap.
                Color.black.opacity(isUp && !isOverWhyCard ? 0.14 : 0)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    // CHOICE: a tap on the dimmed quiz goes back too, as the design's preview does.
                    .onTapGesture { goBack() }
                    .accessibilityHidden(true)
                SheetSurface(grabBar: .drawn, drag: scrolls ? nil : drag) {
                    ViewThatFits(in: .vertical) {
                        chart(.standard)
                        chart(closedUpSpacing)
                        ScrollView { chart(.standard) }
                            .onAppear { scrolls = true }
                            .onDisappear { scrolls = false }
                    }
                    Button(backLabel) { goBack() }
                        .buttonStyle(.midadPrimary)
                }
                .overlay(alignment: .top) {
                    if scrolls {
                        Color.clear
                            .frame(height: Self.grabBarReach)
                            .contentShape(Rectangle())
                            .gesture(drag.gesture)
                            .accessibilityHidden(true)
                    }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelHeight = $0 }
                .background(alignment: .bottom) { closedUpCopy }
                .frame(maxHeight: stackRoom(in: screen)?.tableRoom, alignment: .bottom)
                // Up, it follows the finger down, never up. Gone, it sits lower by its own height
                // and its shadow, so its top and its shadow are off the screen.
                .offset(y: isUp
                        ? max(0, dragTranslation)
                        : max(closedAt ?? 0, goneOffset(in: screen)))
                // Once the finger lifts, the panel springs back up, or on out at the finger's speed.
                .animation(motion, value: dragTranslation == 0)
                .environment(\.layoutDirection, .leftToRight)
                .accessibilityAddTraits(.isModal)
                .accessibilityAction(.escape) { goBack() }
                // On its way back down, the card is what VoiceOver reads.
                .accessibilityHidden(isOverWhyCard && !isUp)
            }
            .frame(width: screen.size.width, height: screen.size.height)
            .onChange(of: canRise(in: screen), initial: true) { _, canRise in
                if canRise { rise() }
            }
            .onChange(of: cardSize(in: screen)) { _, size in
                guard case .whyCard(_, let resize) = ground else { return }
                withAnimation(motion) { resize(size) }
            }
        }
    }

    // MARK: - Over an Explain card

    private var isOverWhyCard: Bool {
        switch ground {
        case .screen:  false
        case .whyCard: true
        }
    }

    /// The closest the panel sets its blocks before it scrolls.
    ///
    /// Used by: the body; closedUpCopy.
    private var closedUpSpacing: FullTablePeekSpacing {
        isOverWhyCard ? .tightUnderStrip : .tight
    }

    /// The panel with its rows closed up, never seen, for its height.
    ///
    /// Used by: the body, behind the panel.
    @ViewBuilder
    private var closedUpCopy: some View {
        if isOverWhyCard {
            SheetSurface(grabBar: .drawn, drag: nil) {
                chart(closedUpSpacing)
                Button(backLabel) {}
                    .buttonStyle(.midadPrimary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { closedUpHeight = $0 }
            .hidden()
        }
    }

    /// The measured heights of the strip and the panel; nil over a plain screen, and until
    /// both are known.
    ///
    /// Used by: the body, for the panel's room; canRise(in:) and cardSize(in:).
    private func stackRoom(in screen: GeometryProxy) -> WhyCardStackRoom? {
        guard case .whyCard(let stripHeight?, _) = ground, let closedUpHeight else { return nil }
        return WhyCardStackRoom(screen: screen.size.height, strip: stripHeight, closedUpTable: closedUpHeight)
    }

    /// Over a plain screen the peek rises at once; over an Explain card, once the heights are known.
    ///
    /// Used by: the body.
    private func canRise(in screen: GeometryProxy) -> Bool {
        switch ground {
        case .screen:  true
        case .whyCard: stackRoom(in: screen) != nil
        }
    }

    /// The size the Explain card behind should be: whole while the panel is down, a strip over
    /// it when both fit, hidden when they don't.
    ///
    /// Used by: the body, which tells the card of each change.
    private func cardSize(in screen: GeometryProxy) -> WhyCardSize {
        guard isUp, let room = stackRoom(in: screen), let panelHeight else { return .full }
        return room.tableRoom == nil ? .hidden : .strip(above: panelHeight)
    }

    /// Raises the panel. Opened from an Explain card, it takes VoiceOver with it once it is up.
    ///
    /// Used by: the body, once the peek can rise.
    private func rise() {
        guard !isUp, closedAt == nil else { return }
        withAnimation(motion) {
            isUp = true
        } completion: {
            moveVoiceOver()
        }
    }

    /// Tells VoiceOver that the panel has covered the Explain card, or has left it uncovered, so
    /// it reads from the top of whichever is there.
    ///
    /// Used by: rise() and goBack(distanceLeft:velocity:).
    private func moveVoiceOver() {
        if isOverWhyCard { AccessibilityNotification.ScreenChanged().post() }
    }

    // MARK: - The panel

    /// The heading, the note and the grid.
    ///
    /// Used by: the body, as it is, closed up, or in a scroll view; closedUpCopy.
    private func chart(_ spacing: FullTablePeekSpacing) -> some View {
        VStack(alignment: .leading, spacing: spacing.betweenBlocks) {
            // CHOICE: `body` (15/22, 400); the design's heading is 15/22 at 500, which
            // no style holds.
            RunningText(Self.heading(citation: citation, chartLabel: chartLabel),
                        style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                .foregroundStyle(Midad.inkMuted)
            if let note { FullTablePeekNote(note) }
            ParadigmGrid(layout, cells: cells, columnHeads: columnHeads, rowHeads: rowHeads, labelling: labelling,
                         rowRoom: spacing.rowRoom)
        }
        .padding(.top, -spacing.headingLift)
    }

    /// The panel's drag: it follows the finger down, and a release closes it or not.
    ///
    /// Used by: the body, on the whole panel, or on its grab bar while the panel scrolls.
    private var drag: SheetDrag {
        SheetDrag(translation: $dragTranslation, ended: release)
    }

    /// How far down the panel its grab bar takes a drag while the rest scrolls: the bar's
    /// own strip, the room SheetSurface keeps above the first block.
    ///
    /// Used by: the body.
    private static let grabBarReach: CGFloat = 29

    /// The tallest the panel's shadow reaches above its top: the sheet shadow's 10pt lift
    /// and its 30pt blur.
    ///
    /// Used by: goneOffset(in:) and release(translation:velocity:).
    private static let shadowReach: CGFloat = 40

    /// How far down the panel sits once it is gone: its height and its shadow. Until the
    /// panel is measured, the screen's height, which is more than enough.
    ///
    /// Used by: the body, for the panel's offset.
    private func goneOffset(in screen: GeometryProxy) -> CGFloat {
        if let panelHeight { return panelHeight + Self.shadowReach }
        return screen.size.height + screen.safeAreaInsets.top + screen.safeAreaInsets.bottom
    }

    /// How the peek rises, goes back down and springs back up: the answer sheet's spring,
    /// stretched for the way the panel goes and starting at the finger's speed when a drag
    /// sent it back. None under Reduce Motion.
    ///
    /// Used by: the body, on the panel's offset and the card's size; rise(); goBack().
    private var motion: Animation? {
        SheetDrag.settleMotion(reduceMotion: reduceMotion, velocity: closeVelocity,
                               travel: settleTravel ?? panelHeight.map { $0 + Self.shadowReach })
    }

    /// Lowers the peek from wherever the panel stands, then tells the screen it is gone
    /// once the motion is done. A second tap while it goes down does nothing. A drag
    /// that sent it passes the way left to go and the finger's speed down it.
    ///
    /// Used by: Back, the dimmed quiz's tap, and release(translation:velocity:).
    private func goBack(distanceLeft: CGFloat? = nil, velocity: Double = 0) {
        guard isUp else { return }
        settleTravel = distanceLeft
        closeVelocity = velocity
        withAnimation(motion) {
            isUp = false
        } completion: {
            onBack()
            moveVoiceOver()
        }
    }

    /// Goes back once the release would carry the panel past half its height; short of
    /// that, it springs back up. Until the panel is measured it springs back.
    ///
    /// Used by: the panel's drag, when the finger lifts.
    private func release(translation: CGFloat, velocity: CGFloat) {
        guard let panelHeight else { return }
        let dragged = max(0, translation)
        guard SheetDrag.settlesAtOtherStop(translation: translation, velocity: velocity, otherStop: panelHeight) else {
            settleTravel = dragged
            return
        }
        closedAt = dragged
        let distanceLeft = panelHeight + Self.shadowReach - dragged
        // Down only: a finger rising as it lets go does not send the panel up first.
        goBack(distanceLeft: max(0, distanceLeft),
               velocity: distanceLeft > 0 ? Double(max(0, velocity) / distanceLeft) : 0)
    }
}

// MARK: - Previews

@MainActor private func peekSample() -> some View {
    // كتب, Form I, muḍāriʿ, majhūl, manṣūb, met at هُمْ.
    let cells: [ParadigmGridCell] = [
        ("هُوَ", "يُكْتَبَ"), ("هُمَا", "يُكْتَبَا"), ("هُمْ", "يُكْتَبُوا"),
        ("هِيَ", "تُكْتَبَ"), ("هُمَا", "تُكْتَبَا"), ("هُنَّ", "يُكْتَبْنَ"),
        ("أَنْتَ", "تُكْتَبَ"), ("أَنْتُمَا", "تُكْتَبَا"), ("أَنْتُمْ", "تُكْتَبُوا"),
        ("أَنْتِ", "تُكْتَبِي"), ("أَنْتُمَا", "تُكْتَبَا"), ("أَنْتُنَّ", "تُكْتَبْنَ"),
        ("أَنَا", "أُكْتَبَ"), ("نَحْنُ", "نُكْتَبَ"),
    ].map { ParadigmGridCell(pronoun: $0.0, word: $0.1, isHit: $0.0 == "هُمْ") }
    return ZStack {
        // A stand-in for the quiz behind.
        VStack(spacing: Midad.space4) {
            Text("يُكْتَبُوا").typeStyle(.arabicHero).foregroundStyle(Midad.ink)
            Text("“to write”").typeStyle(.gloss).foregroundStyle(Midad.inkMuted)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Midad.ground)
        FullTablePeek(citation: "كَتَبَ يَكْتُبُ", chartLabel: "Form I · muḍāriʿ · majhūl · manṣūb", note: nil,
                      layout: .fullChart, cells: cells, columnHeads: ParadigmGridSamples.columnHeads,
                      rowHeads: ParadigmGridSamples.rowHeads, labelling: ParadigmGridSamples.standardLabelling,
                      backLabel: "Back to the question") {}
    }
}

#Preview("FullTablePeek") { peekSample() }

#Preview("FullTablePeek · Night") { peekSample().preferredColorScheme(.dark) }

#Preview("FullTablePeek · largest text") {
    peekSample().environment(\.dynamicTypeSize, .accessibility5)
}
