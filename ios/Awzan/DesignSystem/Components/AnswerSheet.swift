// The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.

import SwiftUI

/// The answer sheet: four blocks and one action, on the raised panel docked to the
/// bottom.
///
///     ✕ Not quite                              [▦ Full table]
///     Four rows right · **Pronoun**
///     missed.
///     “she helps / will help” · “you (m)
///     help / will help”
///     (a typed answer's diff, on a miss)
///     تَنْصُرُ                               from نَصَرَ يَنْصُرُ · Form I
///     هِيَ       مَرْفُوع      مَعْرُوف      مُضَارِع
///     she        marfūʿ       maʿrūf       present
///     💡 **Pronoun**
///        In the muḍāriʿ, هِيَ and أَنْتَ are written the same: … تَكْتُبُ
///     [            Continue            ]
///
/// The verdict is a mark, a word and a colour together. Every Arabic run in the
/// facts, notes and tips is isolated.
///
/// It stands at one of two heights. Short, it shows the verdict, the note (or, when it
/// is given one, a line that opens the sheet in the note's place), Full table and Continue; a short sheet whose every block fits its short room shows them all and
/// has no handle. Tall, it shows every block; with less tall room than it needs, the
/// head and Continue stay put and the diff, the facts and the tips scroll between
/// them (with the readings, at the accessibility text sizes).
///
/// A drag anywhere on it moves it between the two, as a system sheet's does: its foot and
/// Continue stay at the bottom, its top follows the finger, and what is below the head
/// slides in or out above Continue. On a tall sheet's details that scroll, a drag up
/// scrolls them, and a drag down scrolls them back to their top and then closes the sheet
/// (AnswerSheetDragTracker). Let go, it settles at the nearer height, the finger's speed
/// counted, with a spring (at once under Reduce Motion). A tap on its handle moves it the
/// same way: one openness, from 0 short to 1 tall, sets the sheet's height, whether a
/// finger or the spring moves it. The readings fade in as it opens, since beside Full
/// table they can start above the short head's foot.
///
/// CHOICE: the quiz screen docks it as a bottom inset, raises it, keeps which height
/// it rests at and measures its room, and plays the success or error haptic; the sheet
/// draws the height it is given, and follows a drag between the two itself.
///
/// CHOICE: a short sheet leaves its readings to the tall one, with the facts,
/// so the short head is the verdict, the note and Full table.
///
/// The verdict, the note and the readings stand in one column beside Full table, as
/// the design draws them; at the accessibility text sizes Full table goes under the note
/// (AnswerSheetHead). ACCEPTED TRADE-OFF: three readings in that column run to four
/// lines.
///
/// CHOICE: the verdict is a VerdictMark, which carries its own colours, so a ✓ can't be
/// drawn in `missedVerdict`, the red a miss is drawn in here. The texts come as shown:
/// each reading with its quotation marks.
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
    private let openLine: String?
    private let readings: [String]
    private let fullTable: AnswerSheetButton?
    private let diff: AnswerDiff?
    private let facts: AnswerSheetFacts
    private let tips: [AnswerSheetTip]
    private let continueButton: AnswerSheetButton
    private let quitButton: AnswerSheetButton?
    private let height: AnswerSheetHeight
    private let room: AnswerSheetRoom

    /// The details' own height, which their scroll view keeps to. Nil until they are
    /// first laid out.
    @State private var detailsHeight: CGFloat?
    /// The sheet's height with every block and no handle, which a short sheet's room
    /// is checked against. Nil until it is first laid out.
    @State private var everyBlockHeight: CGFloat?
    /// The sheet's height with its window shut: the bar, Continue and the space round
    /// them, which the tall room is shared with. Nil until it is first laid out.
    @State private var frameHeight: CGFloat?
    /// How far a finger has moved the sheet from where it rests, down positive; 0 with
    /// no drag.
    @State private var dragOffset: CGFloat = 0
    /// The window's short and tall heights, as it lays the blocks out: the short head's
    /// height, and the blocks' at the tall window. Nil until first laid out.
    @State private var shortHeadHeight: CGFloat?
    @State private var tallBlocksHeight: CGFloat?
    /// The details' scroll view, which a drag on the sheet reads and stops.
    @State private var detailsScroll = AnswerSheetDetailsScroll()
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - verdict: ✓ for a right answer, ✕ for a wrong one. Its colour is the verdict's.
    ///   - verdictWord: `Correct` or `Not quite`.
    ///   - verdictNote: the line under the verdict, such as which parse rows were missed,
    ///     in parts so each axis name can be set in semibold; nil for none.
    ///   - openLine: the words of a line that stands in for the note while the sheet is
    ///     short with more to show, and opens it as its handle does; nil keeps the note.
    ///     Left out, it is nil.
    ///   - readings: the word's English, once for each reading its spelling admits; empty
    ///     draws no line.
    ///   - fullTable: the small button that opens the table; nil when the question names
    ///     no chart, as a derived noun's doesn't.
    ///   - diff: a typed answer's miss; nil otherwise.
    ///   - facts: the word, where it is from, its facts in one line, and its notes.
    ///   - tips: one for each missed row that has one, in card order, each under its row's
