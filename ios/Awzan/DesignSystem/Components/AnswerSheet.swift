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
/// It stands at one of two heights. Short, it shows the verdict, the note, Full table
/// and Continue; a short sheet whose every block fits its room shows them all and has
/// no handle. Tall, it shows every block; offered less height than it needs, the head
/// and Continue stay put and the diff, the explanation and the tips scroll between them.
///
/// A drag on it moves it between the two: the card follows the finger, Continue stays
/// at the foot, and what is below the head slides behind Continue as it closes. Let
/// go, it settles at the nearer height, the finger's speed counted, with a spring (at
/// once under Reduce Motion). A tap on its handle moves it too. The readings fade in
/// as it opens, since beside Full table they can start above the short head's foot.
///
/// CHOICE: the quiz screen docks it as a bottom inset, raises it, keeps which height
/// it stands at and the short one's room, and plays the success or error haptic; the
/// sheet draws the height it is given, and follows a drag between the two itself.
///
/// ACCEPTED TRADE-OFF: on a tall sheet whose details scroll, a drag starts only on
/// the bar, so the details keep their own drags.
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
    /// The finger's travel while it drags the sheet, down positive; 0 once it lifts.
    @GestureState private var dragTranslation: CGFloat = 0
    /// The window's short and tall heights, as it lays the blocks out: the short head's
    /// height, and the blocks' at the tall window. Nil until first laid out.
    @State private var shortHeadHeight: CGFloat?
    @State private var tallBlocksHeight: CGFloat?
    /// Whether the details at the tall window are taller than their room, so they
    /// scroll. Nil until first laid out.
    @State private var detailsScroll: Bool?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
    /// Used by: the head, and AnswerSheetTests.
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

    /// Whether the sheet shows every block at rest: always when tall; when short, only
    /// once every block is measured to fit the room.
    ///
    ///     tall                                           every block
    ///     short, room 240, every block 190 tall          every block, and no handle
    ///     short, room 240, every block 410 tall          the head and Continue
    ///     short, the room or the height not yet known    the head and Continue
    ///
    /// Used by: standsTall, and AnswerSheetTests.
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
        SheetSurface(grabBar: grabBar, drag: drag) {
            AnswerSheetWindow(standsTall: standsTall, dragTranslation: dragTranslation) {
                blocks
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tallBlocksHeight = $0 }
                head(drawsReadings: false)
                    .hidden()
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { shortHeadHeight = $0 }
            }
            // The blocks past the window's foot are out of sight. The 4pt more on each
            // side keep a pressed button's 1pt drop in sight.
            .clipShape(Rectangle().inset(by: -Midad.space1))
            continueAction
        }
        // Once the finger lifts, the sheet settles where the release took it.
        .animation(settleMotion, value: dragTranslation == 0)
        .background(alignment: .top) { everyBlockMeasured }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Whether the sheet rests at its tall height, every block in view.
    ///
    /// Used by: the body, blocks, head(drawsReadings:), otherHeight, drag, release and
    /// openness.
    private var standsTall: Bool {
        Self.drawsEveryBlock(at: height, everyBlockHeight: everyBlockHeight)
    }

    /// What moves the sheet to its other height: open on a short sheet, close on a tall
    /// one. Nil on a short sheet that shows every block, which has nothing to open.
    ///
    /// Used by: grabBar and drag.
    private var otherHeight: AnswerSheetButton? {
        switch height {
        case .short(_, let open): standsTall ? nil : open
        case .tall(let close): close
        }
    }

    /// The handle to the other height, which a tap moves the sheet to.
    ///
    /// Used by: the body.
    private var grabBar: SheetGrabBar? {
        otherHeight.map { button in
            .handle(label: button.label) { withAnimation(settleMotion) { button.action() } }
        }
    }

    /// The drag between the two heights, from anywhere on the sheet; on a tall sheet
    /// whose details scroll, from the bar alone.
    ///
    /// Used by: the body.
    private var drag: SheetDrag? {
        otherHeight.map { button in
            SheetDrag(reach: standsTall && detailsScroll == true ? .barAlone : .wholePanel,
                      translation: $dragTranslation) { translation, velocity in
                release(translation: translation, velocity: velocity, to: button)
            }
        }
    }

    /// Moves the sheet to its other height once the release would carry it past halfway
    /// there; short of that, it settles back. Until both heights are measured it settles
    /// back.
    ///
    /// Used by: drag, when the finger lifts.
    private func release(translation: CGFloat, velocity: CGFloat, to otherHeight: AnswerSheetButton) {
        guard let shortHeadHeight, let tallBlocksHeight else { return }
        let travel = tallBlocksHeight - shortHeadHeight
        // A tall sheet's other height is down, a short one's up.
        let otherStop = standsTall ? travel : -travel
        if SheetDrag.settlesAtOtherStop(translation: translation, velocity: velocity, otherStop: otherStop) {
            withAnimation(settleMotion) { otherHeight.action() }
        }
    }

    /// How far open the sheet stands, from 0 short to 1 tall, the drag included. Until
    /// both heights are measured, where it rests.
    ///
    /// Used by: head(drawsReadings:), for the readings' fade.
    private var openness: CGFloat {
        guard let shortHeadHeight, let tallBlocksHeight else { return standsTall ? 1 : 0 }
        return AnswerSheetWindow.openness(short: shortHeadHeight, tall: tallBlocksHeight,
                                          standsTall: standsTall, dragTranslation: dragTranslation)
    }

    /// How the sheet settles after a drag or a tap on its handle.
    ///
    /// Used by: the body, grabBar and release.
    private var settleMotion: Animation? {
        SheetDrag.settleMotion(reduceMotion: reduceMotion)
    }

    /// The sheet with every block and no handle, at its own height and unseen. It
    /// measures that height, and the details' own, before the sheet is opened.
    ///
    /// Used by: the body, behind the sheet.
    private var everyBlockMeasured: some View {
        SheetSurface(grabBar: nil, drag: nil) {
            head(drawsReadings: true)
            details
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { detailsHeight = $0 }
            continueAction
        }
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { everyBlockHeight = $0 }
        .hidden()
    }

    /// The head with its readings, then the details, which scroll when the tall window
    /// is short of room. A short sheet keeps the readings and the details from VoiceOver.
    ///
    /// Used by: the body, in the window.
    private var blocks: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            head(drawsReadings: true)
            ScrollView { details }
                .scrollBounceBehavior(.basedOnSize)
                // As tall as the details, or as much as the head and Continue leave.
                .frame(idealHeight: detailsHeight, maxHeight: detailsHeight)
                // Half a point allows for rounding.
                .onScrollGeometryChange(for: Bool.self) { $0.contentSize.height > $0.containerSize.height + 0.5 }
                    action: { _, scrolls in detailsScroll = scrolls }
                .accessibilityHidden(!standsTall)
        }
    }

    /// A typed miss's diff, the explanation and the tips.
    ///
    /// Used by: blocks, in its scroll view; everyBlockMeasured.
    private var details: some View {
        AnswerSheetDetails(diff: diff, explanation: explanation, tips: tips)
    }

    /// Continue, full width under the thumb.
    ///
    /// Used by: the body, under the window; everyBlockMeasured.
    private var continueAction: some View {
        Button(continueButton.label, action: continueButton.action)
            .buttonStyle(.midadPrimary)
            .padding(.top, Midad.space1)
    }

    /// The verdict, the note and the readings in one column, and Full table beside it,
    /// level with the verdict's top. The readings fade in as the sheet opens.
    ///
    /// Used by: blocks; the body, for the short head it measures; everyBlockMeasured.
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
                        .opacity(openness)
                        .accessibilityHidden(!standsTall)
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
