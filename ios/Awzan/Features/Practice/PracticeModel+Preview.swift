// A Practice model on the real verbs, for the Practice previews. Not part of the real app.

#if DEBUG
import SarfCore
import SarfQuiz

extension PracticeModel {
    /// A model on the real lexicon and the bundled corpus, its draft the first-open
    /// one with the changes asked for, counted at once. Mahmūz and lafīf are held
    /// back unless `gate` lets them through.
    ///
    ///     .preview { draft, _ in draft.toggle(Tense.madi) }
    ///
    /// Used by: the Practice section and screen previews.
    static func preview(
        gate: ContentGate = ContentGate(mahmuz: false, lafif: false),
        _ change: (inout PlanDraft, _ playableTypes: [VerbType]) -> Void = { _, _ in }
    ) -> PracticeModel {
        do {
            let lexicon = try LexiconService.load()
            let conjugation = try ConjugationService.load()
            let playableTypes: @MainActor () -> [VerbType] = {
                lexicon.availableTypes(gate: gate, conjugation: conjugation)
            }
            var draft = PlanDraft.firstOpen(length: .fixed(15))
            change(&draft, playableTypes())
            let counter = SetupCounter(lexicon: lexicon, conjugation: conjugation)
            return PracticeModel(draft: draft, counter: counter, firstCount: .atOnce, playableTypes: playableTypes,
                                 doerQuestionChoice: { .pronoun }, coverage: { nil }, recount: counter.recount)
        } catch {
            fatalError("preview model: \(error)")
        }
    }
}
#endif
