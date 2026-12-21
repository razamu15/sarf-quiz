// A weak spot's plan: ten questions of its category's quiz type from its form, every tense, voice and mood.

import SarfCore

extension JudgementCategoryInForm {
    /// How many questions a weak-spot drill asks.
    ///
    /// Used by: drillPlan(playableTypes:formsPlayed:), as the plan's length.
    static let questionsPerDrill = 10

    // CHOICE: every tense, voice and mood is in the plan, so each category gets the
    // two answers it needs from one form's words, but Form and derivedForm, which
    // ask which form a word is.
    /// The forms this weak spot's drill draws from. Each row says what its
    /// category needs to be asked at all.
    ///
    ///     voice · VII   spotFormAlone            Form VII words, in every chart
    ///     form · VII    spotFormAndFormsPlayed   Form VII beside every form played
    ///
    /// Used by: drillPlan(playableTypes:formsPlayed:).
    var drillForms: WeakSpotDrillForms {
        switch judgementCategory {
        case .form:        return .spotFormAndFormsPlayed   // two forms
        case .tense:       return .spotFormAlone            // two tenses
        case .mood:        return .spotFormAlone            // the muḍāriʿ in two moods
        case .voice:       return .spotFormAlone            // both voices; Form VII has no passive
        case .doer:        return .spotFormAlone            // two pronoun slots; asked by the pronoun card only
        case .gender:      return .spotFormAlone            // two genders; asked by the split-doer card only
        case .person:      return .spotFormAlone            // two persons; asked by the split-doer card only
        case .number:      return .spotFormAlone            // two numbers; asked by the split-doer card only
        case .derivedPick: return .spotFormAlone            // two kinds of derived noun
        case .derivedKind: return .spotFormAlone            // two kinds of derived noun
        case .derivedForm: return .spotFormAndFormsPlayed   // nouns from two forms
        case .produce:     return .spotFormAlone            // always asked
        case .fromMeaning: return .spotFormAlone            // always asked
        }
    }

    // ACCEPTED TRADE-OFF, an approximate drill: the plan narrows the pool of words,
    // never which rows a card asks. A Voice · VII drill's cards still ask Form,
    // Tense, Iʿrāb and the doer beside Voice; a derived drill still mixes its three
    // kinds of question; a Form drill draws from every form played, so most of its
    // words may be of another form. Asking only the spot would need the plan to
    // carry the category, and the card builder to intersect it with the live rows:
    // able to narrow them, never to bring back a row the pool retired.
    // FUTURE FIX, weak spots and coverage: the plan takes every tense, voice and mood, so
    // Drill these now can ask a student a table they have not covered.
    /// The plan for this weak spot's drill: ten questions of its category's quiz
    /// type, from its form, every tense, voice and mood, in the playable types. A
    /// category that asks which form a word is draws from the forms played too.
    ///
    ///     voice · VII, played I, VII   plan: identify · madi mudari amr · malum majhul · raf nasb jazm · VII · 10
    ///     form · VII, played I, VII    plan: the same over I and VII
    ///     form · VII, played VII       cannotDrill(.needsAnotherForm)
    ///
    /// `formsPlayed` may hold the spot's own form or not; only a category that asks
    /// which form reads it. Whether the words ask the spot is `drill`'s to check.
    ///
    /// Used by: drill(playableTypes:formsPlayed:lexicon:conjugation:); WeakSpotDrillPlanTests.
    public func drillPlan(playableTypes: [VerbType], formsPlayed: Set<VerbForm>) -> WeakSpotDrillPlan {
        let forms: Set<VerbForm>
        switch drillForms {
        case .spotFormAlone:
            forms = [form]
        case .spotFormAndFormsPlayed:
            // No form the student never played stands in for one.
            guard formsPlayed.contains(where: { $0 != form }) else { return .cannotDrill(.needsAnotherForm) }
            forms = formsPlayed.union([form])
        }
        return .plan(QuizPlan(
            quizType: judgementCategory.questionCategory.quizType,
            tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases),
            forms: forms, verbTypes: Set(playableTypes), derivedNounTypes: Set(DerivedNounType.allCases),
            length: .fixed(Self.questionsPerDrill), verbRange: .everyVerb))
    }
}
