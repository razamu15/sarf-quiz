// The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.

import SwiftUI

/// A button the sheet draws: what it says, and what a tap does.
///
/// CHOICE: it lives beside AnswerSheet, which takes it, so an optional button is one
/// optional value rather than a label and an action that must both be there or not.
///
/// Used by: AnswerSheet's Full table and Continue buttons, which QuizAnswerSheetSection makes.
public struct AnswerSheetButton {
    public let label: String
    public let action: () -> Void

    public init(_ label: String, action: @escaping () -> Void) {
        self.label = label
        self.action = action
    }
}

/// One tip as the sheet draws it: its text, and whether the lightbulb sits beside it.
///
/// CHOICE: it lives beside AnswerSheet, which builds it.
///
/// Used by: AnswerSheet, and AnswerSheetTests.
public struct AnswerSheetTip: Equatable, Sendable {
    public let text: String
    public let hasLightbulb: Bool
}

/// The answer sheet: four blocks and one action, on the raised panel docked to the
/// bottom.
///
///     ✕ Not quite                                   [▦ Full table]
///     Four rows right · Who the doer can be missed one.
///     “she helps / will help” · “you (m) help / will help”
///     (a typed answer's diff, on a miss)
///     تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ.
///     💡 The تـ prefix serves both هِيَ and أَنْتَ.
///     [            Continue            ]
///
/// The verdict is a mark, a word and a colour together. Every Arabic run in the
/// explanation and the tips is isolated.
///
/// Given less height than it needs, the head and Continue stay put and the diff,
/// the explanation and the tips scroll between them.
///
/// CHOICE: the quiz screen docks it as a bottom inset, raises it, caps its height,
/// and plays the success or error haptic; the sheet only draws.
///
/// CHOICE: the note and the readings run the sheet's full width under the verdict
/// and Full table, where the design keeps them in a column beside the button: three
/// readings in that column ran to four lines.
///
/// CHOICE: the verdict is a VerdictMark, which carries its own colour, so a ✓ can't be
/// drawn in `wrong`. The texts come as shown: each reading with its quotation marks.
///
/// CHOICE: the diff slot takes an AnswerDiff, not any view, so a typed answer's miss is
/// the one thing it can hold.
///
/// Used by: QuizAnswerSheetSection, the quiz screen's bottom inset; the gallery's
/// QuizComponentsBench.
public struct AnswerSheet: View {
    private let verdict: VerdictMark
    private let verdictWord: String
    private let verdictNote: String?
    private let readings: [String]
    private let fullTable: AnswerSheetButton?
    private let diff: AnswerDiff?
    private let explanation: String
    private let tips: [AnswerSheetTip]
    private let continueButton: AnswerSheetButton

    @ScaledMetric(relativeTo: .title3) private var verdictMarkSize: CGFloat = 20
    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    /// - Parameters:
    ///   - verdict: ✓ for a right answer, ✕ for a wrong one. Its colour is the verdict's.
    ///   - verdictWord: `Correct` or `Not quite`.
    ///   - verdictNote: the line under the verdict, such as which parse rows were missed;
    ///     nil for none.
    ///   - readings: the word's English, once for each reading its spelling admits; empty
    ///     draws no line.
    ///   - fullTable: the small button that opens the table; nil when the question names
    ///     no chart, as a derived noun's doesn't.
    ///   - diff: a typed answer's miss; nil otherwise.
    ///   - explanation: the paragraph about the word, with its Arabic in it.
    ///   - tips: two at most, already chosen; empty draws nothing.
    ///   - continueButton: the one full-width action: `Continue`, or `See results` on
    ///     the last question.
    public init(
        verdict: VerdictMark,
        verdictWord: String,
        verdictNote: String?,
        readings: [String],
        fullTable: AnswerSheetButton?,
        diff: AnswerDiff?,
        explanation: String,
        tips: [String],
        continueButton: AnswerSheetButton
    ) {
        self.verdict = verdict
        self.verdictWord = verdictWord
        self.verdictNote = verdictNote
        self.readings = readings
        self.fullTable = fullTable
        self.diff = diff
        self.explanation = explanation
        self.tips = Self.drawnTips(tips)
        self.continueButton = continueButton
    }

    /// The readings on one line, joined by ` · `; nil when there are none.
    ///
    ///     ["“she helps / will help”", "“you (m) help / will help”"]
    ///         →  “she helps / will help” · “you (m) help / will help”
    ///
    /// Used by: the body, and AnswerSheetTests.
    nonisolated static func readingLine(_ readings: [String]) -> String? {
        readings.isEmpty ? nil : readings.joined(separator: " · ")
    }

