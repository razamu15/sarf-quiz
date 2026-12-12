// The Practice model counts for the doer question choice the next quiz will use: the first count, a recount, a change caught on appearing, and Start's count.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// A doer question choice a test changes between counts, as the setting does.
///
/// Used by: the tests below.
@MainActor
private final class ChangingChoice {
    var choice: DoerQuestionChoice
    init(_ choice: DoerQuestionChoice) { self.choice = choice }
}

@MainActor
struct PracticeModelDoerStyleTests {
    let rig: PracticeRig
    let held: HeldRecount

    init() throws {
        rig = try PracticeRig()
        held = HeldRecount(counter: rig.counter)
    }

    /// The first count reads the style at once: the split style ticks Gender, Person
    /// and Number, and the pronoun style the doer.
    @Test func theFirstCountReadsTheStyle() {
        let pronoun = rig.model(recount: held.recount)
        #expect(pronoun.counted?.doerQuestionStyle == .pronoun)
        #expect(pronoun.counted?.relevance.liveCategories == [.form, .tense, .doer])
        let split = rig.model(doerQuestionChoice: { .genderPersonNumber }, recount: held.recount)
        #expect(split.counted?.doerQuestionStyle == .genderPersonNumber)
        #expect(split.counted?.relevance.liveCategories == [.form, .tense, .gender, .person, .number])
    }

    /// A tap recounts with the style as it is then, and the count that lands keeps it.
    @Test func aTapRecountsWithTheCurrentStyle() async {
        let model = rig.model(doerQuestionChoice: { .genderPersonNumber }, recount: held.recount)
        model.toggle(Voice.majhul)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.doerQuestionStyle == .genderPersonNumber)
        #expect(model.counted?.relevance.liveCategories == [.form, .tense, .voice, .gender, .person, .number])
    }

    /// The style changes with the draft untouched: the count shown still has the old
    /// rows, appearing recounts it, and a second appearing starts nothing.
    @Test func aStyleChangeIsCaughtOnAppearing() async {
        let changing = ChangingChoice(.pronoun)
        let model = rig.model(doerQuestionChoice: { changing.choice }, recount: held.recount)
        changing.choice = .genderPersonNumber
        #expect(model.counted?.relevance.liveCategories == [.form, .tense, .doer])

        model.recountIfOutOfDate()
        let caught = model.runningRecount
        #expect(caught != nil)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(caught))
        #expect(model.counted?.relevance.liveCategories == [.form, .tense, .gender, .person, .number])

        model.recountIfOutOfDate()
        #expect(model.runningRecount == caught)
    }

    /// A count that lands after the style changed again is not shown.
    @Test func aCountOfAStyleThatChangedAgainIsDropped() async {
        let changing = ChangingChoice(.pronoun)
        let model = rig.model(doerQuestionChoice: { changing.choice }, recount: held.recount)
        let before = model.counted?.plan
        model.toggle(Voice.majhul)
        let running = model.runningRecount
        changing.choice = .genderPersonNumber
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(running))
        #expect(model.counted?.plan == before)
        #expect(model.counted?.relevance.liveCategories == [.form, .tense, .doer])
    }

    /// Start with the style changed and no recount under way recounts, and plays the
    /// count of the new style.
    @Test func currentCountRecountsWhenTheStyleChanged() async throws {
        let changing = ChangingChoice(.pronoun)
        let model = rig.model(doerQuestionChoice: { changing.choice }, recount: held.recount)
        changing.choice = .genderPersonNumber
        let start = Task { await model.currentCount() }
        await held.letThrough(PracticeRig.draftPlan(of: model))
        let count = try #require(await HeldRecount.count(of: start))
        #expect(count.doerQuestionStyle == .genderPersonNumber)
        #expect(count.questionCount == .words(1400))
    }

    /// Auto and Pronoun give the same style on the first-open pool, yet a count made
    /// for one is not current for the other, so Start never plays a style the pop-up
    /// did not show.
    @Test func aCountOfAnotherChoiceIsNotCurrentEvenWhenTheStyleIsTheSame() async {
        let changing = ChangingChoice(.decidedBySetup)
        let model = rig.model(doerQuestionChoice: { changing.choice }, recount: held.recount)
        #expect(model.counted?.doerQuestionChoice == .decidedBySetup)
        #expect(model.counted?.doerQuestionStyle == .pronoun)

        changing.choice = .pronoun
        model.recountIfOutOfDate()
        let caught = model.runningRecount
        #expect(caught != nil)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(caught))
        #expect(model.counted?.doerQuestionChoice == .pronoun)

        model.recountIfOutOfDate()
        #expect(model.runningRecount == caught)
    }

    /// Auto is resolved from the pool the count walks: three rows ask the pronoun, and
    /// ticking only the māḍī leaves two, which splits.
    @Test func autoResolvesFromThePoolEachCountWalks() async {
        let model = rig.model(doerQuestionChoice: { .decidedBySetup }, recount: held.recount)
        #expect(model.counted?.doerQuestionStyle == .pronoun)
        model.toggle(Tense.mudari)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.doerQuestionChoice == .decidedBySetup)
        #expect(model.counted?.doerQuestionStyle == .genderPersonNumber)
        #expect(model.counted?.relevance.liveCategories == [.form, .gender, .person, .number])
    }
}
