// The feedback that rises from the bottom once a question is graded: the verdict, the word explained, and Continue.

import SwiftUI

/// The answer sheet: four blocks and one action, on the raised panel docked to the
/// bottom, under a tinted pull bar that opens it.
///
///     ╭──────────────────── ▬ ────────────────────╮
///     │                ⌃ See why                   │
///     ✕ Not quite                              [▦ Full table]
///     1 mistake
///     (a typed answer's diff, on a miss)
///     [ن] [ص] [ر]                          تَنْصُرُ
///     نَصَرَ يَنْصُرُ                          feminine
///     Form I · bāb نَصَرَ يَنْصُرُ     singular · 3rd person
///     Tense      Voice      Iʿrāb
///     مُضَارِع     مَعْرُوف     مَرْفُوع
///     present    maʿrūf     marfūʿ
///     ✕ Pronoun
///     💡 **Pronoun**
///        In the muḍāriʿ هِيَ and أَنْتَ are always written the same. … تَنْصُرُ
///     [        (!) Report an error         ]
///     [            Continue            ]
///
/// The verdict is a mark, a word and a colour together. Every Arabic run in the
/// facts, notes and tips is isolated.
///
/// It stands at one of two heights. Short, it shows the verdict, its note, Full table
/// and Continue, under its pull bar, which says what opening it shows: *See why* after a
/// miss, *See the word* after a right answer. A short sheet whose every block fits its
/// short room shows them all and has no bar. Tall, it shows every block; with less tall
/// room than it needs, the head and Continue stay put and the diff, the facts and the
/// tips scroll between them.
///
/// A drag anywhere on it moves it between the two, as a system sheet's does: its foot and
/// Continue stay at the bottom, its top follows the finger, and what is below the head
/// slides in or out above Continue. On a tall sheet's details that scroll, a drag up
/// scrolls them, and a drag down scrolls them back to their top and then closes the sheet
/// (AnswerSheetDragTracker). Let go, it settles at the nearer height, the finger's speed
/// counted, with a spring (at once under Reduce Motion). A tap on its pull bar moves it
/// the same way: one openness, from 0 short to 1 tall, sets the sheet's height, whether a
/// finger or the spring moves it. The bar's words fade as it opens, and a down chevron
/// takes their place.
///
/// CHOICE: the quiz screen docks it as a bottom inset, raises it, keeps which height
/// it rests at and measures its room, and plays the success or error haptic; the sheet
/// draws the height it is given, and follows a drag between the two itself.
///
/// The verdict and the note stand in one column beside Full table, as the design
/// draws them; at the accessibility text sizes Full table goes under the note
/// (AnswerSheetHead).
///
/// CHOICE: the verdict is a VerdictMark, which carries its own colours, so a ✓ can't be
/// drawn in `missedVerdict`, the red a miss is drawn in here. The texts come as shown.
///
/// A parse card with a missed row has two tabs under the head, the mistakes in front and
/// the details behind, and its short sheet never shows every block:
///
///     ✕ Not quite                              [▦ Full table]
///     [ Mistakes (3) |  Details  ]
///     Form                  ✕ III     ✓ I         ›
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
    private let incorrectRows: [String]?
    private let fullTable: AnswerSheetButton?
    private let diff: AnswerDiff?
    private let facts: AnswerSheetFacts
    private let tips: [AnswerSheetTip]
    private let mistakes: AnswerSheetMistakes?
    private let endButton: IconAction?
    private let foot: AnswerSheetFoot
    private let closedFoot: AnswerSheetFoot?
    private let height: AnswerSheetHeight
    private let room: AnswerSheetRoom

    /// Which tab is in front, on a sheet with mistakes.
    @State private var pane = Pane.mistakes
    /// The height of what scrolls, the taller of the two tabs', which the scroll view keeps
    /// to, so changing tabs moves nothing. Nil until first laid out.
    @State private var detailsHeight: CGFloat?
    /// The sheet's height with every block and no bar, which a short sheet's room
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

    /// - Parameters:
    ///   - verdict: ✓ for a right answer, ✕ for a wrong one. Its colour is the verdict's.
    ///   - verdictWord: `Correct` or `Not quite`.
    ///   - verdictNote: the line under the verdict, such as how many parse rows were
    ///     wrong; nil for none.
    ///   - incorrectRows: the names of the parse rows that were wrong, which the open
    ///     sheet draws as crossed pills under the facts; nil for none.
    ///   - fullTable: the small button that opens the table; nil when the question names
    ///     no chart, as a derived noun's doesn't.
    ///   - diff: a typed answer's miss; nil otherwise.
    ///   - facts: the word, where it comes from, its facts in a grid, and its notes.
    ///   - tips: one for each missed row that has one, in card order, each under its row's
    ///     name; empty draws nothing.
    ///   - mistakes: a parse card's missed rows, which an open sheet has in a tab of their
    ///     own beside the details; nil draws the details alone. Left out, it is nil.
    ///   - endButton: a small outlined button after the tips, the last thing the open
    ///     sheet shows; nil draws none. Left out, it is nil.
    ///   - foot: the buttons at the foot while every block is in view.
    ///   - closedFoot: the buttons at the foot of a closed sheet with more to show; nil keeps
    ///     `foot` there. Left out, it is nil.
    ///   - height: short or tall, with what the pull bar does there. The short height's
    ///     button names what opening shows, `See why`, which the bar says.
    ///   - room: how much of the screen the sheet may take.
    public init(
        verdict: VerdictMark,
        verdictWord: String,
        verdictNote: String?,
        incorrectRows: [String]?,
        fullTable: AnswerSheetButton?,
        diff: AnswerDiff?,
        facts: AnswerSheetFacts,
        tips: [AnswerSheetTip],
        mistakes: AnswerSheetMistakes? = nil,
        endButton: IconAction? = nil,
        foot: AnswerSheetFoot,
        closedFoot: AnswerSheetFoot? = nil,
        height: AnswerSheetHeight,
        room: AnswerSheetRoom
    ) {
        self.verdict = verdict
        self.verdictWord = verdictWord
        self.verdictNote = verdictNote
        self.incorrectRows = incorrectRows
        self.fullTable = fullTable
        self.diff = diff
        self.facts = facts
        self.tips = tips
        self.mistakes = mistakes
        self.endButton = endButton
        self.foot = foot
        self.closedFoot = closedFoot
        self.height = height
        self.room = room
    }

    public var body: some View {
        SheetSurface(grabBar: grabBar, drag: nil) {
            AnswerSheetWindow(openness: openness, tallLimit: tallWindowLimit) {
                blocks
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tallBlocksHeight = $0 }
                head
                    .hidden()
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { shortHeadHeight = $0 }
            }
            // The blocks past the window's foot are out of sight. The 4pt more on each
            // side keep a pressed button's 1pt drop in sight.
            .clipShape(Rectangle().inset(by: -Midad.space1))
            footRow(standsTall ? foot : closedFoot ?? foot)
        }
        .gesture(pan)
        .background(alignment: .top) { measured }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// Whether the sheet rests at its tall height, every block in view.
    ///
    /// Used by: grabBar, otherHeight, pan and openness.
    private var standsTall: Bool {
        // A short sheet with mistakes waits to be opened, however little it holds.
        Self.drawsEveryBlock(at: height, shortRoom: mistakes == nil ? room.short : nil,
                             everyBlockHeight: everyBlockHeight)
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

    /// The pull bar, which a tap moves to the other height. Short, it says what opening
    /// shows and fades as the sheet opens; tall, it shows a down chevron alone.
    ///
    /// Used by: the body.
    private var grabBar: SheetGrabBar? {
        otherHeight.map { button in
            let words: String? = switch height {
            case .short(let open): open.label
            case .tall:            nil
            }
            return .pullBar(SheetPullBar(words: words, openness: openness, label: button.label) {
                withAnimation(settleMotion) { button.action() }
            })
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
    /// spring a tap on the pull bar uses. The drag's offset and the height it rests at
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
    /// Used by: the body, for the window's height; grabBar, for its words' fade.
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

    /// How the sheet settles after a drag or a tap on its pull bar.
    ///
    /// Used by: grabBar and settle(after:).
    private var settleMotion: Animation? {
        SheetDrag.settleMotion(reduceMotion: reduceMotion)
    }

    /// Two copies of the sheet, unseen, at their own heights: one with every block and no
    /// bar, which measures that height and the details' own; and one with its window
    /// shut, which measures the pull bar, Continue and the space round them.
    ///
    /// Used by: the body, behind the sheet.
    private var measured: some View {
        ZStack(alignment: .top) {
            SheetSurface(grabBar: nil, drag: nil) {
                head
                if let mistakes { tabs(mistakes) }
                ZStack(alignment: .top) {
                    if let mistakes { AnswerSheetMistakesPane(content: mistakes.content) }
                    details
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { detailsHeight = $0 }
                footRow(foot)
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { everyBlockHeight = $0 }
            SheetSurface(grabBar: .pullBar(SheetPullBar(words: nil, openness: 1, label: "") {}), drag: nil) {
                Color.clear.frame(height: 0)
                footRow(foot)
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { frameHeight = $0 }
        }
        .hidden()
    }

    /// The head, then the details, which scroll when the tall window is short of room.
    ///
    /// Used by: the body, in the window.
    private var blocks: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            head
            // The details straight in the scroll view: a stack round them moves them
            // by a fraction of a point.
            if let mistakes {
                tabs(mistakes)
                    .allowsHitTesting(standsTall)
                    .accessibilityHidden(!standsTall)
                switch pane {
                case .mistakes: scrolling(AnswerSheetMistakesPane(content: mistakes.content))
                case .details:  scrolling(details)
                }
            } else {
                scrolling(details)
            }
        }
    }

    /// The two tabs of a sheet with mistakes.
    ///
    /// Used by: pane; tabs(_:).
    private enum Pane: Hashable { case mistakes, details }

    /// The switch between the mistakes and the details, under the head.
    ///
    /// Used by: blocks; measured.
    private func tabs(_ mistakes: AnswerSheetMistakes) -> some View {
        SegmentedRow([Segment(.mistakes, english: mistakes.mistakesTab), Segment(.details, english: mistakes.detailsTab)],
                     selection: $pane)
            // At the largest text a tab's name shrinks rather than break inside a word.
            .lineLimit(1)
            .minimumScaleFactor(0.6)
    }

    /// The scroll view the tall window's lower part sits in. A short sheet keeps it from
    /// VoiceOver and, out of sight, from touches.
    ///
    /// Used by: blocks.
    private func scrolling(_ content: some View) -> some View {
        ScrollView { content.background(AnswerSheetDetailsScrollProbe(detailsScroll: detailsScroll)) }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            // As tall as what it scrolls, or as much as the head and Continue leave.
            .frame(idealHeight: detailsHeight, maxHeight: detailsHeight)
            .allowsHitTesting(standsTall)
            .accessibilityHidden(!standsTall)
    }

    /// A typed miss's diff, the facts, the wrong rows, the tips and the end button.
    ///
    /// Used by: blocks, through scrolling; measured.
    private var details: some View {
        AnswerSheetDetails(diff: diff, incorrectRows: incorrectRows, facts: facts, tips: tips, endButton: endButton)
    }

    /// The gold button under the thumb, with the outlined one to its left.
    ///
    /// Used by: the body, under the window; measured.
    private func footRow(_ foot: AnswerSheetFoot) -> some View {
        FootActionRow(side: foot.side) {
            Button(foot.main.label, action: foot.main.action)
                .buttonStyle(.midadPrimary)
        }
        .padding(.top, Midad.space1)
    }

    /// The verdict and the note, with Full table beside them or, at the accessibility
    /// sizes, under the note.
    ///
    /// Used by: blocks; the body, for the short head it measures; measured.
    private var head: some View {
        AnswerSheetHead(verdict: verdict, verdictWord: verdictWord, verdictNote: verdictNote, fullTable: fullTable)
    }
}