///     name; empty draws nothing.
    ///   - continueButton: the one full-width action: `Continue`, or `See results` on
    ///     the last question.
    ///   - quitButton: Quit, left of Continue, while a quiz is running; nil draws none, as
    ///     on a sheet drawn outside a quiz. Left out, it is nil.
    ///   - height: short or tall, with what the handle does there.
    ///   - room: how much of the screen the sheet may take.
    public init(
        verdict: VerdictMark,
        verdictWord: String,
        verdictNote: [AnswerSheetNotePart]?,
        // CHOICE: the open line defaults to none, as Quit does, so the sheets drawn
        // outside a quiz keep their note.
        openLine: String? = nil,
        readings: [String],
        fullTable: AnswerSheetButton?,
        diff: AnswerDiff?,
        facts: AnswerSheetFacts,
        tips: [AnswerSheetTip],
        continueButton: AnswerSheetButton,
        // CHOICE: Quit defaults to none, so the sheets drawn outside a quiz stay as they
        // are and only the quiz names it.
        quitButton: AnswerSheetButton? = nil,
        height: AnswerSheetHeight,
        room: AnswerSheetRoom
    ) {
        self.verdict = verdict
        self.verdictWord = verdictWord
        self.verdictNote = verdictNote
        self.openLine = openLine
        self.readings = readings
        self.fullTable = fullTable
        self.diff = diff
        self.facts = facts
        self.tips = tips
        self.continueButton = continueButton
        self.quitButton = quitButton
        self.height = height
        self.room = room
    }

    public var body: some View {
        SheetSurface(grabBar: grabBar, drag: nil) {
            AnswerSheetWindow(openness: openness, tallLimit: tallWindowLimit) {
                blocks
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tallBlocksHeight = $0 }
                // The short head is measured with the open line, as a short sheet draws it.
                head(drawsReadings: false, openLine: openLine.map { AnswerSheetButton($0) {} })
                    .hidden()
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { shortHeadHeight = $0 }
            }
            // The blocks past the window's foot are out of sight. The 4pt more on each
            // side keep a pressed button's 1pt drop in sight.
            .clipShape(Rectangle().inset(by: -Midad.space1))
            continueAction
        }
        .gesture(pan)
        .background(alignment: .top) { measured }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Whether the sheet rests at its tall height, every block in view.
    ///
    /// Used by: blocks, head(drawsReadings:openLine:), openLineButton, otherHeight, pan and openness.
    private var standsTall: Bool {
        Self.drawsEveryBlock(at: height, shortRoom: room.short, everyBlockHeight: everyBlockHeight)
    }

    /// What moves the sheet to its other height: open on a short sheet, close on a tall
    /// one. Nil on a short sheet that shows every block, which has nothing to open.
    ///
    /// Used by: grabBar, pan and settle(after:).
    private var otherHeight: AnswerSheetButton? {
        switch height {
        case .short(let open): standsTall ? nil : open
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

    /// The drag between the two heights, from anywhere on the sheet. It never starts on a
    /// sheet with no other height, or before both heights are measured.
    ///
    /// Used by: the body.
    private var pan: AnswerSheetPan {
        AnswerSheetPan(restsTall: standsTall, travel: otherHeight == nil ? nil : travel,
                       detailsScroll: detailsScroll,
                       moved: { dragOffset = $0 },
                       ended: settle(after:))
    }

    /// Settles a let-go sheet: at its other height, or back where it rests, with the
    /// spring a tap on the handle uses. The drag's offset and the height it rests at
    /// change together, so the sheet springs from where the finger left it.
    ///
    /// Used by: pan, when the finger lifts or the drag is cancelled.
    private func settle(after release: AnswerSheetDragTracker.Release) {
        switch release {
        case .untouched:
            break
        case .back:
            withAnimation(settleMotion) { dragOffset = 0 }
        case .otherHeight:
            withAnimation(settleMotion) {
                dragOffset = 0
                otherHeight?.action()
            }
        }
    }

    /// How far apart the window's two heights are; nil until both are measured.
    ///
    /// Used by: pan and openness.
    private var travel: CGFloat? {
        guard let shortHeadHeight, let tallBlocksHeight else { return nil }
        return tallBlocksHeight - shortHeadHeight
    }

    /// How far open the sheet stands, from 0 short to 1 tall, where it rests moved by the
    /// finger. Until both heights are measured, where it rests.
    ///
    /// Used by: the body, for the window's height; head(drawsReadings:), for the readings' fade.
    private var openness: CGFloat {
        let resting: CGFloat = standsTall ? 1 : 0
        guard let travel, travel > 0 else { return resting }
        return resting - dragOffset / travel
    }

    /// The most the window may stand when tall: the tall room less the bar, Continue and
    /// the space round them. Nil until both are known, and the window then shows every
    /// block.
    ///
    /// Used by: the body, for the window.
    private var tallWindowLimit: CGFloat? {
        guard let tall = room.tall, let frameHeight else { return nil }
        return tall - frameHeight
    }

    /// How the sheet settles after a drag or a tap on its handle.
    ///
    /// Used by: grabBar, openLineButton and settle(after:).
    private var settleMotion: Animation? {
        SheetDrag.settleMotion(reduceMotion: reduceMotion)
    }

    /// Two copies of the sheet, unseen, at their own heights: one with every block and no
    /// handle, which measures that height and the details' own; and one with its window
    /// shut, which measures the bar, Continue and the space round them.
    ///
    /// Used by: the body, behind the sheet.
    private var measured: some View {
        ZStack(alignment: .top) {
            SheetSurface(grabBar: nil, drag: nil) {
                head(drawsReadings: !readingsScroll, openLine: nil)
                measuredScrolled
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { detailsHeight = $0 }
                continueAction
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { everyBlockHeight = $0 }
            SheetSurface(grabBar: .drawn, drag: nil) {
                Color.clear.frame(height: 0)
                continueAction
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { frameHeight = $0 }
        }
        .hidden()
    }

    /// What the scroll view holds, for the measured copy: the readings and the details,
    /// or the details alone.
    ///
    /// Used by: measured.
    @ViewBuilder private var measuredScrolled: some View {
        if readingsScroll { scrolledReadingsAndDetails } else { details }
    }

    /// The head with its readings, then the details, which scroll when the tall window
    /// is short of room; at the accessibility sizes the readings scroll with them.
    ///
    /// Used by: the body, in the window.
    @ViewBuilder private var blocks: some View {
        if readingsScroll {
            VStack(alignment: .leading, spacing: Midad.space3) {
                head(drawsReadings: false, openLine: openLineButton)
                scrolling(scrolledReadingsAndDetails)
            }
        } else {
            VStack(alignment: .leading, spacing: Midad.space3) {
                head(drawsReadings: true, openLine: openLineButton)
                // The details straight in the scroll view: a stack round them moves them
                // by a fraction of a point.
                scrolling(details)
            }
        }
    }

    /// The scroll view the tall window's lower part sits in. A short sheet keeps it from
    /// VoiceOver and, out of sight, from touches.
    ///
    /// Used by: blocks.
    private func scrolling(_ content: some View) -> some View {
        ScrollView { content.background(AnswerSheetDetailsScrollProbe(detailsScroll: detailsScroll)) }
            .scrollBounceBehavior(.basedOnSize)
            // As tall as what it scrolls, or as much as the head and Continue leave.
            .frame(idealHeight: detailsHeight, maxHeight: detailsHeight)
            .allowsHitTesting(standsTall)
            .accessibilityHidden(!standsTall)
    }

    /// Whether the readings scroll with the details rather than stand in the head: at
    /// the accessibility sizes, where Full table stacks under the note, so what stays
    /// put on a tall sheet is the short head, which fits.
    ///
    ///     .large            ✕ Not quite · note · readings  [Full table]  | scroll: details
    ///     .accessibility5   ✕ Not quite · note · [Full table]            | scroll: readings, details
    ///
    /// Used by: blocks and measured.
    private var readingsScroll: Bool {
        AnswerSheetHead.stacksFullTable(at: dynamicTypeSize)
    }

    /// The readings, fading in as the sheet opens, then the details.
    ///
    /// Used by: blocks and measured, when the readings scroll.
    private var scrolledReadingsAndDetails: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let readingLine = Self.readingLine(readings) {
                AnswerSheetHead.readingText(readingLine)
                    .opacity(openness)
            }
            details
        }
    }

    /// A typed miss's diff, the facts and the tips.
    ///
    /// Used by: blocks, through scrolling; scrolledReadingsAndDetails; measured.
    private var details: some View {
        AnswerSheetDetails(diff: diff, facts: facts, tips: tips)
    }

    /// Continue under the thumb, with Quit to its left while a quiz is running.
    ///
    /// Used by: the body, under the window; measured.
    private var continueAction: some View {
        QuitActionRow(quit: quitButton) {
            Button(continueButton.label, action: continueButton.action)
                .buttonStyle(.midadPrimary)
        }
        .padding(.top, Midad.space1)
    }

    /// The line that opens the sheet, while it rests short with more to show and has
    /// one; nil otherwise, and the head draws the note.
    ///
    /// Used by: blocks.
    private var openLineButton: AnswerSheetButton? {
        guard let openLine, case .short(let open) = height,
              Self.drawsOpenLine(at: height, drawsEveryBlock: standsTall) else { return nil }
        return AnswerSheetButton(openLine) { withAnimation(settleMotion) { open.action() } }
    }

    /// The verdict, the note or the open line, and the readings, with Full table beside
    /// them or, at the accessibility sizes, under the note. The readings fade in as the
    /// sheet opens.
    ///
    /// Used by: blocks; the body, for the short head it measures; measured.
    private func head(drawsReadings: Bool, openLine: AnswerSheetButton?) -> some View {
        AnswerSheetHead(
            verdict: verdict, verdictWord: verdictWord, verdictNote: verdictNote, openLine: openLine,
            readingLine: drawsReadings ? Self.readingLine(readings) : nil,
            readingsOpacity: openness, readingsHiddenFromVoiceOver: !standsTall,
            fullTable: fullTable
        )
    }
}
