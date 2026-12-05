// The setting that asks the doer by gender, person and number: its stored names, its row on More, and the quiz it opens.

import Foundation
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class DoerQuestionStyleSettingTests {
    private let storageName = "DoerQuestionStyleSettingTests-\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let settings: Settings

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
        settings = Settings(defaults: defaults)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// The setting's row on More.
    private func row(in model: MoreModel) throws -> MoreModel.SettingRow {
        try #require(model.settingRows(in: .study).first { $0.id == .doerQuestionStyle }, "More has no row for the doer style")
    }

    /// Written to storage, so pinned as literals.
    @Test func itsStoredNamesArePinned() {
        #expect(SettingID.doerQuestionStyle.rawValue == "doerQuestionStyle")
        #expect(DoerQuestionStyle.choices.map(\.stored) == ["pronoun", "genderPersonNumber"])
        #expect(DoerQuestionStyle(stored: "genderPersonNumber") == .genderPersonNumber)
    }

    /// Until it is changed, the doer is asked by pronoun.
    @Test func itStartsAtPronoun() {
        #expect(settings[.doerQuestionStyle] == .pronoun)
        #expect(Setting<DoerQuestionStyle>.doerQuestionStyle.audience == .user)
    }

    /// A row on More, under its label, offering both ways, the pronoun one set.
    @Test func itIsARowOnMore() throws {
        let row = try row(in: MoreModel(settings: settings, bundle: .main))
        #expect(row.title == "Ask the doer by")
        #expect(row.options.map(\.label) == ["Pronoun", "Gender, person, number"])
        #expect(row.selectedOption == SettingOption(DoerQuestionStyle.pronoun))
    }

    /// Picked on More, it is saved, and reads back after a relaunch.
    @Test func pickingItOnMoreSavesIt() throws {
        let model = MoreModel(settings: settings, bundle: .main)
        model.choose(SettingOption(DoerQuestionStyle.genderPersonNumber), for: try row(in: model))
        #expect(settings[.doerQuestionStyle] == .genderPersonNumber)
        #expect(Settings(defaults: defaults)[.doerQuestionStyle] == .genderPersonNumber)
    }

    /// A quiz opened from Practice's first-open plan asks the doer as the setting says when it opens.
    @Test(arguments: DoerQuestionStyle.allCases)
    func aQuizAsksTheDoerAsTheSettingSays(style: DoerQuestionStyle) throws {
        settings[.doerQuestionStyle] = style
        let app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        let pool = WordPool(plan: app.practice.draft.plan(playableTypes: app.playableTypes), lexicon: app.lexicon,
                            conjugation: app.conjugation)
        #expect(app.openQuiz(drawingFrom: pool, as: .custom) == .opened)
        let run = try #require(app.quizCover?.run)
        #expect(run.doerQuestionStyle == style)
        let expectedAxes: [ParseAxis]
        switch style {
        case .pronoun:            expectedAxes = [.form, .tense, .doer]
        case .genderPersonNumber: expectedAxes = [.form, .tense, .gender, .person, .number]
        }
        for question in run.questions {
            guard case .parse(let rows) = question.response else {
                Issue.record("a parse quiz asked a \(question.category) question"); continue
            }
            #expect(rows.map(\.axis) == expectedAxes)
        }
    }
}
