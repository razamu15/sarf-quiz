// The pinned setup bar: what the last count asks and how much of it there is, how many to play, and Start.

import SarfCore
import SarfQuiz
import SwiftUI

/// The setup bar, from the last count that landed: its count, the kinds it asks,
/// each kind retired with its rule's own reason, the length row, and Start. Closed
/// it is a line and a row; a tap on the line opens each kind and its reason. A setup
/// that gives no question says "Nothing — widen the selection", and Start is off,
/// even with a kind still live. So does a Start that drew no question, in its own
/// words, until the draft changes.
///
///     ≈ 1,400 words · Form · Tense · Who the doer can be · 2 not asked     ⌃
///     [ 5 | 10 | 20 | ∞ ]                          [      Start      ]
///
/// Used by: PracticeScreen, which pins it above the tab bar and says what Start does;
/// the previews below.
struct PracticeSetupBarSection: View {
    let model: PracticeModel
    // CHOICE: the screen says what Start does; the bar starts nothing itself.
    /// What Start does: the screen's.
    let start: () -> Void

    // CHOICE: the open panel is the bar's own view state, not the model's, and it is
    // closed again each time the screen appears.
    /// Whether the bar's panel is open.
    @State private var isExpanded = false

    var body: some View {
        let counted = model.counted
        let count = Self.count(of: counted)
        let retired = Self.retired(counted.relevance)
        SetupBar(
            heading: PracticeWording.setupBarHeading,
            count: count.figure,
            countLabel: count.unit,
            asks: Self.asks(counted, startGaveNoQuestion: model.startGaveNoQuestion),
            retired: retired,
            notAsked: PracticeWording.notAsked(retired.count),
            disclosure: PracticeWording.setupBarDisclosure,
            isExpanded: $isExpanded,
            lengthLabel: PracticeWording.lengthLabel,
            lengths: Self.lengths,
            length: Self.length(model.draft, choose: model.choose),
            startLabel: PracticeWording.startLabel,
            start: start)
        .onAppear { isExpanded = false }
    }

    /// How much the setup gives, and in what: words for a parse session, questions
    /// for the others; "Nothing in scope" when it gives no question.
    ///
    ///     words(1400)   ≈ 1,400   words
    ///     words(0)      Nothing   in scope
    ///
    /// Used by: the body; PracticeSetupBarSectionTests.
    static func count(of counted: CountedSetup) -> (figure: String, unit: String) {
        guard !counted.isEmpty else { return PracticeWording.nothingInScope }
        return PracticeWording.count(counted.questionCount)
    }

    // CHOICE: the line reads whether the count is empty, not whether a kind is live:
    // Write the word with no tense ticked has a live kind and no word to write.
    // CHOICE: no line saying Match the meaning reads a governed mood through its
    // particle; the design's bar has none.
    /// The kinds the setup asks, by the glossary's labels, in the rules' order; or,
    /// when it gives no question, the line that says to widen it. Start follows.
    ///
    /// Used by: asks(_:startGaveNoQuestion:); PracticeSetupBarSectionTests.
    static func asks(_ counted: CountedSetup) -> SetupBarAsks {
        guard !counted.isEmpty else { return .nothing(PracticeWording.widenTheSelection) }
        return .liveKinds(counted.relevance.liveCategories.map {
            SetupBarAsks.Kind(label: $0.label, shortLabel: $0.shortLabel)
        })
    }

    /// What the bar asks once Start has been tried: as the count asks, unless the
    /// last Start drew no question from the draft as it is, when one line says so and
    /// Start is off. An empty count's own line comes first.
    ///
    ///     words(12), a Start drew nothing    No question could be drawn — widen the selection
    ///
    /// Used by: the body; PracticeSetupBarSectionTests.
    static func asks(_ counted: CountedSetup, startGaveNoQuestion: Bool) -> SetupBarAsks {
        guard startGaveNoQuestion, !counted.isEmpty else { return asks(counted) }
        return .nothing(PracticeWording.noQuestionDrawn)
    }

    // FUTURE FIX, reasons on an empty pool: with no tense ticked every row retires,
    // and Form says "only one form selected" though three are. The reasons are the
    // rules' own, so the fix is in relevance, not here.
    /// Each retired kind, by the glossary's label, with its rule's reason printed as
    /// it is.
    ///
    ///     voice, fewerThanTwoAnswers("only one voice reachable")   →   Voice — only one voice reachable
    ///
    /// Used by: the body; PracticeSetupBarSectionTests.
    static func retired(_ relevance: Relevance) -> [RetiredQuestionKind] {
        relevance.retired.map { rule in
            switch rule.reason {
            case .fewerThanTwoAnswers(let reason):
                return RetiredQuestionKind(rule.judgementCategory.label, reason: reason)
            case .noWordFitsEveryRow:
                // CHOICE: a stop. Only a quiz run drops a row, and the count drops none.
                preconditionFailure("Practice's count drops no row, so none can be retired for the session")
            }
        }
    }

    // CHOICE: the lengths Settings offers as the default, so the first-open length
    // is always one of them.
    /// The length row's values, 5, 10, 20 and ∞, as a plan holds them.
    ///
    /// Used by: the body; PracticeSetupBarSectionTests.
    static var lengths: [Segment<QuizPlan.Length>] {
        QuizLengthChoice.allCases.map { Segment($0.planLength, english: $0.choiceLabel) }
    }

    // CHOICE: takes the draft it was drawn with and the intent, not the model, as
    // More's rows do, so a test reads it with no model and no recount.
    /// The length row shows the draft's length, and a tap chooses through the model.
    ///
    /// Used by: the body; PracticeSetupBarSectionTests.
    static func length(_ draft: PlanDraft, choose: @escaping @MainActor (QuizPlan.Length) -> Void)
        -> Binding<QuizPlan.Length> {
        Binding(get: { draft.length }, set: { choose($0) })
    }
}

#if DEBUG
#Preview("PracticeSetupBarSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeSetupBarSection(model: .preview(), start: {})
        .frame(width: 390)
        .padding(.vertical, Midad.space6)
        .background(Midad.ground)
}

#Preview("PracticeSetupBarSection · nothing to ask, Night", traits: .sizeThatFitsLayout) {
    PracticeSetupBarSection(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
    }, start: {})
    .frame(width: 390)
    .padding(.vertical, Midad.space6)
    .background(Midad.ground)
    .preferredColorScheme(.dark)
}
#endif
