// The Practice tab's draft, the last count of it that landed, each control's change to the draft, and Start, which plays the draft's count.

import Observation
import SarfCore
import SarfQuiz

// CHOICE: one file. The draft, the count and the running recount can be set
// only here, so every control goes through an intent below, and every intent
// recounts.
/// The Practice tab's draft, and the last count of it that landed. Every change
/// to the draft starts a recount off the main actor, and cancels the one before.
///
///     model.counted?.questionCount    words(1400), on first open
///     model.toggle(Voice.majhul)      // a recount starts; Practice keeps 1,400
///     model.counted?.questionCount    words(2548), once it lands
///
/// Used by: AppModel (makes one at launch, so the draft lasts while the app is
/// open), the Practice screen.
@MainActor @Observable
final class PracticeModel {
    /// The student's choices. Each intent changes it, then recounts.
    private(set) var draft: PlanDraft
    /// The last count that landed, or nil until the first one does. Practice shows
    /// it while a newer one runs.
    private(set) var counted: CountedSetup?
    /// The last recount started, or nil before the first change. It is kept after
    /// it ends. A newer change cancels it; tests await it.
    private(set) var runningRecount: Task<Void, Never>?
    /// The coverage the draft last followed; nil until the student has been asked.
    @ObservationIgnored private var followedCoverage: Coverage?
    /// A function and not a list, because a setting can change it while the app is open.
    let playableTypes: @MainActor () -> [VerbType]
    /// What the student chose for asking the doer, read each time a count is made,
    /// because a setting can change it while the app is open. The count resolves it
    /// from the pool it walks.
    let doerQuestionChoice: @MainActor () -> DoerQuestionChoice
    /// What the student has covered, read each time a plan is made, because it can change
    /// while the app is open. Nil when they were never asked, and then no plan is narrowed.
    let coverage: @MainActor () -> Coverage?
    /// Counts a plan, its card asking the doer as the choice given resolves, off the
    /// main actor: the counter's `recount` in the app, and one the test holds in the
    /// model's tests.
    let recount: @Sendable (QuizPlan, DoerQuestionChoice) async throws(CancellationError) -> CountedSetup

    // CHOICE: Start waits on a continuation that the next count of the draft to
    // land resumes, so a waiting Start never holds the main actor.
    // ACCEPTED TRADE-OFF: if a setting changes what is playable, or how the doer is
    // asked, while a Start waits, the count landing then is dropped and resumes no one. The Start
    // waits for the next recount of the draft, at the latest when the screen
    // appears again. Settings are on another tab, so this needs a tab switch mid-wait.
    /// Each Start waiting for a count of the draft, in the order they asked.
    @ObservationIgnored private var startsWaiting: [CheckedContinuation<CountedSetup, Never>] = []

    /// The plan of the last Start that drew no question, or nil when none has.
    /// The Start row says so while it is still the draft's plan.
    private(set) var planThatGaveNoQuestion: QuizPlan?
    /// Whether a Start is waiting for its count. Only one quiz cover can go up, so
    /// a second tap meanwhile does nothing.
    @ObservationIgnored private var startUnderWay = false

    /// Counts the draft once, where `firstCount` says: at once with `counter.count`,
    /// or off the main actor with `recount`.
    ///
    /// Used by: AppModel, at launch; the Practice previews and model tests.
    init(draft: PlanDraft, counter: SetupCounter, firstCount: PracticeFirstCount,
         playableTypes: @escaping @MainActor () -> [VerbType],
         doerQuestionChoice: @escaping @MainActor () -> DoerQuestionChoice,
         coverage: @escaping @MainActor () -> Coverage?,
         recount: @escaping @Sendable (QuizPlan, DoerQuestionChoice) async throws(CancellationError) -> CountedSetup) {
        self.draft = draft
        self.playableTypes = playableTypes
        self.doerQuestionChoice = doerQuestionChoice
        self.coverage = coverage
        self.recount = recount
        let coverageAtLaunch = coverage()
        self.draft.follow(coverageAtLaunch, after: nil, playableTypes: playableTypes())
        followedCoverage = coverageAtLaunch
        switch firstCount {
        case .atOnce:
            counted = counter.count(draftPlan(), doerQuestionChoice: doerQuestionChoice())
        case .offTheMainActor:
            // ACCEPTED TRADE-OFF: the Start row, and the ? in it, are missing
            // until this lands, a moment after launch, rather than launch waiting for it.
            counted = nil
            recountDraft()
        }
    }

