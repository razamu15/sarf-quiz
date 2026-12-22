// The six states an answer option or an answer chip can be in, and the look of each.

import SwiftUI

/// Where an answer is drawn: a full-width option, or a chip in a parse row. Most of
/// a state's look is the same on both; the fill of `picked` and `rest`, the text
/// colours and the shadow are not.
///
/// CHOICE: it lives beside AnswerState, the one type that reads it, as
/// RootTileSize lives beside RootTiles.
///
/// Used by: AnswerState's look, which AnswerOptionButton reads on `option` and
/// ChipRole on `chip`; TickBox, for its size and colours; and the gallery's
/// AnswerStateSwatch.
public enum AnswerSurface: CaseIterable, Sendable {
    /// A full-width answer option: `فِعْل مَاضٍ`, English leading, Arabic trailing.
    case option
    /// A chip in a row of the parse card: `she هِيَ`.
    case chip
}

/// One answer's state, worked out each time the view draws, never stored. Colour is
/// never the only signal: a right answer has a ✓, a missed one also the word
/// `missed` and a dashed border, and a wrong pick a ✕ and a strike. `rest` is only
/// dimmed.
///
/// تَنْصُرُ is هِيَ and أَنْتَ. Pick only هِيَ and Check: هِيَ is `correct`, أَنْتَ is
/// `missed`, and هُوَ is `rest`.
///
/// Used by: AnswerOptionButton and the answering Chip (through ChipRole), which draw
/// it; TickBox, AnswerPicking and AnswerCrossFade, which read it;
/// QuizModel.answerArea, which works it out for each option and chip; and the
/// gallery's AnswerStateSwatch.
public enum AnswerState: CaseIterable, Sendable {
    // CHOICE: the state with nothing done to it is `untouched`, not `none`, so it can
    // never be read as `Optional.none`.
    /// Not picked, before grading.
    case untouched
    /// Picked, before grading. Only a checklist or a parse row shows it: a one-tap
    /// answer is graded at once.
    case picked
    /// A right answer that was picked.
    case correct
    /// A right answer that was not picked.
    case missed
    /// A wrong answer that was picked.
    case wrong
    /// A wrong answer that was not picked.
    case rest

    // MARK: - Working it out

    /// The state before grading.
    ///
    /// Used by: QuizModel.answerArea, for each answer before Check; AnswerStateTests.
    public static func ungraded(isPicked: Bool) -> AnswerState {
        isPicked ? .picked : .untouched
    }

    /// The state after grading, from whether the answer is right and whether it was
    /// picked.
    ///
    /// CHOICE: the table from right-and-picked to a state lives here, beside the looks,
    /// so the quiz model calls it rather than writing the four cases again.
    ///
    /// Used by: QuizModel.answerArea, for each answer once checked; AnswerStateTests.
    public static func graded(isPicked: Bool, isRight: Bool) -> AnswerState {
        switch (isRight, isPicked) {
        case (true, true): .correct
        case (true, false): .missed
        case (false, true): .wrong
        case (false, false): .rest
        }
    }

    /// Whether the student picked it, before grading or after.
    ///
    /// Used by: TickBox.isTicked(for:), so a graded chip's box keeps what was ticked.
    public var wasPicked: Bool {
        switch self {
        case .picked, .correct, .wrong: true
        case .untouched, .missed, .rest: false
        }
    }

    /// Graded states take no taps, and an option hides its tick box.
    public var isGraded: Bool {
        switch self {
        case .untouched, .picked: false
        case .correct, .missed, .wrong, .rest: true
        }
    }

    // MARK: - The look

    /// The answer's background: `correctSoft` once picked right, `wrongSoft` once
    /// picked wrong.
    public func fill(on surface: AnswerSurface) -> Color {
        switch (self, surface) {
        case (.untouched, _): Midad.raised
        // CHOICE: a picked chip takes the chosen chip's fill, so a parse row reads
        // like Practice's chips; a picked option only tints. The spec's table gives
        // both the tint; the design's chip states give the chip the fill.
        case (.picked, .option): Midad.selectSoft
        case (.picked, .chip): Midad.select
        case (.correct, _): Midad.correctSoft
        case (.missed, _): Midad.raised
        case (.wrong, _): Midad.wrongSoft
        // A chip at rest steps back off its box; an option keeps its box.
        case (.rest, .option): Midad.raised
        case (.rest, .chip): .clear
        }
    }

    /// The border's colour: `selectLine` while picked, `correct` or `wrong` once graded,
    /// the faint `line` at rest.
    public var borderColor: Color {
        switch self {
        case .untouched: Midad.lineStrong
        case .picked: Midad.selectLine
        case .correct, .missed: Midad.correct
        case .wrong: Midad.wrong
        case .rest: Midad.line
        }
    }

    /// The border's width and dash: 2pt once graded right or wrong, and dashed for a
    /// right answer that was missed.
    public var borderStyle: StrokeStyle {
        switch self {
        case .untouched, .picked, .rest: StrokeStyle(lineWidth: 1)
        case .correct, .wrong: StrokeStyle(lineWidth: 2)
        case .missed: StrokeStyle(lineWidth: 2, dash: [6, 4])
        }
    }

    /// The ✓ or ✕ drawn on the answer.
    public var mark: VerdictMark? {
        switch self {
        case .untouched, .picked, .rest: nil
        case .correct, .missed: .tick
        case .wrong: .cross
        }
    }

    /// The word after the English, drawn in the colour of `mark`, which every state
    /// with a word has: `you (m) · missed`.
    public var word: String? {
        switch self {
        case .missed: "missed"
        case .untouched, .picked, .correct, .wrong, .rest: nil
        }
    }

    /// A wrong pick has its English struck through, so the cross is not the only sign.
    public var strikesEnglish: Bool {
        self == .wrong
    }

    /// The colour of the English half, and of a form numeral.
    public func englishInk(on surface: AnswerSurface) -> Color {
        switch (self, surface) {
        // An option's English is always the quieter half; its Arabic leads.
        case (_, .option): Midad.inkMuted
        case (.picked, .chip): Midad.onSelect
        case (.rest, .chip): Midad.inkFaint
        case (.untouched, .chip), (.correct, .chip), (.missed, .chip), (.wrong, .chip): Midad.ink
        }
    }

    /// The colour of the Arabic half.
    public func arabicInk(on surface: AnswerSurface) -> Color {
        switch (self, surface) {
        case (.rest, .option): Midad.inkMuted
        case (_, .option): Midad.ink
        case (.picked, .chip): Midad.onSelect
        case (.rest, .chip): Midad.inkFaint
        case (.untouched, .chip), (.correct, .chip), (.missed, .chip), (.wrong, .chip): Midad.inkMuted
        }
    }

    /// An option lifts off the page until it is graded; a chip never does.
    public func shadow(on surface: AnswerSurface) -> MidadShadow? {
        switch surface {
        case .option: isGraded ? nil : .raised
        case .chip: nil
        }
    }
}

#Preview("AnswerState · every state, both surfaces", traits: .sizeThatFitsLayout) {
    AnswerStateSwatch.table
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("AnswerState · Night", traits: .sizeThatFitsLayout) {
    AnswerStateSwatch.table
        .padding(Midad.space4)
        .background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("AnswerState · largest text", traits: .sizeThatFitsLayout) {
    AnswerStateSwatch.table
        .padding(Midad.space4)
        .background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
