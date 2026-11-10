// The whole chart, peeked at over the quiz from the answer sheet, and closed back to the question.

import SwiftUI

/// The paradigm grid in a panel over the quiz, which is dimmed behind it: the verb's
/// citation and the chart's label on top, the grid, and one button back. A tap on the
/// dimmed quiz also goes back. It never ends the quiz.
///
///     كَتَبَ يَكْتُبُ · Form I · muḍāriʿ · majhūl · manṣūb
///     (the grid, the cells met outlined)
///     [      Back to the question      ]
///
/// It fills the space it is given: lay it over the whole quiz.
///
/// CHOICE: the quiz screen raises it and drops the motion when Reduce Motion is on; the
/// peek only draws.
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

    /// - Parameters:
    ///   - citation: the verb, past and present: `كَتَبَ يَكْتُبُ`.
    ///   - chartLabel: which chart: `Form I · muḍāriʿ · majhūl · manṣūb`.
    ///   - layout, cells, columnHeads: the grid, as ParadigmGrid takes it.
    ///   - backLabel: the button's label: `Back to the question`.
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
        ZStack(alignment: .bottom) {
            // FUTURE FIX, scrim token: the design dims the quiz with black at 14% in both
            // themes, and no colour token holds it. The one literal colour outside the tokens.
            Color.black.opacity(0.14)
                .ignoresSafeArea()
                .contentShape(Rectangle())
                // CHOICE: a tap on the dimmed quiz goes back too, as the design's preview does.
                .onTapGesture(perform: onBack)
                .accessibilityHidden(true)
            SheetSurface {
                // CHOICE: `body` (15/22, 400); the design's heading is 15/22 at 500, which
                // no style holds.
                RunningText(Self.heading(citation: citation, chartLabel: chartLabel),
                            style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                    .foregroundStyle(Midad.inkMuted)
                ParadigmGrid(layout, cells: cells, columnHeads: columnHeads)
                Button(backLabel, action: onBack)
                    .buttonStyle(.midadPrimary)
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityAddTraits(.isModal)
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
