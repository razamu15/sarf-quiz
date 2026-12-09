// Drill these now on the stats segment: the weakest spot alone, a Form spot beside the forms mixed up with it, and why a spot can't be drilled.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Stats model, Drill these now")
struct StatsModelDrillTests {
    private let now = StatsRig.now
    private let formVII = JudgementCategoryInForm(judgementCategory: .form, form: .vii)
    private let arabicKeyboard = ["en-US", "ar"]
    private let noArabicKeyboard = ["en-US", "emoji"]

    /// One mistake made once, at `now`.
    ///
    /// Used by: formsPlayedAreTheFormsMixedUpEitherWayRound.
    private func made(_ pair: ConfusionPair) throws -> ConfusionPairCount {
        ConfusionPairCount(confusionPair: pair, count: 1, lastMadeAt: now,
                           latestExample: MistakeExample(wordSpec: try SampleWords.wrote(.ii), shownWord: nil, tip: nil))
    }

    /// Ten rows of one category on اِنْفَتَحَ (Form VII), all wrong, saved by hand:
    /// their answers can't be read back, so no mistake is on record.
    ///
    /// Used by: the tests below.
    private func tenWrongOnFormVII(_ category: JudgementCategory) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try StatsSampleAnswers.openedVII(), .identify, category,
                                                correct: 0, of: 10, at: now),
                             startedAt: now)
        return history
    }

    // MARK: Which forms a Form spot is drilled beside

    /// Ten Form VII words answered as Form VIII: the drill asks VII beside VIII,
    /// saved as a weak spot's drill of Break down the word.
    @Test func aFormSpotDrillsTheFormsMixedUpWithIt() async throws {
        let history = try RecordedHistory()
        let answers = try (0..<10).map {
            try StatsSampleAnswers.formOnlyAnswer(picking: .viii, at: now - 600 + Double($0) * 30)
        }
        try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: now - 700, answers: answers,
                         endedAt: now - 60)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().weakSpots.rows.map { StatsWording.weakSpotLabel($0.judgementCategoryInForm, doerRowName: .pronoun) } == ["Form · Form VII"])

        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        let opened = try #require(rig.log.opened.first)
        #expect(rig.log.opened.count == 1)
        #expect(opened.spot == formVII)
        #expect(opened.pool.plan.forms == [.vii, .viii])
        #expect(opened.pool.plan.quizType == .identify)
        #expect(rig.model.worstSpotDrill == .canStart)
    }

    /// Mixed up either way round, on the spot's own row only.
    @Test func formsPlayedAreTheFormsMixedUpEitherWayRound() throws {
        let mistakes = ConfusionPairs(pairCounts: try [
            made(.keys(category: .form, picked: [.form(.viii)], wanted: [.form(.vii)])),
            made(.keys(category: .form, picked: [.form(.vii)], wanted: [.form(.x)])),
            made(.keys(category: .form, picked: [.form(.ii)], wanted: [.form(.iii)])),
            made(.keys(category: .derivedForm, picked: [.form(.iv)], wanted: [.form(.vii)])),
            made(.keys(category: .voice, picked: [.voice(.malum)], wanted: [.voice(.majhul)])),
        ], unreadableQuestionCount: 0)
        #expect(StatsModel.formsPlayed(beside: formVII, mistakes: mistakes) == [.viii, .x])
        #expect(StatsModel.formsPlayed(beside: JudgementCategoryInForm(judgementCategory: .derivedForm, form: .vii),
                                       mistakes: mistakes) == [.iv])
        // Any other row is answered with no form: its drill reads none.
        #expect(StatsModel.formsPlayed(beside: JudgementCategoryInForm(judgementCategory: .voice, form: .vii),
                                       mistakes: mistakes).isEmpty)
    }

    // MARK: Why a spot can't be drilled

    /// A Form spot with no mix-up on record can't be drilled yet, and says so.
    @Test func aFormSpotWithNoMixUpOnRecordCantBeDrilledYet() async throws {
        let history = try tenWrongOnFormVII(.form)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        #expect(rig.model.worstSpotDrill == .cannotDrill(.needsAnotherForm))
        #expect(rig.model.drillLine == "No other form has been mixed up with Form VII yet, so it can't be drilled yet.")
        #expect(rig.log.opened.isEmpty)
    }

    /// Form VII has no passive, so its words can't ask Voice: the rule's own reason.
    @Test func aRowItsWordsCantAskSaysTheRulesOwnReason() async throws {
        let history = try tenWrongOnFormVII(.voice)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        guard case .cannotDrill(.categoryRetired(let rule)) = rig.model.worstSpotDrill else {
            Issue.record("Voice · Form VII was not retired: \(String(describing: rig.model.worstSpotDrill))")
            return
        }
        #expect(rule.judgementCategory == .voice)
        #expect(rig.model.drillLine == "Voice can't be drilled in Form VII: only one voice reachable.")
        #expect(rig.log.opened.isEmpty)
    }

    /// Form IX has no word: a spot in it says so.
    @Test func aSpotWithNoWordInItsFormSaysSo() async throws {
        let history = try tenWrongOnFormVII(.tense)
        for row in try history.context.fetch(FetchDescriptor<SavedVerdict>()) {
            row.form = VerbForm.ix.rawValue
        }
        try history.context.save()
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        #expect(rig.model.worstSpotDrill == .cannotDrill(.noWordInForm))
        #expect(rig.model.drillLine == "None of the verbs you can drill are in Form IX.")
    }

    /// Words that give no question turn the button off with its own line.
    @Test func aDrillThatGaveNoQuestionSaysSo() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .tense, correct: 0, of: 10, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        rig.log.opening = .gaveNoQuestion
        await rig.model.reload()
        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        #expect(rig.model.worstSpotDrill == .gaveNoQuestion)
        #expect(rig.model.drillLine == "This drill could not make a question.")
    }

    // MARK: The weakest alone

    /// Of two weak spots the drill takes the weaker, Tense · Form II, alone.
    @Test func theDrillTakesTheWeakestSpotAlone() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .tense, correct: 1, of: 10, at: now)
                             + HandBuiltRow.tally(wrote, .identify, .voice, correct: 4, of: 10, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().weakSpots.rows.map { StatsWording.weakSpotLabel($0.judgementCategoryInForm, doerRowName: .pronoun) }
                == ["Tense · Form II", "Voice · Form II"])
        #expect(rig.model.drillLine == "Drills Tense · Form II, the weakest.")
        await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        let opened = try #require(rig.log.opened.first)
        #expect(opened.spot == JudgementCategoryInForm(judgementCategory: .tense, form: .ii))
        #expect(opened.pool.plan.forms == [.ii])
    }

    /// A second tap while the first starts the drill opens nothing more.
    @Test func aSecondTapWhileStartingDoesNothing() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .tense, correct: 0, of: 10, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        async let first = rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        async let second = rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        _ = await (first, second)
        #expect(rig.log.opened.count == 1)
    }

    // MARK: The Arabic keyboard

    /// Ten wrong rows of one category on a Form II word, in one quiz type.
    ///
    /// Used by: the Arabic keyboard tests.
    private func tenWrongOnFormII(_ quizType: QuizType, _ category: JudgementCategory) throws -> HandBuiltHistory {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), quizType, category, correct: 0, of: 10, at: now),
                             startedAt: now)
        return history
    }

    /// A Write the word spot on a phone with no Arabic keyboard asks for it and
    /// opens no quiz; the button stays ready for the tap after the keyboard is added.
    @Test func aWriteTheWordSpotWithNoArabicKeyboardAsksForIt() async throws {
        let history = try tenWrongOnFormII(.produce, .produce)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let outcome = await rig.model.drillTheWorstSpot(installedKeyboardLanguages: noArabicKeyboard)
        #expect(outcome == .needsArabicKeyboard)
        #expect(rig.log.opened.isEmpty)
        #expect(rig.model.worstSpotDrill == .canStart)
    }

    /// With the Arabic keyboard added, the same spot's drill opens, of Write the word.
    @Test func aWriteTheWordSpotWithTheArabicKeyboardOpens() async throws {
        let history = try tenWrongOnFormII(.produce, .produce)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let outcome = await rig.model.drillTheWorstSpot(installedKeyboardLanguages: arabicKeyboard)
        #expect(outcome == .showedItself)
        let opened = try #require(rig.log.opened.first)
        #expect(rig.log.opened.count == 1)
        #expect(opened.pool.plan.quizType == .produce)
    }

    /// A Break down the word spot is answered by tapping, so it never asks for the keyboard.
    @Test func aParseTheWordSpotNeverAsksForTheArabicKeyboard() async throws {
        let history = try tenWrongOnFormII(.identify, .tense)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let outcome = await rig.model.drillTheWorstSpot(installedKeyboardLanguages: noArabicKeyboard)
        #expect(outcome == .showedItself)
        let opened = try #require(rig.log.opened.first)
        #expect(opened.pool.plan.quizType == .identify)
    }
}
