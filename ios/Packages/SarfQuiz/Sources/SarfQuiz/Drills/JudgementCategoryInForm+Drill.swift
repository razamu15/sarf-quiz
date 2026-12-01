// A weak spot's drill: its plan's words found, then checked to be of its form and to ask its category.

import SarfCore

extension JudgementCategoryInForm {
    /// This weak spot's drill with its words found: its plan walked over the
    /// lexicon, then checked to ask the spot. It walks on the thread that asks, so
    /// call it off the main actor.
    ///
    ///     voice · II, playable types, played I, II    ready(pool)
    ///     voice · VII                                 cannotDrill: Voice — only one voice reachable
    ///
    /// Used by: WeakSpotDrillTests; meant for the stats screen's Drill these now.
    public func drill(playableTypes: [VerbType], formsPlayed: Set<VerbForm>,
                      lexicon: LexiconService, conjugation: ConjugationService) -> WeakSpotDrill {
        switch drillPlan(playableTypes: playableTypes, formsPlayed: formsPlayed) {
        case .cannotDrill(let reason):
            return .cannotDrill(reason)
        case .plan(let plan):
            return drill(from: WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation))
        }
    }

    /// The drill of these words, if they ask this spot: some are of its form, and
    /// its category is live on the card. Else why not.
    ///
    ///     voice · II, from Form II's words     ready(pool)
    ///     tense · IX, from Form IX's           cannotDrill(.noWordInForm)
    ///
    /// Used by: drill(playableTypes:formsPlayed:lexicon:conjugation:); WeakSpotDrillTests, from
    /// pools walked once.
    func drill(from pool: WordPool) -> WeakSpotDrill {
        // A Form drill's other forms give words even when the spot's form gives none.
        let formsWithWords: Set<VerbForm>
        switch pool.contents {
        case .chartCells(let cells):   formsWithWords = cells.forms
        case .derivedNouns(let nouns): formsWithWords = nouns.forms
        }
        guard formsWithWords.contains(form) else { return .cannotDrill(.noWordInForm) }

        // CHOICE: the plan holds no doer style; the setting decides it when the drill
        // starts. So the category counts as asked if a card of either style asks it.
        // The card asks the doer row only by pronoun, and Gender, Person and Number
        // only when the doer is split.
        let relevances = DoerQuestionStyle.allCases.map {
            Relevance(of: pool, droppedForSession: [], doerQuestionStyle: $0)
        }
        if relevances.contains(where: { $0.liveCategories.contains(judgementCategory) }) {
            return .ready(pool)
        }
        // Every category is a row of one card or a kind of question, so a pool that doesn't ask it retires it.
        guard let retired = relevances.flatMap(\.retired).first(where: { $0.judgementCategory == judgementCategory })
        else { preconditionFailure("\(judgementCategory) is neither asked nor retired by its pool") }
        return .cannotDrill(.categoryRetired(retired))
    }
}
