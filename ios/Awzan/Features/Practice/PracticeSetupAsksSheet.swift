// The pop-up behind Practice's ? button: the kinds the setup asks and each kind it does not ask.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: a system sheet with one detent as tall as its content, as the Arabic keyboard
// sheet is a system sheet, so it is a short bottom sheet the student can drag down. Its
// content scrolls once it is taller than the screen allows, as at the largest text sizes.
/// What the draft asks, from the last count that landed. It shows no count.
///
///     This setup asks                                   Done
///     ASKED       ✓ Form   ✓ Tense   ✓ Pronoun
///     NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
///     This setup asks                                   Done
///     You can't start this quiz yet: no tense is selected. Open Which charts and tick at least one.
///     QUESTION   Break down the word
///     VERBS      Sound · Forms I, II, X
///     CHARTS     No tense ticked
///
/// Used by: PracticeScreen, as the sheet its ? button opens; the previews below.
struct PracticeSetupAsksSheet: View {
    let counted: CountedSetup
    /// The draft the count was made from, whose picks show when it gives no question.
    let draft: PlanDraft
    /// The verb types a student can drill, which the verb card offers.
    let playableTypes: [VerbType]
    /// What the student has covered; nil when nothing is left out.
    var partial: PracticePartialCoverage? = nil
    /// The word on the doer's row, from the setting.
    let doerRowName: DoerRowName
    /// Takes the sheet down: the screen's.
    let close: () -> Void