    /// The tips as drawn: the lightbulb beside the first only, so two tips read as one
    /// note.
    ///
    /// CHOICE: a third tip stops the app rather than being dropped, because choosing the
    /// two is the caller's.
    ///
    /// Used by: the init, and AnswerSheetTests.
    nonisolated static func drawnTips(_ tips: [String]) -> [AnswerSheetTip] {
        precondition(tips.count <= 2, "a sheet shows at most two tips, not \(tips.count)")
        return tips.enumerated().map { index, text in
            AnswerSheetTip(text: text, hasLightbulb: index == 0)
        }
    }

    public var body: some View {
        SheetSurface {
            head
            // Offered what the head and Continue leave, after them.
            ViewThatFits(in: .vertical) {
                details
                ScrollView { details }
            }
            .layoutPriority(-1)
            Button(continueButton.label, action: continueButton.action)
                .buttonStyle(.midadPrimary)
                .padding(.top, Midad.space1)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private var head: some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(alignment: .center, spacing: Midad.space3) {
                HStack(spacing: Midad.space2) {
                    verdict.image(size: verdictMarkSize)
                    Text(verdictWord)
                        .typeStyle(.verdict)
                        .foregroundStyle(verdict.color)
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                if let fullTable {
                    // CHOICE: the small outlined button, the one small-button look. The
                    // design draws this one as a capsule, a shape it keeps for read-only pills.
                    Button(action: fullTable.action) {
                        Label(fullTable.label, systemImage: "square.grid.2x2")
                    }
                    .buttonStyle(.midadSmall)
                    .fixedSize()
                }
            }
            if let verdictNote {
                // CHOICE: the note is plain. The design sets the missed row's name in
                // bold, which a plain string can't carry.
                RunningText(verdictNote, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                    .foregroundStyle(Midad.inkMuted)
            }
            if let readingLine = Self.readingLine(readings) {
                Text(readingLine)
                    .typeStyle(.reading)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// The blocks between the head and Continue: a typed miss's diff, the
    /// explanation, the tips. They scroll when the sheet is short of room.
    private var details: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let diff { diff }
            RunningText(explanation, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                .foregroundStyle(Midad.ink)
            if !tips.isEmpty { tipList }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var tipList: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            ForEach(Array(tips.enumerated()), id: \.offset) { _, tip in
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    // The second tip keeps the lightbulb's column, so both line up.
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .opacity(tip.hasLightbulb ? 1 : 0)
                        .accessibilityHidden(true)
                    // CHOICE: `body` (15/22); the design's tip is 14/21, which no style holds.
                    RunningText(tip.text, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                        .foregroundStyle(Midad.inkMuted)
                }
            }
        }
        .padding(.top, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Midad.line).frame(height: 1) }
    }
}

// MARK: - Previews

/// The design's samples: a parse card with one row missed, a typed miss, and a right
/// derived-noun answer, which names no chart.
@MainActor private enum AnswerSheetSamples {
    static func parseMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: "Four rows right · Who the doer can be missed one.",
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            explanation: "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike. One written form, two pronouns.",
            tips: [
                "The تـ prefix serves both هِيَ and أَنْتَ — only context separates them.",
                "Every muḍāriʿ opens with one of أ ن ي ت, remembered as one word: أَنَيْتُ.",
            ],
            continueButton: AnswerSheetButton("Continue") {}
        )
    }

    static func typedMiss() -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: nil,
            readings: ["“he appears / will appear”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: AnswerDiff(typed: "يَظْهَرَ", typedLabel: "You wrote", expected: "يَظْهَرُ", expectedLabel: "Correct",
                             divergeAt: 3, note: "It diverges at letter 4."),
            explanation: "يَظْهَرُ is فِعْل مُضَارِع مَرْفُوع, Form I, from ظَهَرَ يَظْهَرُ.",
            tips: [],
            continueButton: AnswerSheetButton("See results") {}
        )
    }

    static func derivedRight() -> AnswerSheet {
        AnswerSheet(
            verdict: .tick, verdictWord: "Correct",
            verdictNote: nil,
            readings: [],
            fullTable: nil,
            diff: nil,
            explanation: "مُسْتَمِدّ is the اسْم فَاعِل of اِسْتَمَدَّ, Form X.",
            tips: [],
            continueButton: AnswerSheetButton("Continue") {}
        )
    }
}

@MainActor private func sheetSamples() -> some View {
    VStack(spacing: Midad.space6) {
        AnswerSheetSamples.parseMiss()
        AnswerSheetSamples.typedMiss()
        AnswerSheetSamples.derivedRight()
    }
    .frame(width: 390)
    .padding(.vertical, Midad.space6)
    .background(Midad.ground)
}

#Preview("AnswerSheet · every state", traits: .sizeThatFitsLayout) { sheetSamples() }

#Preview("AnswerSheet · Night", traits: .sizeThatFitsLayout) {
    sheetSamples().preferredColorScheme(.dark)
}

#Preview("AnswerSheet · largest text", traits: .sizeThatFitsLayout) {
    sheetSamples().environment(\.dynamicTypeSize, .accessibility5)
}
