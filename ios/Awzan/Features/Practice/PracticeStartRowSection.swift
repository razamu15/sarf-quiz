// The floating row: the ? that lists what the setup asks, how many to play, and Start, off with a line saying why when the setup gives no question.

import SarfCore
import SarfQuiz
import SwiftUI

/// The floating Start row, from the last count that landed and the draft's length,
/// with an ? at its start that opens what the setup asks, while that setting is on.
/// Start reads only "Start"; the count is not on it. A setup that gives no question
/// names, above the row, the first empty row to tick ("Select a tense"), Start is off,
/// and the ? turns gold, since its pop-up says more. A Start that drew no question says
/// so in its own words, until the draft changes.
///
///     (i) ( 5 | 15 | ∞ )  (        Start        )
///
/// The whole row waits for the first count, so the ? never opens with nothing to list.
///
/// It reports where the ? and the length and Start are, for the Practice tour.
///
/// Used by: PracticeScreen, which floats it above the tab bar and says what Start
/// does; the previews below.
struct PracticeStartRowSection: View {
    let model: PracticeModel
    /// What the ? does: puts up what the setup asks. Nil while "Show what a setup asks"
    /// is off, and the row has no ?.
    let openSetupAsks: (() -> Void)?
    /// Where the tour's targets are; the row reports its two.
    let guideFrames: PracticeGuideFrames
    /// The tour step on screen, whose unlit parts of the row are blurred; nil with no tour up.
    var guideStep: PracticeGuideShownStep? = nil
    // CHOICE: the screen says what Start does; the row starts nothing itself.
    /// What Start does: the screen's.
    let start: () -> Void

    var body: some View {
        // Nothing until the first count lands, a moment after launch.
        if let counted = model.counted {
            row(counted)
        }
    }

    /// The row for the last count that landed.
    private func row(_ counted: CountedSetup) -> some View {
        FloatingStartRow(
            availability: Self.availability(
                counted, emptyRow: PracticeEmptyRow.first(in: model.draft, playableTypes: model.playableTypes()),
                startGaveNoQuestion: model.startGaveNoQuestion),
            leadingButton: openSetupAsks.map { open in
                IconAction(PracticeSetupAsksWording.buttonLabel, systemImage: "questionmark.circle", action: open)
            },
            // Gold while the setup gives no question: its pop-up says why in full.
            leadingButtonLook: counted.isEmpty ? .calling : .plain,
            lengthLabel: PracticeWording.lengthLabel,
            lengths: Self.lengths,
            length: Self.length(model.draft, choose: model.choose),
            startLabel: PracticeWording.startLabel,
            start: start,
            reportFrame: { part, frame in
                switch part {
                case .leadingButton:  Self.report(.infoButton, at: frame, in: guideFrames)
                case .lengthAndStart: Self.report(.lengthAndStart, at: frame, in: guideFrames)
                case .blockedReason:  break   // the row never reports it: no tour step lights it
                }
            },
            blurredParts: Self.blurredParts(behind: guideStep))
    }

    private static func report(_ target: PracticeGuideTarget, at frame: CGRect?, in guideFrames: PracticeGuideFrames) {
        if let frame { guideFrames.place(target, at: frame) } else { guideFrames.forget(target) }
    }

    /// The parts of the row a tour step doesn't light; none with no tour up.
    ///
    ///     the ? step        the length and Start, and the line above
    ///     the box in the middle   all three
    private static func blurredParts(behind step: PracticeGuideShownStep?) -> Set<FloatingStartRowPart> {
        guard let step else { return [] }
        var parts: Set<FloatingStartRowPart> = [.blockedReason]
        if !step.lights(.infoButton) { parts.insert(.leadingButton) }
        if !step.lights(.lengthAndStart) { parts.insert(.lengthAndStart) }
        return parts
    }

    // CHOICE: reads whether the count is empty, not whether a kind is live: Write the
    // word with no tense ticked has a live kind and no word to write.
    /// Whether Start can run. An empty count names the first empty row to tick, or,
    /// with none empty, says to widen the selection; a count that a Start drew nothing
    /// from says so; anything else is ready. The empty count's own line comes first.
    ///
    ///     words(1400)                        ready
    ///     words(0), no tense ticked          blocked: Select a tense
    ///     words(0), every row ticked         blocked: Nothing — widen the selection
    ///     words(12), a Start drew nothing    blocked: No question could be drawn — widen the selection
    ///
    /// Used by: the body; PracticeStartRowSectionTests.
    static func availability(_ counted: CountedSetup, emptyRow: PracticeEmptyRow?,
                             startGaveNoQuestion: Bool) -> StartAvailability {
        if counted.isEmpty {
            return .blocked(reason: emptyRow.map(PracticeWording.select) ?? PracticeWording.widenTheSelection)
        }
        if startGaveNoQuestion { return .blocked(reason: PracticeWording.noQuestionDrawn) }
        return .ready
    }

    // CHOICE: the lengths Settings offers as the default, so the first-open length
    // is always one of them.
    /// The lengths, 5, 15 and ∞, as a plan holds them.
    ///
    /// Used by: the body; PracticeStartRowSectionTests.
    static var lengths: [Segment<QuizPlan.Length>] {
        QuizLengthChoice.allCases.map { Segment($0.planLength, english: $0.choiceLabel, spokenName: $0.spokenLabel) }
    }

    // CHOICE: takes the draft it was drawn with and the intent, not the model, as
    // More's rows do, so a test reads it with no model and no recount.
    /// The lengths show the draft's length, and a tap chooses through the model.
    ///
    /// Used by: the body; PracticeStartRowSectionTests.
    static func length(_ draft: PlanDraft, choose: @escaping @MainActor (QuizPlan.Length) -> Void)
        -> Binding<QuizPlan.Length> {
        Binding(get: { draft.length }, set: { choose($0) })
    }
}

#if DEBUG
#Preview("PracticeStartRowSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeStartRowSection(model: .preview(), openSetupAsks: {}, guideFrames: PracticeGuideFrames(), start: {})
        .frame(width: 390)
        .padding(.top, Midad.space10)
        .background(Midad.ground)
}

#Preview("PracticeStartRowSection · nothing in scope, Night", traits: .sizeThatFitsLayout) {
    PracticeStartRowSection(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
    }, openSetupAsks: nil, guideFrames: PracticeGuideFrames(), start: {})
    .frame(width: 390)
    .padding(.top, Midad.space10)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
