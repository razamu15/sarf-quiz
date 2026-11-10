// An empty saved history in memory, and the words its tests file verdicts under.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// A store of the history schema held in memory, so each test starts empty and
/// leaves nothing behind; and the sample facts the history tests write into it.
///
/// Used by: HistoryStoreTests, SavedVerdictTests, SavedSessionTests, the writer's,
/// the recorder's and the stats' tests, HandBuiltHistory, SampleAnswers.
enum HistoryContainer {
    /// A new, empty store. Keep the container for as long as its context is used.
    ///
    /// Used by: HistoryStoreTests, HistoryServiceTests, SavedAnswerReadTests,
    /// HistoryRoundTripTests, HistoryRecorderTests, HandBuiltHistory.
    static func inMemory() throws -> ModelContainer {
        try ModelContainer(
            for: Schema(versionedSchema: HistorySchemaV1.self),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    /// One fixed instant, 2026-11-04 21:31:07 UTC, so a saved date can be compared.
    ///
    /// Used by: every history test that writes a date.
    static let answeredAt = Date(timeIntervalSince1970: 1_793_827_867)

    /// A word of a root in the bundled lexicon, or the test fails.
    ///
    /// Used by: `presentActiveShe`, `passiveParticipleX`, SavedVerdictTests, SampleAnswers.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) throws -> WordSpec {
        let root = try #require(try LexiconService.load().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return WordSpec(root: root, form: form, position: position)
    }

    /// تَنْصُرُ: نصر, Form I, present active marfūʿ, she.
    ///
    /// Used by: HistoryStoreTests, SavedVerdictTests, HistoryServiceTests,
    /// HandBuiltHistory, SampleAnswers.
    static func presentActiveShe() throws -> WordSpec {
        try wordSpec("نصر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3fs))
    }

    /// مُسْتَخْرَج: خرج, Form X, ism mafʿūl.
    ///
    /// Used by: SavedVerdictTests, SampleAnswers.
    static func passiveParticipleX() throws -> WordSpec {
        try wordSpec("خرج", .x, .derivedNoun(type: .ismMaful))
    }

    /// The plan of a Sound verbs drill.
    ///
    /// Used by: HistoryStoreTests, SavedSessionTests, HistoryServiceTests,
    /// HistoryRoundTripTests.
    static func soundVerbsPlan() -> QuizPlan {
        QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                 forms: [.i], verbTypes: [.salim, .mudaaf], length: .fixed(5))
    }

    /// A Practice setup over both voices, past and present, Forms I and X, ten
    /// questions. A hand-built card asks all five rows; a drawn one asks four, as
    /// marfūʿ is its one mood.
    ///
    /// Used by: HistoryStoreTests, HistoryServiceTests, SavedAnswerReadTests,
    /// HistoryRecorderTests (the run it plays), HandBuiltHistory, AppModelMoreTests.
    static func practicePlan() -> QuizPlan {
        QuizPlan(quizType: .identify, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf],
                 forms: [.i, .x], verbTypes: [.salim], length: .fixed(10))
    }
}
