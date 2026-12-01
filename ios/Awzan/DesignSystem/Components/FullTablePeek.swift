// The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.

import SwiftUI

/// The paradigm grid in a panel over the quiz, which is dimmed behind it: the verb's
/// citation and the chart's label on top, the grid, and one button back. A tap on the
/// dimmed quiz also goes back, and so does dragging the panel down: it follows the
/// finger, goes back once let go past half its height (the finger's speed counted),
/// and springs back up short of that. It never ends the quiz.
///
///     كَتَبَ يَكْتُبُ · Form I · muḍāriʿ · majhūl · manṣūb
///     (the grid, the cells met outlined)
///     [      Back to the question      ]
///
/// It fills the space it is given: lay it over the whole quiz.
///
/// CHOICE: the peek rises as it appears and goes back down itself, in 260ms easing out
/// as the answer sheet does, and calls `onBack` once it is gone; the screen only puts it
/// in and takes it out, with no transition of its own. As it comes and goes the dimming
/// fades where it is and only the panel slides, all the way below the screen with its
/// shadow, so no band of dimming is left at the foot. Under Reduce Motion it comes and
/// goes at once, and a drag springs back at once.
///
/// CHOICE: a drag starts anywhere on the panel, since nothing in it scrolls.
///
/// Used by: the Quiz screen's Full table; the Results screen's See the table, over
/// Results; the gallery's QuizComponentsBench.
public struct FullTablePeek: View {
    private let citation: String
    private let chartLabel: String
    private let layout: ParadigmGridLayout
    private let cells: [ParadigmGridCell]
    private let columnHeads: [ParadigmGridColumnHead]
    private let backLabel: String
    private let onBack: () -> Void

    /// The finger's travel while it drags the panel, down positive; 0 once it lifts.
    @GestureState private var dragTranslation: CGFloat = 0
    /// The panel's height, half of which a release must carry it to go back. Nil until
    /// it is first laid out.
    @State private var panelHeight: CGFloat?
    /// How far down the panel was let go when the drag sent it back, which holds it
    /// there as it slides away; nil while it is open.
    @State private var closedAt: CGFloat?
    /// Whether the peek has risen and is not going back: the quiz dimmed and the panel up.
    /// False as it first appears and once it starts back down.
    @State private var isUp = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - citation: the verb, past and present: `كَتَبَ يَكْتُبُ`.
    ///   - chartLabel: which chart: `Form I · muḍāriʿ · majhūl · manṣūb`.
    ///   - layout, cells, columnHeads: the grid, as ParadigmGrid takes it.
    ///   - backLabel: the button's label: `Back to the question`.
    ///   - onBack: what the screen does once the peek has gone back down: take it out.
    public init(
        citation: String,
        chartLabel: String,
        layout: ParadigmGridLayout,
        cells: [ParadigmGridCell],
        columnHeads: [ParadigmGridColumnHead],
        backLabel: String,
        onBack: @escaping () -> Void
    ) {
        self.citation = citation
        self.chartLabel = chartLabel
        self.layout = layout
        self.cells = cells
        self.columnHeads = columnHeads
        self.backLabel = backLabel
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
                Color.black.opacity(0.14)
                    .ignoresSafeArea()
                    .opacity(isUp ? 1 : 0)
                    .contentShape(Rectangle())
                    // CHOICE: a tap on the dimmed quiz goes back too, as the design's preview does.
                    .onTapGesture(perform: goBack)
                    .accessibilityHidden(true)
                SheetSurface(grabBar: .drawn,
                             drag: SheetDrag(translation: $dragTranslation, ended: release)) {
                    // CHOICE: `body` (15/22, 400); the design's heading is 15/22 at 500, which
                    // no style holds.
                    RunningText(Self.heading(citation: citation, chartLabel: chartLabel),
                                style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                        .foregroundStyle(Midad.inkMuted)
                    ParadigmGrid(layout, cells: cells, columnHeads: columnHeads)
                    Button(backLabel, action: goBack)
                        .buttonStyle(.midadPrimary)
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { panelHeight = $0 }
                // Up, it follows the finger down, never up. Gone, it sits the whole screen's
                // height lower than where it was let go, so its top and its shadow are off
                // the screen.
                .offset(y: isUp
                        ? max(0, dragTranslation)
                        : (closedAt ?? 0) + screen.size.height + screen.safeAreaInsets.top + screen.safeAreaInsets.bottom)
                // Once the finger lifts, short of going back, the panel springs back up.
                .animation(SheetDrag.settleMotion(reduceMotion: reduceMotion), value: dragTranslation == 0)
                .environment(\.layoutDirection, .leftToRight)
                .accessibilityAddTraits(.isModal)
            }
            .frame(width: screen.size.width, height: screen.size.height)
        }
        .onAppear { withAnimation(riseMotion) { isUp = true } }
    }

    /// How the peek rises and goes back down: 260ms, easing out as the answer sheet does.
    /// None under Reduce Motion.
    ///
    /// Used by: the body, as it appears; goBack().
    private var riseMotion: Animation? {
        reduceMotion ? nil : .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.26)
    }

    /// Lowers the peek from wherever the panel stands, then tells the screen it is gone.
    /// A second tap while it goes down does nothing.
    ///
    /// Used by: Back, the dimmed quiz's tap, and release(translation:velocity:).
    private func goBack() {
        guard isUp else { return }
        withAnimation(riseMotion) {
            isUp = false
        } completion: {
            onBack()
        }
    }

    /// Goes back once the release would carry the panel past half its height; short of
    /// that, it springs back up. Until the panel is measured it springs back.
    ///
    /// Used by: the panel's drag, when the finger lifts.
    private func release(translation: CGFloat, velocity: CGFloat) {
        guard let panelHeight else { return }
        if SheetDrag.settlesAtOtherStop(translation: translation, velocity: velocity, otherStop: panelHeight) {
            closedAt = max(0, translation)
            goBack()
        }
    }
}

// MARK: - Previews

@MainActor private func peekSample() -> some View {
    let heads = [
        ParadigmGridColumnHead(arabic: "مُفْرَد", english: "one"),
        ParadigmGridColumnHead(arabic: "مُثَنًّى", english: "two"),
        ParadigmGridColumnHead(arabic: "جَمْع", english: "three +"),
    ]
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
        FullTablePeek(citation: "كَتَبَ يَكْتُبُ", chartLabel: "Form I · muḍāriʿ · majhūl · manṣūb",
                      layout: .fullChart, cells: cells, columnHeads: heads,
                      backLabel: "Back to the question") {}
    }
}

#Preview("FullTablePeek") { peekSample() }

#Preview("FullTablePeek · Night") { peekSample().preferredColorScheme(.dark) }

#Preview("FullTablePeek · largest text") {
    peekSample().environment(\.dynamicTypeSize, .accessibility5)
}