    /// The content's height, which the sheet's one detent follows.
    @State private var contentHeight: CGFloat = Self.heightBeforeMeasuring

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Text(PracticeSetupAsksWording.heading)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: Midad.space2)
                    Button(PracticeSetupAsksWording.done, action: close)
                        .buttonStyle(.midadQuiet)
                }
                Self.block(counted, draft: draft, playableTypes: playableTypes, partial: partial,
                           doerRowName: doerRowName)
            }
            .padding(.horizontal, Midad.space5)
            .padding(.top, Midad.space5)
            .padding(.bottom, Midad.space5)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .presentationDetents([.height(contentHeight)])
        .presentationDragIndicator(.visible)
        .presentationBackground(Midad.raised)
        // The path reads left to right whatever the phone's language, as the rows do.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// A height to open at before the content has been measured, so the sheet never opens flat.
    private static let heightBeforeMeasuring: CGFloat = 220

    /// The rows for a count: what it asks, or, when it gives no question, why and the picks.
    ///
    /// Used by: the body; PracticeSetupAsksSheetTests.
    static func block(_ counted: CountedSetup, draft: PlanDraft, playableTypes: [VerbType],
                      partial: PracticePartialCoverage? = nil, doerRowName: DoerRowName) -> SetupAsksBlock {
        SetupAsksBlock(
            askedLabel: PracticeSetupAsksWording.askedLabel, notAskedLabel: PracticeSetupAsksWording.notAskedLabel,
            rows: rows(counted, partial: partial, doerRowName: doerRowName)
                ?? cannotStartRows(draft: draft, playableTypes: playableTypes, partial: partial))
    }

    /// Why the setup can't start, naming its first empty row, then what each card has
    /// picked, as the cards' own answers read.
    ///
    ///     no tense   You can't start …: no tense is selected. …   Question · Verbs · Charts: No tense ticked
    ///
    /// Used by: block(_:draft:playableTypes:doerRowName:); PracticeSetupAsksSheetTests.
    static func cannotStartRows(draft: PlanDraft, playableTypes: [VerbType],
                                partial: PracticePartialCoverage? = nil) -> SetupAsksBlock.Rows {
        let why = PracticeSetupAsksWording.cannotStart(PracticeEmptyRow.first(in: draft, playableTypes: playableTypes),
                                                       draft: draft)
        let answers: [(PracticeCard, [PillLabel])] = [
            (.quizType, PracticeCardAnswers.quizType(draft)),
            (.verbs, PracticeCardAnswers.verbs(draft, playableTypes: playableTypes, partial: partial)),
            (.charts, PracticeCardAnswers.thirdCard(draft, partial: partial)),
        ]
        return .cannotStart(why: why, picks: answers.map { card, pills in
            SetupAsksBlock.PicksRow(label: PracticeSetupAsksWording.picksLabel(of: card, for: draft), pills: pills)
        })
    }

    // CHOICE: reads whether the count is empty, not whether a kind is live: Write the
    // word with no tense ticked has a live kind and no word to write.
    /// The rows: each live kind by the glossary's label, in the rules' order, then
    /// each kind not asked with what it always is. Nil for a setup that gives no
    /// question: the rows are read off its words, and it has none.
    ///
    ///     first open   asked Form, Tense, Pronoun
    ///                  not asked Iʿrāb · muḍāriʿ always marfūʿ, Voice · always maʿrūf
    ///
    /// A kind the student has covered no value of is left out: Iʿrāb, with the past alone.
    ///
    /// Used by: block(_:draft:playableTypes:partial:doerRowName:); PracticeSetupAsksSheetTests.
    static func rows(_ counted: CountedSetup, partial: PracticePartialCoverage? = nil,
                     doerRowName: DoerRowName) -> SetupAsksBlock.Rows? {
        guard !counted.isEmpty else { return nil }
        let notAsked = counted.notAskedKinds.filter { kind in
            guard let partial else { return true }
            switch kind.retiredRule.judgementCategory {
            case .mood:  return !partial.choices.moods.isEmpty
            case .voice: return !partial.choices.voices.isEmpty
            case .form, .tense, .doer, .gender, .person, .number, .derivedPick, .derivedKind, .derivedForm,
                 .produce, .fromMeaning:
                return true
            }
        }
        return .asking(
            asked: counted.relevance.liveCategories.map { $0.label(doerRowName: doerRowName) },
            notAsked: notAsked.map { chip($0, doerRowName: doerRowName) })
    }

    /// A kind not asked: its label, and what it always is or its rule's reason.
    ///
    /// Used by: rows(_:).
    private static func chip(_ kind: NotAskedKind, doerRowName: DoerRowName) -> SetupAsksBlock.NotAskedChip {
        switch kind.retiredRule.reason {
        case .fewerThanTwoAnswers(let reason):
            return SetupAsksBlock.NotAskedChip(
                label: kind.retiredRule.judgementCategory.label(doerRowName: doerRowName),
                detail: PracticeSetupAsksWording.detail(of: kind.answer, reason: reason))
        case .noWordFitsEveryRow:
            // CHOICE: a stop. Only a quiz run drops a row, and the count drops none.
            preconditionFailure("Practice's count drops no row, so none can be retired for the session")
        }
    }
}

#if DEBUG
/// The sheet for a preview model's count, draft and verb types.
@MainActor private func sheet(_ model: PracticeModel) -> PracticeSetupAsksSheet {
    PracticeSetupAsksSheet(counted: model.counted!, draft: model.draft, playableTypes: model.playableTypes(),
                           doerRowName: .pronoun, close: {})
}

#Preview("PracticeSetupAsksSheet · first open, Paper", traits: .sizeThatFitsLayout) {
    sheet(.preview())
        .frame(width: 390, height: 260)
        .background(Midad.raised)
}

#Preview("PracticeSetupAsksSheet · the māḍī alone, Night", traits: .sizeThatFitsLayout) {
    sheet(.preview { draft, _ in draft.toggle(Tense.mudari) })
        .frame(width: 390, height: 260)
        .background(Midad.raised)
        .preferredColorScheme(.dark)
}

#Preview("PracticeSetupAsksSheet · no tense, so no question", traits: .sizeThatFitsLayout) {
    sheet(.preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
    })
        .frame(width: 390, height: 320)
        .background(Midad.raised)
}
#endif
