// The Practice model's recounts: the count shown until a newer one lands, an older one dropped, a cancel, a setting caught, and Start's count.
//
// Each recount is held until the test lets its plan through, so the test picks the order counts land in.
// The counts are the spec's (03-practice.md): 1,400 words on first open, 2,548 with majhūl.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// Sound verbs in forms I, II and X, marfūʿ, parsed: the first-open plan, with
/// the tenses, voices and length given.
///
/// Used by: the tests below.
private func soundVerbsPlan(tenses: Set<Tense> = [.madi, .mudari], voices: Set<Voice> = [.malum],
                            length: QuizPlan.Length = .fixed(10)) -> QuizPlan {
    QuizPlan(quizType: .identify, tenses: tenses, voices: voices, moods: [.raf], forms: [.i, .ii, .x],
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
}

/// First open. Used by: the tests below.
private let firstOpen = soundVerbsPlan()
/// First open, majhūl tapped. Used by: the tests below.
private let plusMajhul = soundVerbsPlan(voices: [.malum, .majhul])
/// That, then the māḍī unticked. Used by: the tests below.
private let plusMajhulNoMadi = soundVerbsPlan(tenses: [.mudari], voices: [.malum, .majhul])

@MainActor
struct PracticeModelRecountTests {
    let rig: PracticeRig
    let held: HeldRecount
    let model: PracticeModel

    init() throws {
        rig = try PracticeRig()
        held = HeldRecount(counter: rig.counter)
        model = rig.model(recount: held.recount)
    }

    // MARK: What the bar shows

    /// The first count is made at once, so there is one before any tap.
    @Test func theFirstCountIsThereBeforeAnyTap() {
        #expect(model.counted?.plan == firstOpen)
        #expect(model.counted?.questionCount == .words(1400))
        #expect(model.counted?.relevance.liveCategories == [.form, .tense, .doer])
        #expect(model.runningRecount == nil)
    }

    /// After a tap, the old count is shown until the new one lands.
    @Test func theOldCountIsShownUntilTheNewOneLands() async {
        model.toggle(Voice.majhul)
        #expect(model.counted?.plan == firstOpen)
        #expect(model.counted?.questionCount == .words(1400))

        await held.letThrough(plusMajhul)
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.plan == plusMajhul)
        #expect(model.counted?.questionCount == .words(2548))
    }

    /// Two taps, the newer let through first, then the older: the newer is
    /// shown, and the older, landing after it, is dropped by its plan. The newer
    /// change cancelled the older recount, and nothing cancelled the newer.
    @Test func anOlderCountLandingLateIsDropped() async {
        model.toggle(Voice.majhul)
        let older = model.runningRecount
        model.toggle(Tense.madi)
        let newer = model.runningRecount

        await held.letThrough(plusMajhulNoMadi)
        #expect(await HeldRecount.ended(newer))
        #expect(model.counted?.plan == plusMajhulNoMadi)

        await held.letThrough(plusMajhul)
        #expect(await HeldRecount.ended(older))
        #expect(model.counted?.plan == plusMajhulNoMadi)

        #expect(await held.cancelledRecounts(of: plusMajhul) == 1)
        #expect(await held.cancelledRecounts(of: plusMajhulNoMadi) == 0)
    }

    /// A tap and a tap back: the first plan's count is shown, whichever lands first.
    @Test(arguments: [true, false])
    func aTapAndATapBackShowTheFirstCount(tapBackLandsFirst: Bool) async {
        model.toggle(Voice.majhul)
        let tap = model.runningRecount
        model.toggle(Voice.majhul)
        let tapBack = model.runningRecount

        if tapBackLandsFirst {
            await held.letThrough(firstOpen)
            #expect(await HeldRecount.ended(tapBack))
            await held.letThrough(plusMajhul)
            #expect(await HeldRecount.ended(tap))
        } else {
            await held.letThrough(plusMajhul)
            #expect(await HeldRecount.ended(tap))
            await held.letThrough(firstOpen)
            #expect(await HeldRecount.ended(tapBack))
        }
        #expect(model.counted?.plan == firstOpen)
        #expect(model.counted?.questionCount == .words(1400))
    }

    /// A tap, a tap back and a tap again hold two recounts of one plan. Both
    /// end, and that plan's count is shown.
    @Test func twoRecountsOfOnePlanBothEnd() async {
        model.toggle(Voice.majhul)
        let first = model.runningRecount
        model.toggle(Voice.majhul)
        let back = model.runningRecount
        model.toggle(Voice.majhul)
        let again = model.runningRecount

        await held.letThrough(firstOpen)
        #expect(await HeldRecount.ended(back))
        await held.letThrough(plusMajhul)
        #expect(await HeldRecount.ended(first))
        #expect(await HeldRecount.ended(again))
        #expect(model.counted?.plan == plusMajhul)
    }

    /// The hang guard answers false when its limit runs out: a recount never let
    /// through has not ended. Let through, it has, and its count is shown.
    @Test func aRecountNeverLetThroughHasNotEnded() async {
        model.toggle(Voice.majhul)
        #expect(await HeldRecount.ended(model.runningRecount, within: .milliseconds(100)) == false)

        await held.letThrough(plusMajhul)
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.plan == plusMajhul)
    }

    /// A length tap recounts. The count stays the same, and its plan has the new
    /// length, which is the one Start plays.
    @Test func aLengthTapRecounts() async {
        let twenty = soundVerbsPlan(length: .fixed(20))
        model.choose(QuizPlan.Length.fixed(20))
        #expect(model.counted?.plan.length == .fixed(10))

        await held.letThrough(twenty)
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.plan == twenty)
        #expect(model.counted?.plan.length == .fixed(20))
        #expect(model.counted?.questionCount == .words(1400))
    }

    // MARK: A setting that changes what is playable

    /// Mahmūz released, picked, then held back again: the count shown still has
    /// it. On appearing the screen recounts without it, and once that lands a
    /// second call starts nothing.
    @Test func aSettingThatHoldsBackAPickedTypeIsCaughtOnAppearing() async throws {
        let storageName = "PracticeModelRecountTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        settings[.mahmuzVerbs] = true
        let model = rig.model(gate: { ContentGate(from: settings) }, recount: held.recount)

        model.toggle(VerbTypeGroup.mahmuz)
        let withMahmuz = PracticeRig.draftPlan(of: model)
        #expect(withMahmuz.verbTypes.contains { $0.group == .mahmuz })
        await held.letThrough(withMahmuz)
        #expect(await HeldRecount.ended(model.runningRecount))
        #expect(model.counted?.plan == withMahmuz)

        settings[.mahmuzVerbs] = false
        let heldBack = PracticeRig.draftPlan(of: model)
        #expect(heldBack.verbTypes == [.salim])
        #expect(model.counted?.plan == withMahmuz)

        model.recountIfOutOfDate()
        let caught = model.runningRecount
        await held.letThrough(heldBack)
        #expect(await HeldRecount.ended(caught))
        #expect(model.counted?.plan == heldBack)

        model.recountIfOutOfDate()
        #expect(model.runningRecount == caught)
    }

    /// With the count shown already the draft's, appearing starts nothing.
    @Test func appearingWithTheDraftsCountStartsNothing() {
        model.recountIfOutOfDate()
        #expect(model.runningRecount == nil)
    }

    // MARK: Start's count

    /// Start while a recount runs waits for it, and gets the draft's count.
    @Test func currentCountWaitsForTheRunningRecount() async throws {
        model.toggle(Voice.majhul)
        let start = Task { await model.currentCount() }
        #expect(await HeldRecount.count(of: start, within: .milliseconds(100)) == nil)

        await held.letThrough(plusMajhul)
        let count = try #require(await HeldRecount.count(of: start))
        #expect(count.plan == plusMajhul)
        #expect(count.questionCount == .words(2548))
    }

    /// Start tapped twice while a recount runs: both taps wait, and both get the
    /// draft's count when it lands.
    @Test func twoStartsWaitingBothGetTheCount() async throws {
        model.toggle(Voice.majhul)
        let first = Task { await model.currentCount() }
        let second = Task { await model.currentCount() }
        // Both are waiting before the count lands.
        #expect(await HeldRecount.count(of: first, within: .milliseconds(100)) == nil)
        #expect(await HeldRecount.count(of: second, within: .milliseconds(100)) == nil)

        await held.letThrough(plusMajhul)
        let firstCount = try #require(await HeldRecount.count(of: first))
        let secondCount = try #require(await HeldRecount.count(of: second))
        #expect(firstCount.plan == plusMajhul)
        #expect(secondCount.plan == plusMajhul)
    }

    /// Start with the draft's count shown gets it at once, and starts no recount.
    @Test func currentCountGivesTheCountShownWhenItIsTheDrafts() async throws {
        let count = try #require(await HeldRecount.count(of: Task { await model.currentCount() }))
        #expect(count.plan == firstOpen)
        #expect(count.questionCount == .words(1400))
        #expect(model.runningRecount == nil)
    }

    /// A tap made while Start waits: Start waits for that newer count instead.
    @Test func currentCountFollowsATapMadeWhileItWaits() async throws {
        model.toggle(Voice.majhul)
        let start = Task { await model.currentCount() }
        // Let the wait begin on the majhūl recount before the next tap.
        #expect(await HeldRecount.count(of: start, within: .milliseconds(100)) == nil)
        model.toggle(Tense.madi)

        await held.letThrough(plusMajhul)
        #expect(await HeldRecount.count(of: start, within: .milliseconds(100)) == nil)
        await held.letThrough(plusMajhulNoMadi)
        let count = try #require(await HeldRecount.count(of: start))
        #expect(count.plan == plusMajhulNoMadi)
    }

    /// A setting that changed what is playable, with no recount under way: Start
    /// recounts the draft itself, and gets that count.
    @Test func currentCountRecountsWhenASettingChangedWhatIsPlayable() async throws {
        let storageName = "PracticeModelRecountTests-\(UUID().uuidString)"
        defer { UserDefaults.standard.removePersistentDomain(forName: storageName) }
        let settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        settings[.mahmuzVerbs] = true
        let model = rig.model(gate: { ContentGate(from: settings) }, recount: held.recount)
        model.toggle(VerbTypeGroup.mahmuz)
        await held.letThrough(PracticeRig.draftPlan(of: model))
        #expect(await HeldRecount.ended(model.runningRecount))

        settings[.mahmuzVerbs] = false
        let heldBack = PracticeRig.draftPlan(of: model)
        let start = Task { await model.currentCount() }
        await held.letThrough(heldBack)
        let count = try #require(await HeldRecount.count(of: start))
        #expect(count.plan == heldBack)
    }
}