    // MARK: The controls

    /// Picks the kind of question.
    ///
    /// Used by: the Practice screen's quiz-type cards.
    func choose(_ quizType: QuizType) {
        draft.quizType = quizType
        recountDraft()
    }

    /// Ticks a tense, or unticks it.
    ///
    /// Used by: the Practice screen's tense chips.
    func toggle(_ tense: Tense) {
        draft.toggle(tense)
        recountDraft()
    }

    /// Ticks a voice, or unticks it.
    ///
    /// Used by: the Practice screen's voice chips.
    func toggle(_ voice: Voice) {
        draft.toggle(voice)
        recountDraft()
    }

    /// Ticks a mood, or unticks it.
    ///
    /// Used by: the Practice screen's iʿrāb chips.
    func toggle(_ mood: Mood) {
        draft.toggle(mood)
        recountDraft()
    }

    /// Ticks a form, or unticks it.
    ///
    /// Used by: the Practice screen's form chips.
    func toggle(_ form: VerbForm) {
        draft.toggle(form)
        recountDraft()
    }

    /// Ticks a derived noun type, or unticks it.
    ///
    /// Used by: the Practice screen's derived noun chips.
    func toggle(_ derivedNounType: DerivedNounType) {
        draft.toggle(derivedNounType)
        recountDraft()
    }

    /// Picks a group of verb types, or drops it: its playable types all go in,
    /// or all come out.
    ///
    ///     toggle(.ajwaf)    salim   →   salim, ajwafWaw, ajwafYa
    ///
    /// Used by: the Practice screen's verb-type chips.
    func toggle(_ group: VerbTypeGroup) {
        draft.toggle(group, playableTypes: playableTypes())
        recountDraft()
    }

    /// Picks how many questions. It changes nothing about the pool, but Start
    /// plays the counted pool's plan, so that plan must have this length.
    ///
    /// Used by: PracticeStartRowSection, for the floating row's length.
    func choose(_ length: QuizPlan.Length) {
        draft.length = length
        recountDraft()
    }

    // MARK: The coverage

    /// Brings the draft up to date with what the student has covered, and recounts if the
    /// count shown is out of date: a table just added is ticked, one taken away is dropped.
    ///
    ///     Add the command   →   amr is ticked, and Start asks it
    ///
    /// Used by: the Practice screen, each time it appears and when the coverage changes under it.
    func followCoverage() {
        let coverageNow = coverage()
        var following = draft
        following.follow(coverageNow, after: followedCoverage, playableTypes: playableTypes())
        followedCoverage = coverageNow
        if following != draft { draft = following }
        recountIfOutOfDate()
    }

    /// What the cards need to know of a student who has not covered everything; nil for one
    /// who has, or who was never asked, and then every card is whole.
    ///
    /// Used by: the Practice screen, AppModel.startPracticeGuide().
    func partialCoverage(examples: CoverageExamples) -> PracticePartialCoverage? {
        PracticePartialCoverage(coverage(), playableTypes: playableTypes(), examples: examples)
    }

    // MARK: The recount

    /// The plan the draft makes now, narrowed to what is playable and what is covered.
    ///
    /// Used by: init, recountDraft(), isCurrent(_:), startGaveNoQuestion.
    private func draftPlan() -> QuizPlan {
        draft.plan(playableTypes: playableTypes(), covered: coverage()?.choices)
    }

    /// Cancels the running recount, and starts one for the draft's plan, and the
    /// doer question choice, as they are now. When it lands, it is shown only if both are
    /// still current, and every Start waiting gets it.
    ///
    ///     tap majhūl, tap it again    the first recount lands, is not the draft's, and is dropped
    ///
    /// Used by: every intent; recountIfOutOfDate(); currentCount().
    func recountDraft() {
        runningRecount?.cancel()
        let plan = draftPlan()
        let doerQuestionChoice = doerQuestionChoice()
        runningRecount = Task {
            // Cancelled before its walk began: a newer change has its own recount.
            guard let landed = try? await recount(plan, doerQuestionChoice) else { return }
            // The draft moved on, or a setting changed what is playable or how the doer
            // is asked, while it walked.
            guard isCurrent(landed) else { return }
            counted = landed
            let waiting = startsWaiting
            startsWaiting = []
            for start in waiting { start.resume(returning: landed) }
        }
    }

