// A first-open Practice draft with only the tenses a test names, for the tests of what applies to it.

import SarfCore
import SarfQuiz

extension PlanDraft {
    /// The first-open draft, ten questions, with only these tenses ticked. Every
    /// other choice is the first-open one.
    ///
    ///     .firstOpen(ticking: [.amr])     identify · amr · malum · raf · I, II, X · salim · 10
    ///
    /// Used by: PlanDraftAppliesTests, PracticeChartScopeSectionTests,
    /// PracticeSetupBarSectionTests.
    static func firstOpen(ticking tenses: Set<Tense>) -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        for tense in Tense.allCases where draft.tenses.contains(tense) != tenses.contains(tense) {
            draft.toggle(tense)
        }
        return draft
    }
}
