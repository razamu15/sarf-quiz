// Making a pool from a plan: one walk over its verbs, counting every real word and the values they take.

import SarfCore

extension WordPool {
    /// Every word a plan admits, found in one walk: the real chart cells, or for
    /// the derived-noun quiz the derived nouns, with how many and which values
    /// they take.
    ///
    ///     sound verbs · I, II, X · madi, mudari · malum · raf
    ///       50 verbs · 1,400 cells · forms I II X · tenses madi mudari · …
    ///
    /// It reads nothing global and is tied to no actor, so it can run off the
    /// main thread.
    ///
    /// Used by: the live recount, starting a quiz, the drills, AppRoot's debug quiz launch.
    public init(plan: QuizPlan, lexicon: LexiconService, conjugation: ConjugationService) {
        // Form IX is in the lexicon but has no words.
        var candidates = lexicon.candidates(types: plan.verbTypes, forms: plan.forms)
            .filter { conjugation.conjugates($0.form) }
        switch plan.verbRange {
        case .everyVerb:   break
        // The mark is on the form's own record: كَتَبَ is common, كَتَّبَ is not.
        case .commonVerbs: candidates = candidates.filter { $0.root.forms[$0.form]?.isCommon == true }
        }

        // CHOICE: every quiz type is named, with no default, so a new one has to
        // say which walk it takes.
        let contents: PoolContents
        switch plan.quizType {
        case .derived:
            // A derived noun has no chart, so the plan's charts play no part. Only the
            // kinds the plan ticks are counted.
            var count = 0
            var derivedNounTypes = Set<DerivedNounType>()
            var forms = Set<VerbForm>()
            var verbsWithANoun: [RootInForm] = []
            for verb in candidates {
                let nouns = conjugation.derivedNouns(of: verb, among: plan.derivedNounTypes)
                // Few verbs have an ism āla. With it alone ticked, a draw from every verb would
                // mostly land on one with nothing to ask.
                if nouns.isEmpty { continue }
                verbsWithANoun.append(verb)
                count += nouns.count
                for noun in nouns { derivedNounTypes.insert(noun.derivedNounType) }
                forms.insert(verb.form)
            }
            candidates = verbsWithANoun
            contents = .derivedNouns(DerivedNounSummary(
                count: count, derivedNounTypes: derivedNounTypes, forms: forms))

        case .identify, .produce, .fromMeaning:
            var count = 0
            var forms = Set<VerbForm>()
            var tenses = Set<Tense>()
            var moods = Set<Mood>()
            var voices = Set<Voice>()
            var pronounSlots = Set<PronounSlot>()
            for verb in candidates {
                for shape in plan.charts {
                    let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
                    for slot in shape.tense.slots {
                        // Only real cells count: the majhūl of خَرَجَ adds nothing.
                        guard conjugation.conjugate(spec, slot: slot) != nil else { continue }
                        count += 1
                        tenses.insert(shape.tense)
                        voices.insert(shape.voice)
                        if let mood = shape.mood { moods.insert(mood) }
                        pronounSlots.insert(slot)
                        forms.insert(verb.form)
                    }
                }
            }
            contents = .chartCells(ChartCellSummary(
                count: count, forms: forms, tenses: tenses, moods: moods, voices: voices,
                pronounSlots: pronounSlots))
        }

        self.init(plan: plan, candidates: candidates, contents: contents, conjugation: conjugation)
    }
}
