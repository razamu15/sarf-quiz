// Which of Practice's chart rows can apply to the draft as it is now: voice, iʿrāb, and the chart scope as a whole.

import SarfCore
import SarfQuiz

// CHOICE: here, in the app beside the Practice sections, and not in SarfQuiz
// beside PlanDraft. Only the chart scope reads them.
// CHOICE: facts of the draft, read in the frame of the tap, not of the count,
// so a chip stops applying before any recount lands.
extension PlanDraft {
    /// Whether the Voice chips can apply: a tense other than the amr is ticked.
    /// The amr has no voice, and with no tense ticked there is nothing to voice.
    ///
    ///     māḍī, amr    true
    ///     amr          false
    ///
    /// Used by: Practice's chart scope (whether the Voice axis applies);
    /// PlanDraftAppliesTests.
    var voiceApplies: Bool {
        tenses.contains { $0 != .amr }
    }

    /// Whether the Iʿrāb chips can apply: the muḍāriʿ is ticked. The moods are
    /// kept either way, so ticking the muḍāriʿ again brings them back.
    ///
    /// Used by: Practice's chart scope (whether the Iʿrāb axis applies, and its note);
    /// PlanDraftAppliesTests.
    var moodApplies: Bool {
        tenses.contains(.mudari)
    }

    // CHOICE: a switch over every quiz type, so a new one has to say whether it has charts.
    /// Whether the chart axes apply: every quiz type but Derived nouns, which
    /// have no chart.
    ///
    /// Used by: Practice's chart scope, which draws nothing when they don't;
    /// PlanDraftAppliesTests.
    var chartAxesApply: Bool {
        switch quizType {
        case .identify:    return true
        case .produce:     return true
        case .derived:     return false
        case .fromMeaning: return true
        }
    }
}
