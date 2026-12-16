// A row of Practice's cards with nothing ticked, which leaves the setup with no question.

import SarfCore
import SarfQuiz

/// A row on Practice's cards that applies to the draft and has nothing ticked. Any
/// one of them leaves the setup with no word to ask about. They are in card order.
///
///     no verb type ticked                 verbType
///     māḍī ticked, no voice ticked        voice
///     amr alone, no voice ticked          none: the voice row doesn't apply
///
/// Used by: PracticeStartRowSection (the line above Start), PracticeSetupAsksSheet (why
/// it can't start); PracticeEmptyRowTests.
enum PracticeEmptyRow: CaseIterable {
    case verbType
    case form
    case tense
    case voice
    case mood
    case derivedNounType

    /// The card the row is on.
    ///
    /// Used by: PracticeSetupAsksWording.cannotStart(_:draft:), to name the card to open.
    var card: PracticeCard {
        switch self {
        case .verbType, .form:                         return .verbs
        case .tense, .voice, .mood, .derivedNounType:  return .charts
        }
    }

    /// Whether this row applies to the draft and has nothing ticked.
    ///
    ///     .voice, amr alone          false: no voice to tick
    ///     .tense, no tense ticked    true
    ///
    /// Used by: first(in:playableTypes:); PracticeEmptyRowTests.
    func isEmpty(in draft: PlanDraft, playableTypes: [VerbType]) -> Bool {
        switch self {
        case .verbType:
            return !PracticeVerbTypeSection.offeredGroups(playableTypes: playableTypes).contains { draft.isPicked($0) }
        case .form:
            return draft.forms.isDisjoint(with: PracticeFormSection.offeredForms)
        case .tense:
            return draft.chartAxesApply && draft.tenses.isEmpty
        case .voice:
            return draft.chartAxesApply && draft.voiceApplies && draft.voices.isEmpty
        case .mood:
            return draft.chartAxesApply && draft.moodApplies && draft.moods.isEmpty
        case .derivedNounType:
            return !draft.chartAxesApply && draft.derivedNounTypes.isEmpty
        }
    }

    // CHOICE: the first in card order only, as the owner asked; once it is ticked the
    // line names the next.
    /// The first empty row in card order; nil when every row that applies has a tick.
    ///
    /// Used by: PracticeStartRowSection, PracticeSetupAsksSheet; PracticeEmptyRowTests.
    static func first(in draft: PlanDraft, playableTypes: [VerbType]) -> PracticeEmptyRow? {
        allCases.first { $0.isEmpty(in: draft, playableTypes: playableTypes) }
    }
}
