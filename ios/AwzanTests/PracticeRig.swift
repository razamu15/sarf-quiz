// Practice models built on the real lexicon and the bundled corpus, as AppModel makes one, for the Practice tests.

import SarfCore
import SarfQuiz
@testable import Awzan

/// The real lexicon and service, a counter over them, and Practice models made
/// from them on the first-open draft, ten questions.
///
///     let rig = try PracticeRig()
///     let model = rig.model(recount: rig.counter.recount)     // as the app counts
///     let held = rig.model(recount: HeldRecount(counter: rig.counter).recount)
///
/// Used by: PracticeModelTests, PracticeModelRecountTests.
@MainActor
struct PracticeRig {
    let lexicon: LexiconService
    let conjugation: ConjugationService
    let counter: SetupCounter

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
        counter = SetupCounter(lexicon: lexicon, conjugation: conjugation)
    }

    /// A model whose playable types are what `gate` lets through, read each time
    /// it is asked, and whose doer question choice is what `doerQuestionChoice` says each time it
    /// is asked. Sālim to nāqiṣ and the pronoun choice unless the test says otherwise,
    /// as the app ships, and a student who was never asked what they covered.
    ///
    /// Used by: every Practice model test.
    func model(
        gate: @escaping @MainActor () -> ContentGate = { ContentGate(mahmuz: false, lafif: false) },
        doerQuestionChoice: @escaping @MainActor () -> DoerQuestionChoice = { .pronoun },
        coverage: @escaping @MainActor () -> Coverage? = { nil },
        recount: @escaping @Sendable (QuizPlan, DoerQuestionChoice) async throws(CancellationError) -> CountedSetup
    ) -> PracticeModel {
        let lexicon = lexicon
        let conjugation = conjugation
        return PracticeModel(
            draft: .firstOpen(length: .fixed(10)),
            counter: counter,
            firstCount: .atOnce,
            playableTypes: { lexicon.availableTypes(gate: gate(), conjugation: conjugation) },
            doerQuestionChoice: doerQuestionChoice,
            coverage: coverage,
            recount: recount)
    }

    /// The plan the model counts for its draft as it is now.
    ///
    /// Used by: the Practice model tests, to name the plan a recount is of.
    static func draftPlan(of model: PracticeModel) -> QuizPlan {
        model.draft.plan(playableTypes: model.playableTypes(), covered: model.coverage()?.choices)
    }
}
