// Each Practice control changes the draft as PlanDraft does, then recounts it with the counter, as the app does.
//
// The counts are relevance.js's for the same plans (Fixtures/plan-pools.json in SarfQuiz's tests).

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeModelTests {
    let rig: PracticeRig
    let model: PracticeModel

    init() throws {
        rig = try PracticeRig()
        model = rig.model(recount: rig.counter.recount)
    }

    /// The model's draft is the one expected, and once its recount lands, the
    /// count shown is of that draft's plan.
    ///
    /// Used by: the tests below.
    private func expectRecounted(_ expected: PlanDraft, sourceLocation: SourceLocation = #_sourceLocation) async {
        #expect(model.draft == expected, sourceLocation: sourceLocation)
        #expect(await HeldRecount.ended(model.runningRecount), "no recount ended", sourceLocation: sourceLocation)
        #expect(model.counted?.plan == expected.plan(playableTypes: model.playableTypes(), covered: nil),
                sourceLocation: sourceLocation)
    }

    @Test func choosingAKindOfQuestionRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.choose(QuizType.derived)
        expected.quizType = .derived
        await expectRecounted(expected)
        #expect(model.counted?.questionCount == .questions(492))
    }

    @Test func aTenseChipRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(Tense.madi)
        expected.toggle(Tense.madi)
        await expectRecounted(expected)
        #expect(model.counted?.questionCount == .words(700))
    }

    @Test func aVoiceChipRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(Voice.majhul)
        expected.toggle(Voice.majhul)
        await expectRecounted(expected)
        #expect(model.counted?.questionCount == .words(2548))
    }

    @Test func anIrabChipRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(Tense.madi)
        model.toggle(Mood.nasb)
        model.toggle(Mood.jazm)
        expected.toggle(Tense.madi)
        expected.toggle(Mood.nasb)
        expected.toggle(Mood.jazm)
        await expectRecounted(expected)
        #expect(model.counted?.questionCount == .words(2100))
        #expect(model.counted?.relevance.liveCategories == [.form, .mood, .doer])
    }

    @Test func aFormChipRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(VerbForm.ii)
        expected.toggle(VerbForm.ii)
        await expectRecounted(expected)
        #expect(model.counted?.plan.forms == [.i, .x])
    }

    /// Each chip of a row ticks its own value, not one value for the whole row.
    @Test(arguments: VerbForm.allCases)
    func eachFormChipTogglesItsOwnForm(_ form: VerbForm) async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(form)
        expected.toggle(form)
        await expectRecounted(expected)
    }

    @Test(arguments: Voice.allCases)
    func eachVoiceChipTogglesItsOwnVoice(_ voice: Voice) async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(voice)
        expected.toggle(voice)
        await expectRecounted(expected)
    }

    /// A group's playable types go in together, as the app's playable types say.
    @Test func aVerbTypeChipRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.toggle(VerbTypeGroup.ajwaf)
        expected.toggle(.ajwaf, playableTypes: model.playableTypes())
        await expectRecounted(expected)
        #expect(model.counted?.plan.verbTypes == [.salim, .ajwafWaw, .ajwafYa])
    }

    /// A group held back by the app's settings has nothing to put in, so the
    /// draft is unchanged; it still recounts.
    @Test func aHeldBackGroupChangesNothing() async {
        model.toggle(VerbTypeGroup.mahmuz)
        await expectRecounted(PlanDraft.firstOpen(length: .fixed(10)))
        #expect(model.counted?.plan.verbTypes == [.salim])
    }

    @Test func aLengthTapRecounts() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.choose(QuizPlan.Length.endless)
        expected.length = .endless
        await expectRecounted(expected)
        #expect(model.counted?.plan.length == .endless)
        #expect(model.counted?.questionCount == .words(1400))
    }

    /// Write the word with no tense ticked: Write the word is still live, but
    /// there is no word to write, so the count is empty and Start stays off.
    @Test func aSetupWithNoQuestionIsEmptyThoughAKindIsLive() async {
        var expected = PlanDraft.firstOpen(length: .fixed(10))
        model.choose(QuizType.produce)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        expected.quizType = .produce
        expected.toggle(Tense.madi)
        expected.toggle(Tense.mudari)
        await expectRecounted(expected)
        #expect(model.counted?.relevance.liveCategories == [.produce])
        #expect(model.counted?.questionCount == .questions(0))
        #expect(model.counted?.isEmpty == true)
    }

    /// Start after a tap gets the tapped draft's count, through the counter.
    @Test func startGetsTheTappedDraftsCount() async throws {
        model.toggle(Voice.majhul)
        let count = try #require(await HeldRecount.count(of: Task { await model.currentCount() }))
        #expect(count.plan == PracticeRig.draftPlan(of: model))
        #expect(count.questionCount == .words(2548))
    }
}
