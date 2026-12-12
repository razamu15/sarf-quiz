// A weak spot's plan: ten questions of its category's quiz type from its form, wide open, and Form beside the forms played.

import SarfCore
// CHOICE: not @testable, so every call below is one the stats can make.
import SarfQuiz
import Testing

@Suite("A weak spot's plan")
struct WeakSpotDrillPlanTests {
    /// Each category's quiz type, written out by hand.
    ///
    /// Used by: eachCategoryIsDrilledInItsOwnQuizType; WeakSpotDrillTests.
    static let quizTypeOfEachCategory: [JudgementCategory: QuizType] = [
        .form: .identify, .tense: .identify, .mood: .identify, .voice: .identify,
        .doer: .identify, .gender: .identify, .person: .identify, .number: .identify,
        .derivedPick: .derived, .derivedKind: .derived, .derivedForm: .derived,
        .produce: .produce, .fromMeaning: .fromMeaning,
    ]

    /// The categories that ask which form a word is, so one form alone can't ask them.
    ///
    /// Used by: the tests below.
    static let categoriesAskingWhichForm: Set<JudgementCategory> = [.form, .derivedForm]

    /// The plan, or a test failure saying why there was none.
    ///
    /// Used by: the tests below.
    private func plan(_ spot: JudgementCategoryInForm, playableTypes: [VerbType] = [.salim],
                      formsPlayed: Set<VerbForm>) throws -> QuizPlan {
        switch spot.drillPlan(playableTypes: playableTypes, formsPlayed: formsPlayed) {
        case .plan(let plan):          return plan
        case .cannotDrill(let reason): throw NoPlan(reason: reason)
        }
    }

    /// A spot gave no plan. Used by: plan(_:playableTypes:formsPlayed:).
    private struct NoPlan: Error {
        let reason: WeakSpotCannotDrillReason
    }

    @Test func theTableNamesEveryCategory() {
        #expect(Set(Self.quizTypeOfEachCategory.keys) == Set(JudgementCategory.allCases))
    }

    /// Voice · VII: ten parse cards of Form VII in the playable types, every tense, voice and mood.
    @Test func aSpotIsTenQuestionsOfItsFormWideOpen() throws {
        let spot = JudgementCategoryInForm(judgementCategory: .voice, form: .vii)
        let drilled = try plan(spot, playableTypes: [.salim, .ajwafWaw], formsPlayed: [.i, .vii])
        #expect(drilled == QuizPlan(quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
                                    moods: [.raf, .nasb, .jazm], forms: [.vii], verbTypes: [.salim, .ajwafWaw],
                                    derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
    }

    @Test(arguments: JudgementCategory.allCases)
    func eachCategoryIsDrilledInItsOwnQuizType(_ category: JudgementCategory) throws {
        let drilled = try plan(JudgementCategoryInForm(judgementCategory: category, form: .ii), formsPlayed: [.i, .ii])
        #expect(drilled.quizType == Self.quizTypeOfEachCategory[category])
        #expect(drilled.length == .fixed(10))
    }

    /// Only Form and derivedForm read the forms played; every other category drills its form alone.
    @Test(arguments: JudgementCategory.allCases)
    func onlyTheFormCategoriesDrawBesideTheFormsPlayed(_ category: JudgementCategory) throws {
        let drilled = try plan(JudgementCategoryInForm(judgementCategory: category, form: .vii), formsPlayed: [.i, .ii])
        let expectedForms: Set<VerbForm> = Self.categoriesAskingWhichForm.contains(category) ? [.i, .ii, .vii] : [.vii]
        #expect(drilled.forms == expectedForms)
    }

    /// The forms played may hold the spot's own form, or not.
    @Test(arguments: [Set<VerbForm>([.i]), [.i, .vii]])
    func aFormSpotDrawsFromItsFormAndThoseOthers(formsPlayed: Set<VerbForm>) throws {
        let drilled = try plan(JudgementCategoryInForm(judgementCategory: .form, form: .vii), formsPlayed: formsPlayed)
        #expect(drilled.forms == [.i, .vii])
    }

    /// No form stands in for one never played.
    @Test(arguments: [JudgementCategory.form, .derivedForm], [Set<VerbForm>(), [.vii]])
    func aFormSpotWithNoOtherFormPlayedNeedsAnother(_ category: JudgementCategory, formsPlayed: Set<VerbForm>) {
        let spot = JudgementCategoryInForm(judgementCategory: category, form: .vii)
        #expect(spot.drillPlan(playableTypes: [.salim], formsPlayed: formsPlayed) == .cannotDrill(.needsAnotherForm))
    }

    /// Every other category needs no form played at all.
    @Test(arguments: JudgementCategory.allCases)
    func aSpotAskingNoFormNeedsNoFormPlayed(_ category: JudgementCategory) throws {
        guard !Self.categoriesAskingWhichForm.contains(category) else { return }
        let drilled = try plan(JudgementCategoryInForm(judgementCategory: category, form: .iii), formsPlayed: [])
        #expect(drilled.forms == [.iii])
    }

    /// The types are taken as given, granular, with none added.
    @Test func theVerbTypesAreThePlayableOnes() throws {
        let drilled = try plan(JudgementCategoryInForm(judgementCategory: .tense, form: .i),
                               playableTypes: [.ajwafWaw, .naqisYa], formsPlayed: [])
        #expect(drilled.verbTypes == [.ajwafWaw, .naqisYa])
    }
}
