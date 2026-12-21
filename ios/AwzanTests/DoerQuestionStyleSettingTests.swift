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

    /// Written to storage, so pinned as literals. The last two are what the setting
    /// has always written.
    @Test func itsStoredNamesArePinned() {
        #expect(SettingID.doerQuestionStyle.rawValue == "doerQuestionStyle")
        #expect(DoerQuestionChoice.choices.map(\.stored) == ["decidedBySetup", "pronoun", "genderPersonNumber"])
        #expect(DoerQuestionChoice(stored: "genderPersonNumber") == .genderPersonNumber)
        #expect(DoerQuestionChoice(stored: "pronoun") == .pronoun)
    }

    /// Until it is changed, the setup decides how the doer is asked.
    @Test func itStartsAtAuto() {
        #expect(settings[.doerQuestionStyle] == .decidedBySetup)
        #expect(Setting<DoerQuestionChoice>.doerQuestionStyle.audience == .user)
    }

    /// A student who had saved the split before keeps it, and one who had saved the
    /// pronoun keeps that.
    @Test func anEarlierSavedValueIsKept() {
        defaults.set(["doerQuestionStyle": "genderPersonNumber"], forKey: "settings.v1")
        #expect(Settings(defaults: defaults)[.doerQuestionStyle] == .genderPersonNumber)
        defaults.set(["doerQuestionStyle": "pronoun"], forKey: "settings.v1")
        #expect(Settings(defaults: defaults)[.doerQuestionStyle] == .pronoun)
    }

    /// A row on More, under its label, offering the three ways, Auto set, with a note.
    @Test func itIsARowOnMore() throws {
        let row = try row(in: MoreModel(settings: settings, bundle: .main))
        #expect(row.title == "Ask the doer by")
        #expect(row.options.map(\.label) == ["Auto", "Pronoun", "Split"])
        #expect(row.selectedOption == SettingOption(DoerQuestionChoice.decidedBySetup))
        #expect(row.note == "Auto asks the full pronoun when a card asks three or more things, and gender, person and number when it asks fewer.")
    }

    /// Picked on More, it is saved, and reads back after a relaunch.
    @Test func pickingItOnMoreSavesIt() throws {
        let model = MoreModel(settings: settings, bundle: .main)
        model.choose(SettingOption(DoerQuestionChoice.genderPersonNumber), for: try row(in: model))
        #expect(settings[.doerQuestionStyle] == .genderPersonNumber)
        #expect(Settings(defaults: defaults)[.doerQuestionStyle] == .genderPersonNumber)
    }

    /// A quiz opened from Practice's first-open plan asks the doer as the choice resolves when it opens:
    /// that plan asks three rows, so Auto asks the pronoun.
    @Test(arguments: DoerQuestionChoice.allCases)
    func aQuizAsksTheDoerAsTheChoiceSays(choice: DoerQuestionChoice) throws {
        settings[.doerQuestionStyle] = choice
        let app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        let pool = WordPool(plan: app.practice.draft.plan(playableTypes: app.playableTypes, covered: nil), lexicon: app.lexicon,
                            conjugation: app.conjugation)
        #expect(app.openQuiz(drawingFrom: pool, as: .custom) == .opened)
        let run = try #require(app.quizCover?.run)
        let style: DoerQuestionStyle = choice == .genderPersonNumber ? .genderPersonNumber : .pronoun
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

    /// The count Practice shows and the run Start opens ask the doer the same way, for each choice.
    @Test(arguments: DoerQuestionChoice.allCases)
    func aCountAndARunAgree(choice: DoerQuestionChoice) throws {
        settings[.doerQuestionStyle] = choice
        let app = try AppModel.load(settings: settings, historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        let counted = try #require(app.practice.counted)
        #expect(app.openQuiz(drawingFrom: counted.pool, as: .custom) == .opened)
        #expect(try #require(app.quizCover?.run).doerQuestionStyle == counted.doerQuestionStyle)
    }
}
