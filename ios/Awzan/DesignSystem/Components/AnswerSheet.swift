// The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.

import SwiftUI

/// A button the sheet draws: what it says, and what a tap does.
///
/// CHOICE: it lives beside AnswerSheet, which takes it, so an optional button is one
/// optional value rather than a label and an action that must both be there or not.
///
/// Used by: AnswerSheet's Full table and Continue buttons, and AnswerSheetHeight's open
/// and close, which QuizAnswerSheetSection makes.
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
/// Used by: AnswerSheet, which builds it; AnswerSheetDetails, which draws it; and
/// AnswerSheetTests.
public struct AnswerSheetTip: Equatable, Sendable {
    public let text: String
    public let hasLightbulb: Bool
}

/// The answer sheet: four blocks and one action, on the raised panel docked to the
/// bottom.
///
///     ✕ Not quite                              [▦ Full table]
///     Four rows right · **Who the doer can be**
///     missed.
///     “she helps / will help” · “you (m)
///     help / will help”
///     (a typed answer's diff, on a miss)
///     تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ.
///     💡 The تـ prefix serves both هِيَ and أَنْتَ.
///     [            Continue            ]
///
/// The verdict is a mark, a word and a colour together. Every Arabic run in the
/// explanation and the tips is isolated.
///
/// It stands at one of two heights. Short, it draws the verdict, the note, Full table
/// and Continue, and its handle opens it; a short sheet whose every block fits its
/// room draws them all and has no handle. Tall, it draws every block, and its handle
/// closes it; offered less height than it needs, the head and Continue stay put and
/// the diff, the explanation and the tips scroll between them.
///
/// CHOICE: the quiz screen docks it as a bottom inset, raises it, keeps which height
/// it stands at and the short one's room, and plays the success or error haptic; the
/// sheet draws the height it is given.
///
/// CHOICE: a short sheet leaves its readings to the tall one, with the explanation,
/// so the short head is the verdict, the note and Full table.
///
/// The verdict, the note and the readings stand in one column beside Full table, as
/// the design draws them. ACCEPTED TRADE-OFF: three readings in that column run to
/// four lines.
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
    private let verdictNote: [AnswerSheetNotePart]?
    private let readings: [String]
    private let fullTable: AnswerSheetButton?
    private let diff: AnswerDiff?
    private let explanation: String
    private let tips: [AnswerSheetTip]
    private let continueButton: AnswerSheetButton
    private let height: AnswerSheetHeight

    @ScaledMetric(relativeTo: .title3) private var verdictMarkSize: CGFloat = 20
    /// The details' own height, which their scroll view keeps to. Nil until they are
    /// first laid out.
    @State private var detailsHeight: CGFloat?
    /// The sheet's height with every block and no handle, which a short sheet's room
    /// is checked against. Nil until it is first laid out.
    @State private var everyBlockHeight: CGFloat?

    /// - Parameters:
    ///   - verdict: ✓ for a right answer, ✕ for a wrong one. Its colour is the verdict's.
    ///   - verdictWord: `Correct` or `Not quite`.
    ///   - verdictNote: the line under the verdict, such as which parse rows were missed,
    ///     in parts so each axis name can be set in semibold; nil for none.
    ///   - readings: the word's English, once for each reading its spelling admits; empty
    ///     draws no line.
    ///   - fullTable: the small button that opens the table; nil when the question names
    ///     no chart, as a derived noun's doesn't.
    ///   - diff: a typed answer's miss; nil otherwise.
    ///   - explanation: the paragraph about the word, with its Arabic in it.
    ///   - tips: two at most, already chosen; empty draws nothing.
    ///   - continueButton: the one full-width action: `Continue`, or `See results` on
    ///     the last question.
    ///   - height: short or tall, with what the handle does there.
    public init(
        verdict: VerdictMark,
        verdictWord: String,
        verdictNote: [AnswerSheetNotePart]?,
        readings: [String],
        fullTable: AnswerSheetButton?,
        diff: AnswerDiff?,
        explanation: String,
        tips: [String],
        continueButton: AnswerSheetButton,
        height: AnswerSheetHeight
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
        self.height = height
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

    /// The note as one paragraph: its words plain, each axis name in semibold. The
    /// head sets its type style and ink.
    ///
    ///     [.plain("Three rows right · "), .axisName("Form"), .plain(" and "), .axisName("Tense"), .plain(" missed.")]
    ///         →  Three rows right · **Form** and **Tense** missed.
    ///
    /// Used by: the head, and AnswerSheetTests.
    static func noteText(_ parts: [AnswerSheetNotePart]) -> Text {
        parts.reduce(Text(verbatim: "")) { note, part in
            switch part {
            case .plain(let words): Text("\(note)\(Text(verbatim: words))")
            case .axisName(let name): Text("\(note)\(Text(verbatim: name).fontWeight(.semibold))")
            }
        }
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

    /// Whether the sheet draws every block: always when tall; when short, only once
    /// every block is measured to fit the room.
    ///
    ///     tall                                           every block
    ///     short, room 240, every block 190 tall          every block, and no handle
    ///     short, room 240, every block 410 tall          the head and Continue
    ///     short, the room or the height not yet known    the head and Continue
    ///
    /// Used by: the body, and AnswerSheetTests.
    nonisolated static func drawsEveryBlock(at height: AnswerSheetHeight, everyBlockHeight: CGFloat?) -> Bool {
        switch height {
        case .tall:
            return true
        case .short(let room, _):
            guard let room, let everyBlockHeight else { return false }
            return everyBlockHeight <= room
        }
    }

    public var body: some View {
        let drawsEveryBlock = Self.drawsEveryBlock(at: height, everyBlockHeight: everyBlockHeight)
        SheetSurface(grabBar: grabBar(drawsEveryBlock: drawsEveryBlock)) {
            head(drawsReadings: drawsEveryBlock)
            if drawsEveryBlock {
                ScrollView { details }
                    .scrollBounceBehavior(.basedOnSize)
                    // As tall as the details, or as much as the head and Continue leave.
                    .frame(idealHeight: detailsHeight, maxHeight: detailsHeight)
            }
            continueAction
        }
        .background(alignment: .top) { everyBlockMeasured }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The handle to the other height; none on a short sheet that draws every block,
    /// which has nothing to open.
    ///
    /// Used by: the body.
    private func grabBar(drawsEveryBlock: Bool) -> SheetGrabBar? {
        switch height {
        case .short(_, let open):
            drawsEveryBlock ? nil : .handle(label: open.label, dragTowards: .top, action: open.action)
        case .tall(let close):
            .handle(label: close.label, dragTowards: .bottom, action: close.action)
        }
    }

    /// The sheet with every block and no handle, at its own height and unseen. It
    /// measures that height, and the details' own, before the sheet is opened.
    ///
    /// Used by: the body, behind the sheet.
    private var everyBlockMeasured: some View {
        SheetSurface(grabBar: nil) {
            head(drawsReadings: true)
            details
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { detailsHeight = $0 }
            continueAction
        }
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { everyBlockHeight = $0 }
        .hidden()
    }

    /// A typed miss's diff, the explanation and the tips.
    ///
    /// Used by: the body, in its scroll view; everyBlockMeasured.
    private var details: some View {
        AnswerSheetDetails(diff: diff, explanation: explanation, tips: tips)
    }

    /// Continue, full width under the thumb.
    ///
    /// Used by: the body; everyBlockMeasured.
    private var continueAction: some View {
        Button(continueButton.label, action: continueButton.action)
            .buttonStyle(.midadPrimary)
            .padding(.top, Midad.space1)
    }

    /// The verdict, the note and the readings in one column, and Full table beside it,
    /// level with the verdict's top.
    ///
    /// Used by: the body; everyBlockMeasured.
    private func head(drawsReadings: Bool) -> some View {
        HStack(alignment: .top, spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: Midad.space2) {
                    verdict.image(size: verdictMarkSize)
                    Text(verdictWord)
                        .typeStyle(.verdict)
                        .foregroundStyle(verdict.color)
                }
                .accessibilityElement(children: .combine)
                if let verdictNote {
                    Self.noteText(verdictNote)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if drawsReadings, let readingLine = Self.readingLine(readings) {
                    Text(readingLine)
                        .typeStyle(.reading)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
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
    }
}

// MARK: - Previews

/// The design's samples: a parse card with one row missed, short and tall; a typed
/// miss, tall; and a right derived-noun answer, which names no chart, short with every
/// block fitting its room.
@MainActor private enum AnswerSheetSamples {
    static func parseMiss(_ height: AnswerSheetHeight) -> AnswerSheet {
        AnswerSheet(
            verdict: .cross, verdictWord: "Not quite",
            verdictNote: [.plain("Four rows right · "), .axisName("Who the doer can be"), .plain(" missed.")],
            readings: ["“she helps / will help”", "“you (m) help / will help”"],
            fullTable: AnswerSheetButton("Full table") {},
            diff: nil,
            explanation: "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike. One written form, two pronouns.",
            tips: [
                "The تـ prefix serves both هِيَ and أَنْتَ — only context separates them.",
                "Every muḍāriʿ opens with one of أ ن ي ت, remembered as one word: أَنَيْتُ.",
            ],
            continueButton: AnswerSheetButton("Continue") {},
            height: height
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
            continueButton: AnswerSheetButton("See results") {},
            height: Self.tall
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
            continueButton: AnswerSheetButton("Continue") {},
            height: .short(room: 400, open: AnswerSheetButton("Show the explanation") {})
        )
    }

    /// Short with too little room for every block, so the head and Continue.
    static let short = AnswerSheetHeight.short(room: 100, open: AnswerSheetButton("Show the explanation") {})
    static let tall = AnswerSheetHeight.tall(close: AnswerSheetButton("Hide the explanation") {})
}

@MainActor private func sheetSamples() -> some View {
    VStack(spacing: Midad.space6) {
        AnswerSheetSamples.parseMiss(AnswerSheetSamples.short)
        AnswerSheetSamples.parseMiss(AnswerSheetSamples.tall)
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
