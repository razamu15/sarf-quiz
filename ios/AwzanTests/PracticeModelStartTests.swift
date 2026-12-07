// Start: it waits for the draft's count and plays its pool, as custom or endless; Write the word with no Arabic keyboard opens nothing; a start that draws no question says so until the draft changes; a second tap while one waits does nothing.
//
// The counts are relevance.js's for the same plans (Fixtures/plan-pools.json in SarfQuiz's tests).

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// Stands in for the app model's openQuiz: notes the plan and kind of each pool it
/// is handed, and answers what came of it as the test says.
///
/// Used by: PracticeModelStartTests.
@MainActor
private final class QuizOpenings {
    /// One pool handed to openQuiz: its plan, and how it is to be saved.
    struct Opening {
        let plan: QuizPlan
        let sessionKind: SessionKind
    }

    private(set) var opened: [Opening] = []
    private let opening: QuizOpening

    init(answering opening: QuizOpening) {
        self.opening = opening
    }

    func open(_ pool: WordPool, as sessionKind: SessionKind) -> QuizOpening {
        opened.append(Opening(plan: pool.plan, sessionKind: sessionKind))
        return opening
    }
}

@MainActor
struct PracticeModelStartTests {
    let rig: PracticeRig
    let model: PracticeModel

    /// The keyboards of a phone that has only added English.
    private let noArabic = ["en-US", "emoji"]

    init() throws {
        rig = try PracticeRig()
        model = rig.model(recount: rig.counter.recount)
    }

    /// On first open, Start plays the count shown, its pool's plan the draft's, saved as custom.
    @Test func startPlaysTheDraftsCountAsCustom() async {
        let openings = QuizOpenings(answering: .opened)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) == .started)
        #expect(openings.opened.map(\.plan) == [PracticeRig.draftPlan(of: model)])
        #expect(openings.opened.map(\.sessionKind) == [.custom])
        #expect(!model.startGaveNoQuestion)
    }

    /// The ∞ length is saved as endless.
    @Test func anEndlessStartIsSavedAsEndless() async {
        let openings = QuizOpenings(answering: .opened)
        model.choose(QuizPlan.Length.endless)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) == .started)
        #expect(openings.opened.map(\.plan.length) == [.endless])
        #expect(openings.opened.map(\.sessionKind) == [.endless])
    }

    /// Write the word on a phone with no Arabic keyboard opens nothing, and the bar
    /// doesn't say no question was drawn.
    @Test func writeTheWordWithNoArabicKeyboardOpensNothing() async {
        let openings = QuizOpenings(answering: .opened)
        model.choose(QuizType.produce)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open)
            == .needsArabicKeyboard)
        #expect(openings.opened.isEmpty)
        #expect(!model.startGaveNoQuestion)
    }

    /// With the Arabic keyboard added, Write the word starts as any type does.
    @Test func writeTheWordWithTheArabicKeyboardStarts() async {
        let openings = QuizOpenings(answering: .opened)
        model.choose(QuizType.produce)
        #expect(await model.start(installedKeyboardLanguages: ["en-US", "ar"], openQuiz: openings.open) == .started)
        #expect(openings.opened.map(\.plan.quizType) == [.produce])
    }

    /// A pool that draws no question: Start says so while the draft is the one it
    /// was tried on, and stops saying so in the frame of the next tap.
    @Test func aStartThatDrawsNoQuestionSaysSoUntilTheDraftChanges() async {
        let openings = QuizOpenings(answering: .gaveNoQuestion)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) == .gaveNoQuestion)
        #expect(openings.opened.count == 1)
        #expect(model.startGaveNoQuestion)
        model.toggle(Voice.majhul)
        #expect(!model.startGaveNoQuestion)
        model.toggle(Voice.majhul)
        #expect(model.startGaveNoQuestion)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// A Start whose count lands after Home's Start put a quiz up is stale: it
    /// does nothing, and the bar doesn't say the setup drew no question.
    @Test func aStartThatLandsUnderAnotherQuizDoesNothing() async {
        let openings = QuizOpenings(answering: .anotherQuizShowing)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open)
                == .anotherQuizShowing)
        #expect(openings.opened.count == 1)
        #expect(!model.startGaveNoQuestion)
    }

    /// No tense ticked counts no word: Start waits for that count and opens nothing.
    @Test func aStartWithNoWordOpensNothing() async {
        let openings = QuizOpenings(answering: .opened)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        #expect(await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) == .gaveNoQuestion)
        #expect(openings.opened.isEmpty)
        #expect(model.counted?.questionCount == .words(0))
    }

    /// Two taps while a recount is held: the second does nothing at once, and the
    /// first opens one quiz once the count lands.
    @Test func aSecondTapWhileStartWaitsDoesNothing() async throws {
        let held = HeldRecount(counter: rig.counter)
        let model = rig.model(recount: held.recount)
        let openings = QuizOpenings(answering: .opened)
        let noArabic = noArabic
        model.toggle(Voice.majhul)
        let first = Task { await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) }
        let second = Task { await model.start(installedKeyboardLanguages: noArabic, openQuiz: openings.open) }
        try #require(await HeldRecount.ended(Task { _ = await second.value }))
        #expect(await second.value == .anotherStartUnderWay)
        #expect(openings.opened.isEmpty)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        try #require(await HeldRecount.ended(Task { _ = await first.value }))
        #expect(await first.value == .started)
        #expect(openings.opened.map(\.plan) == [PracticeRig.draftPlan(of: model)])
    }
}
