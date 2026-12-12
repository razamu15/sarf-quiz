// A saved plan replayed against what the app plays: the app says which verb types
// are playable, and SarfQuiz decides what the replay keeps.

import Foundation
import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class SavedPlanReplayTests {
    private let storageName = "SavedPlanReplayTests-\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// A plan saved while mahmūz was released, replayed once it is held back:
    /// mahmūz is left out and reported, and is kept again once it is released.
    @Test func aReplayLeavesOutWhatTheAppHoldsBack() throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults))
        let saved = try JSONEncoder().encode(QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [],
            forms: [.i], verbTypes: [.salim, .mahmuz], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))

        let heldBack = try QuizPlan.restore(from: saved, playableTypes: model.playableTypes)
        #expect(heldBack.plan.verbTypes == [.salim])
        // ACCEPTED TRADE-OFF: compared field by field, because only SarfQuiz can build a DroppedChoice.
        #expect(heldBack.dropped.map(\.axis) == [.verbType])
        #expect(heldBack.dropped.map(\.value) == ["mahmuz"])

        model.settings[.mahmuzVerbs] = true
        let released = try QuizPlan.restore(from: saved, playableTypes: model.playableTypes)
        #expect(released.plan.verbTypes == [.salim, .mahmuz])
        #expect(released.dropped.isEmpty)
    }

    /// A plan saved at 10 or 20 questions, lengths no longer offered, restores with its
    /// own length: a plan holds a number, not a Settings choice.
    @Test(arguments: [10, 20])
    func aSavedLengthIsRestoredAsSaved(_ questions: Int) throws {
        let model = try AppModel.load(settings: Settings(defaults: defaults))
        let saved = try JSONEncoder().encode(QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(questions)))
        let restored = try QuizPlan.restore(from: saved, playableTypes: model.playableTypes)
        #expect(restored.plan.length == .fixed(questions))
        #expect(restored.dropped.isEmpty)
    }
}
