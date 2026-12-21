// The coverages the Practice tests read the cards for: each level's starting point, and changes to them.

import SarfCore
import SarfQuiz
@testable import Awzan

extension PracticeRig {
    /// Sālim to nāqiṣ, as the app ships.
    var shipped: [VerbType] {
        lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
    }

    /// A coverage as the cards read it; nil when it leaves nothing out.
    ///
    /// Used by: the Practice tests that name a coverage.
    func partial(_ coverage: Coverage?) -> PracticePartialCoverage? {
        PracticePartialCoverage(coverage, playableTypes: shipped,
                                examples: CoverageExamples.make(lexicon: lexicon, conjugation: conjugation))
    }

    /// The first-open draft after it followed a coverage, as Practice opens on it.
    ///
    /// Used by: the Practice tests that name a coverage.
    func draft(following coverage: Coverage?) -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.follow(coverage, after: nil, playableTypes: shipped)
        return draft
    }
}

extension Coverage {
    /// This coverage with a change made to it.
    ///
    ///     Coverage.startingPoint(for: .beginner).changed { $0.cover(.present) }
    func changed(_ change: (inout Coverage) -> Void) -> Coverage {
        var changed = self
        change(&changed)
        return changed
    }
}
