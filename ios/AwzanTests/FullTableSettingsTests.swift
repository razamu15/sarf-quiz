// The Full table settings and the sections: stored names, starting values, options, each setting's section, and the grid labelling they make.

import Foundation
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class FullTableSettingsTests {
    private let storageName = "FullTableSettingsTests-\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let settings: Settings

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
        settings = Settings(defaults: defaults)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    // MARK: Stored names

    /// Written to storage, so pinned as literals.
    @Test func theStoredNamesArePinned() {
        #expect(SettingID.fullTablePersonLabels.rawValue == "fullTablePersonLabels")
        #expect(SettingID.fullTableLabelLanguage.rawValue == "fullTableLabelLanguage")
        #expect(SettingID.fullTableGenderMark.rawValue == "fullTableGenderMark")
        #expect(FullTablePersonLabels.choices.map(\.stored) == ["right", "left", "off"])
        #expect(FullTableLabelLanguage.choices.map(\.stored) == ["arabicOverEnglish", "english", "arabic"])
        #expect(FullTableGenderMark.choices.map(\.stored) == ["text", "colour", "stripe", "none"])
    }

    @Test func theChoicesAndTheirLabelsArePinned() {
        #expect(FullTablePersonLabels.choices.map(\.choiceLabel) == ["Right", "Left", "Off"])
        #expect(FullTableLabelLanguage.choices.map(\.choiceLabel) == ["Both", "English", "Arabic"])
        #expect(FullTableGenderMark.choices.map(\.choiceLabel) == ["m / f", "Colour", "Stripe", "None"])
    }

    // MARK: Starting values and options

    @Test func theyStartAsChosen() {
        #expect(settings[.fullTablePersonLabels] == .right)
        #expect(settings[.fullTableLabelLanguage] == .arabicOverEnglish)
        #expect(settings[.fullTableGenderMark] == .text)
    }

    @Test func eachIsAStudentSettingWithItsLabel() {
        let entries: [any SettingEntry] = [
            Setting<FullTablePersonLabels>.fullTablePersonLabels,
            Setting<FullTableLabelLanguage>.fullTableLabelLanguage,
            Setting<FullTableGenderMark>.fullTableGenderMark,
        ]
        #expect(entries.map(\.audience) == [.user, .user, .user])
        #expect(entries.map(\.label) == ["Person labels", "Label language", "Gender"])
        #expect(entries.map { $0.options.map(\.stored) } == [
            ["right", "left", "off"],
            ["arabicOverEnglish", "english", "arabic"],
            ["text", "colour", "stripe", "none"],
        ])
    }

    // MARK: Saving

    @Test func aChangeIsSavedUnderItsStoredNamesAndSurvivesARelaunch() {
        settings[.fullTablePersonLabels] = .left
        settings[.fullTableLabelLanguage] = .english
        settings[.fullTableGenderMark] = .stripe
        #expect(defaults.dictionary(forKey: "settings.v1") as? [String: String] == [
            "fullTablePersonLabels": "left", "fullTableLabelLanguage": "english", "fullTableGenderMark": "stripe",
        ])
        let reopened = Settings(defaults: defaults)
        #expect(reopened[.fullTablePersonLabels] == .left)
        #expect(reopened[.fullTableLabelLanguage] == .english)
        #expect(reopened[.fullTableGenderMark] == .stripe)
    }

    @Test func theStartingValuesAreNotSaved() {
        settings[.fullTableGenderMark] = .colour
        settings[.fullTableGenderMark] = .text
        #expect(defaults.dictionary(forKey: "settings.v1") as? [String: String] == [:])
    }

    /// A saved value that names no choice reads as the starting value, like any setting's.
    @Test func aSavedValueThatIsNoChoiceReadsAsTheStartingValue() {
        defaults.set(["fullTablePersonLabels": "top", "fullTableLabelLanguage": "", "fullTableGenderMark": "tint"],
                     forKey: "settings.v1")
        let reopened = Settings(defaults: defaults)
        #expect(reopened[.fullTablePersonLabels] == .right)
        #expect(reopened[.fullTableLabelLanguage] == .arabicOverEnglish)
        #expect(reopened[.fullTableGenderMark] == .text)
        #expect(reopened.fullTableLabelling
            == ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text))
    }

    // MARK: Sections

    /// Written out here, not read from the table, so a wrong row shows.
    @Test func eachSettingStatesItsSection() {
        let sections = Dictionary(uniqueKeysWithValues: Settings.entries.map { ($0.id, $0.section) })
        #expect(sections == [
            .appearance: .study, .defaultQuizLength: .study, .doerQuestionStyle: .study, .showWhatASetupAsks: .study,
            .showHistory: .study, .whyButtons: .study, .wholeWordOnAnswerCard: .study,
            .fullTablePersonLabels: .fullTable, .fullTableLabelLanguage: .fullTable, .fullTableGenderMark: .fullTable,
            .aiExplain: .developer, .detailedStats: .developer, .compareCharts: .developer,
            .monetization: .developer, .mahmuzVerbs: .developer, .lafifVerbs: .developer, .doerRowName: .developer,
        ])
    }

    /// The sections in the order More draws them, the developer one on the debug page.
    @Test func theSectionsAreInOrder() {
        #expect(SettingSection.allCases == [.study, .fullTable, .developer])
    }

    /// Developer levers are the developer section's and nothing else is.
    @Test func theDeveloperSectionIsTheDevAudience() {
        for entry in Settings.entries {
            #expect((entry.audience == .dev) == (entry.section == .developer), "\(entry.id)")
        }
    }

    // MARK: The More section

    /// Tapping Stripe on the Gender row saves only that setting.
    @Test func tappingASegmentOfTheFullTableSectionSavesIt() throws {
        let model = MoreModel(settings: settings, bundle: .main)
        let gender = try #require(model.settingRows(in: .fullTable).first { $0.id == .fullTableGenderMark })
        let selection = MoreSettingRow.selection(of: gender, in: model)
        #expect(selection.wrappedValue == SettingOption(FullTableGenderMark.text))
        selection.wrappedValue = SettingOption(FullTableGenderMark.stripe)
        #expect(settings[.fullTableGenderMark] == .stripe)
        #expect(settings[.fullTablePersonLabels] == .right)
        #expect(settings[.appearance] == .system)
    }

    // MARK: The grid labelling

    private static let personLabels: [(FullTablePersonLabels, ParadigmGridLabelling.PersonLabels)] = [
        (.right, .right), (.left, .left), (.off, .off),
    ]
    private static let languages: [(FullTableLabelLanguage, ParadigmGridLabelling.Language)] = [
        (.arabicOverEnglish, .arabicOverEnglish), (.english, .english), (.arabic, .arabic),
    ]
    private static let genderMarks: [(FullTableGenderMark, ParadigmGridLabelling.GenderMark)] = [
        (.text, .text), (.colour, .colour), (.stripe, .stripe), (.none, .none),
    ]

    /// Every combination of the three settings, against the labelling written out beside it.
    @Test func everyCombinationMakesItsLabelling() {
        var combinations = 0
        for (savedPersonLabels, personLabels) in Self.personLabels {
            for (savedLanguage, language) in Self.languages {
                for (savedGenderMark, genderMark) in Self.genderMarks {
                    settings[.fullTablePersonLabels] = savedPersonLabels
                    settings[.fullTableLabelLanguage] = savedLanguage
                    settings[.fullTableGenderMark] = savedGenderMark
                    #expect(settings.fullTableLabelling
                        == ParadigmGridLabelling(personLabels: personLabels, language: language, genderMark: genderMark),
                        "\(savedPersonLabels) \(savedLanguage) \(savedGenderMark)")
                    combinations += 1
                }
            }
        }
        #expect(combinations == 36)
    }

    @Test func theShippedSettingsMakeTheDefaultLabelling() {
        #expect(settings.fullTableLabelling
            == ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text))
    }
}