    // ACCEPTED TRADE-OFF: the model doesn't keep which plan its running recount is
    // of, so this also restarts one already counting the draft. That costs one walk.
    /// Recounts only when the count shown is not of the draft's plan and the current
    /// doer question choice, as after a setting changed what is playable or how the doer is asked.
    ///
    ///     mahmūz picked, then held back in More      the count shown still has it; this recounts
    ///     Ask the doer by set to Gender · Person · Number in More
    ///                                                the count shown ticks the doer; this recounts
    ///     Auto changed to Pronoun, the count still the same style
    ///                                                this recounts: a count is of the choice it was made for
    ///
    /// Used by: followCoverage(); the Practice model tests.
    func recountIfOutOfDate() {
        if let counted, isCurrent(counted) { return }
        recountDraft()
    }

    /// Whether a count is of the draft's plan as it is now, made for the doer question
    /// choice as it is now, so Start plays the style the count showed.
    ///
    /// Used by: recountDraft(), recountIfOutOfDate(), currentCount().
    private func isCurrent(_ count: CountedSetup) -> Bool {
        count.plan == draftPlan() && count.doerQuestionChoice == doerQuestionChoice()
    }

    // CHOICE: when the count shown is not the draft's, Start recounts the draft
    // itself, since a setting may have changed it with no recount under way. A
    // recount already walking the draft still lands first and ends the wait.
    /// The count of the draft's plan as it is now: the one shown, if it is the
    /// draft's, or the next one to land.
    ///
    ///     untick every tense, tap Start at once    waits for words(0), and Start plays nothing
    ///
    /// Used by: start(installedKeyboardLanguages:openQuiz:), which plays its pool, and
    /// starts nothing when it is empty.
    func currentCount() async -> CountedSetup {
        if let counted, isCurrent(counted) { return counted }
        recountDraft()
        return await withCheckedContinuation { startsWaiting.append($0) }
    }

    // MARK: Start

    // CHOICE: the keyboard is checked against the type of the count Start plays, not
    // the draft's at the tap, since the draft can change while Start waits.
    /// Start: waits for the draft's count, then plays its pool through `openQuiz`,
    /// saved as custom, or as endless for the ∞ length. Write the word with no
    /// Arabic keyboard starts nothing and answers so. A count that gives no
    /// question starts nothing, and the Start row says so until the draft changes.
    ///
    ///     first open, 10                       openQuiz(pool, .custom)    started
    ///     Write the word, no Arabic keyboard   nothing opened             needsArabicKeyboard
    ///     a pool that draws no question        nothing opened             gaveNoQuestion
    ///     Home's drill went up while it waited nothing opened             anotherQuizShowing
    ///
    /// Used by: the Practice screen's Start, with the app model's openQuiz.
    func start(installedKeyboardLanguages: [String],
               openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening) async -> PracticeStartOutcome {
        guard !startUnderWay else { return .anotherStartUnderWay }
        startUnderWay = true
        defer { startUnderWay = false }
        let count = await currentCount()
        if count.plan.quizType.needsArabicKeyboard(installedKeyboardLanguages: installedKeyboardLanguages) {
            return .needsArabicKeyboard
        }
        let sessionKind: SessionKind = switch count.plan.length {
        case .fixed:   .custom
        case .endless: .endless
        }
        guard !count.isEmpty else {
            planThatGaveNoQuestion = count.plan
            return .gaveNoQuestion
        }
        switch openQuiz(count.pool, sessionKind) {
        case .opened:
            return .started
        case .gaveNoQuestion:
            planThatGaveNoQuestion = count.plan
            return .gaveNoQuestion
        case .anotherQuizShowing:
            return .anotherQuizShowing
        }
    }

    /// Whether the last Start drew no question from the draft as it is now. Any
    /// change to the draft clears it.
    ///
    ///     a Start draws nothing, then majhūl is ticked    false, in the frame of the tap
    ///
    /// Used by: PracticeStartRowSection, which then says so and turns Start off.
    var startGaveNoQuestion: Bool {
        planThatGaveNoQuestion == draftPlan()
    }
}
