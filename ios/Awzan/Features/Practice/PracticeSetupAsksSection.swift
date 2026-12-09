// "This setup asks" from the last count: the count, the kinds asked, and each kind not asked with what it always is.

import SarfCore
import SarfQuiz
import SwiftUI

/// The block below Practice's cards, drawn from the last count that landed.
///
///     This setup asks                          ≈ 1,400 words
///     ASKED       ✓ Form   ✓ Tense   ✓ Pronoun
///     NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
/// Used by: PracticeScreen, directly after the last card while "Show what a setup
/// asks" is on; the previews below.
struct PracticeSetupAsksSection: View {
    let model: PracticeModel
    /// The word on the doer's row, from the setting.
    let doerRowName: DoerRowName

    var body: some View {
        // Nothing until the first count lands, a moment after launch.
        if let counted = model.counted {
            Self.block(counted, doerRowName: doerRowName)
        }
    }

    /// The block for a count.
    ///
    /// Used by: the body; PracticeSetupAsksSectionTests.
    static func block(_ counted: CountedSetup, doerRowName: DoerRowName) -> SetupAsksBlock {
        let count = count(of: counted)
        let rows = rows(counted, doerRowName: doerRowName)
        return SetupAsksBlock(
            heading: PracticeSetupAsksWording.heading, countFigure: count.figure, countUnit: count.unit,
            askedLabel: PracticeSetupAsksWording.askedLabel, notAskedLabel: PracticeSetupAsksWording.notAskedLabel,
            rows: rows, spokenSummary: PracticeSetupAsksWording.spokenSummary(count: count, rows: rows))
    }

    /// How much the setup gives: "Nothing in scope" when it gives no question.
    ///
    ///     words(1400)   ≈ 1,400   words
    ///     words(0)      Nothing   in scope
    ///
    /// Used by: block(_:); PracticeSetupAsksSectionTests.
    static func count(of counted: CountedSetup) -> (figure: String, unit: String) {
        guard !counted.isEmpty else { return PracticeWording.nothingInScope }
        return PracticeWording.count(counted.questionCount)
    }

    // CHOICE: reads whether the count is empty, not whether a kind is live: Write the
    // word with no tense ticked has a live kind and no word to write.
    /// The rows: each live kind by the glossary's label, in the rules' order, then
    /// each kind not asked with what it always is. A setup that gives no question has
    /// no rows.
    ///
    ///     first open   asked Form, Tense, Pronoun
    ///                  not asked Iʿrāb · muḍāriʿ always marfūʿ, Voice · always maʿrūf
    ///
    /// Used by: block(_:); PracticeSetupAsksSectionTests.
    static func rows(_ counted: CountedSetup, doerRowName: DoerRowName) -> SetupAsksBlock.Rows {
        guard !counted.isEmpty else { return .nothing }
        return .asking(
            asked: counted.relevance.liveCategories.map { $0.label(doerRowName: doerRowName) },
            notAsked: counted.notAskedKinds.map { chip($0, doerRowName: doerRowName) })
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
#Preview("PracticeSetupAsksSection · first open, Paper", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSection(model: .preview(), doerRowName: .pronoun)
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
}

#Preview("PracticeSetupAsksSection · the māḍī alone, Night", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSection(model: .preview { draft, _ in draft.toggle(Tense.mudari) }, doerRowName: .pronoun)
        .frame(width: 358)
        .padding(Midad.space4)
        .background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("PracticeSetupAsksSection · nothing in scope", traits: .sizeThatFitsLayout) {
    PracticeSetupAsksSection(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
    }, doerRowName: .pronoun)
    .frame(width: 358)
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
