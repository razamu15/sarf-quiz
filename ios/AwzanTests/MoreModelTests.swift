// The More model: which settings rows it lists, what choosing does, the fonts'
// licences and the version. Nothing here draws anything; each control's taps
// are checked here instead.

import Foundation
import SwiftUI
import Synchronization
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class MoreModelTests {
    private let storageName = "MoreModelTests-\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let settings: Settings
    private let model: MoreModel

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
        settings = Settings(defaults: defaults)
        model = MoreModel(settings: settings, bundle: .main)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func row(_ id: SettingID) throws -> MoreModel.SettingRow {
        try #require(SettingSection.allCases.flatMap { model.settingRows(in: $0) }.first { $0.id == id }, "no row for \(id)")
    }

    // MARK: The rows

    /// Each section's rows are the table's settings of that section, in its order.
    @Test func theRowsOfASectionAreItsSettingsInTableOrder() {
        #expect(model.settingRows(in: .study).map(\.id)
            == [.appearance, .defaultQuizLength, .doerQuestionStyle, .showWhatASetupAsks, .showHistory, .whyButtons,
                .wholeWordOnAnswerCard])
        #expect(model.settingRows(in: .study).map(\.title)
            == ["Appearance", "Default quiz length", "Ask the doer by", "Show what a setup asks", "Show history",
                "Explain buttons", "Compare the whole word"])
        #expect(model.settingRows(in: .fullTable).map(\.id)
            == [.fullTablePersonLabels, .fullTableLabelLanguage, .fullTableGenderMark])
        #expect(model.settingRows(in: .fullTable).map(\.title) == ["Person labels", "Label language", "Gender"])
    }

    /// More lists every `user` setting, once, in Study then Full table, and no lever.
    /// Show history is listed only while the Stats page it is about is offered.
    @Test func everyUserSettingIsInOneOfMoresSections() {
        model.settings[.detailedStats] = true
        let listed = [SettingSection.study, .fullTable].flatMap { model.settingRows(in: $0) }.map(\.id)
        #expect(listed == Settings.entries.filter { $0.audience == .user }.map(\.id))
    }

    /// The Full table section's rows offer the choices, with the shipped value set.
    @Test func theFullTableRowsOfferTheirChoices() throws {
        #expect(try row(.fullTablePersonLabels).options.map(\.label) == ["Right", "Left", "Off"])
        #expect(try row(.fullTableLabelLanguage).options.map(\.label) == ["Both", "English", "Arabic"])
        #expect(try row(.fullTableGenderMark).options.map(\.label) == ["m / f", "Colour", "Stripe", "None"])
        #expect(model.settingRows(in: .fullTable).map(\.selectedOption.label) == ["Right", "Both", "m / f"])
    }

    @Test func eachRowOffersItsSettingsChoices() throws {
        #expect(try row(.appearance).options.map(\.label) == ["System", "Paper", "Night"])
        #expect(try row(.defaultQuizLength).options.map(\.label) == ["5", "15", "∞"])
        #expect(try row(.showWhatASetupAsks).options.map(\.label) == ["Off", "On"])
    }

    @Test func aRowShowsWhatIsSetAsShipped() throws {
        #expect(try row(.appearance).selectedOption == SettingOption(Appearance.system))
        #expect(try row(.defaultQuizLength).selectedOption == SettingOption(QuizLengthChoice.fifteen))
        #expect(try row(.showWhatASetupAsks).selectedOption.label == "On")
    }

    /// A value saved before the screen opened is the one it shows.
    @Test func aRowShowsWhatWasSaved() throws {
        settings[.appearance] = .night
        settings[.defaultQuizLength] = .five
        settings[.showWhatASetupAsks] = false
        let reopened = MoreModel(settings: Settings(defaults: defaults), bundle: .main)
        #expect(reopened.settingRows(in: .study).map(\.selectedOption.label) == ["Night", "5", "Auto", "Off", "On", "On", "On"])
    }

    // MARK: Choosing

    /// Tapping Night on the Appearance row.
    @Test func choosingNightSetsTheAppearance() throws {
        let appearance = try row(.appearance)
        model.choose(appearance.options[2], for: appearance)
        #expect(settings[.appearance] == .night)
        #expect(try row(.appearance).selectedOption.label == "Night")
        #expect(settings[.defaultQuizLength] == .fifteen)
    }

    /// Tapping Paper, then System, on the Appearance row.
    @Test func choosingPaperThenSystem() throws {
        model.choose(SettingOption(Appearance.paper), for: try row(.appearance))
        #expect(settings[.appearance] == .paper)
        model.choose(SettingOption(Appearance.system), for: try row(.appearance))
        #expect(settings[.appearance] == .system)
    }

    /// Tapping each length on the Default quiz length row.
    @Test func choosingEachLengthSetsTheDefault() throws {
        for (option, length) in zip(try row(.defaultQuizLength).options, QuizLengthChoice.allCases) {
            model.choose(option, for: try row(.defaultQuizLength))
            #expect(settings[.defaultQuizLength] == length)
        }
        #expect(settings[.appearance] == .system)
    }

    /// RootView reads the appearance as it draws, so it is told the moment the
    /// row changes it, and Night becomes the dark scheme.
    @Test func theAppearanceTakesEffectAtOnce() throws {
        let changed = Mutex(false)
        withObservationTracking {
            _ = settings[.appearance]
        } onChange: {
            changed.withLock { $0 = true }
        }
        model.choose(SettingOption(Appearance.night), for: try row(.appearance))
        #expect(changed.withLock { $0 })
        #expect(settings[.appearance].colorScheme == .dark)
    }

    /// The Study section reads the rows as it draws, so it redraws with the new choice.
    @Test func theRowsAreRedrawnWhenAChoiceIsMade() throws {
        let changed = Mutex(false)
        withObservationTracking {
            _ = model.settingRows(in: .study)
        } onChange: {
            changed.withLock { $0 = true }
        }
        model.choose(SettingOption(QuizLengthChoice.five), for: try row(.defaultQuizLength))
        #expect(changed.withLock { $0 })
    }

    // MARK: Licences

    @Test func theLicencesAreTheTwoFamiliesTheArabicFirst() {
        #expect(model.licences.map(\.family) == ["Scheherazade New", "Newsreader"])
    }

    /// Every font in the app is covered by one licence, and no licence names a
    /// font that isn't there.
    @Test func everyBundledFontHasALicence() throws {
        let fontFiles = try #require(Bundle.main.urls(forResourcesWithExtension: "ttf", subdirectory: nil))
            .map(\.lastPathComponent)
        let covered = model.licences.flatMap(\.fontFiles)
        #expect(Set(fontFiles) == Set(covered))
        #expect(covered.count == Set(covered).count)
    }

    /// Tapping Licences shows each text as it ships, read from the app.
    @Test func eachLicenceTextIsReadFromTheApp() throws {
        let scheherazade = try #require(try model.text(of: model.licences[0]))
        let newsreader = try #require(try model.text(of: model.licences[1]))
        #expect(scheherazade.hasPrefix("Copyright (c) 1994-2024, SIL Global"))
        #expect(newsreader.hasPrefix("Copyright 2020 The Newsreader Project Authors"))
        for text in [scheherazade, newsreader] {
            #expect(text.contains("SIL OPEN FONT LICENSE Version 1.1"))
            #expect(text.contains("OTHER DEALINGS IN THE FONT SOFTWARE."))
        }
    }

    @Test func aLicenceFileNotInTheAppHasNoText() throws {
        let missing = MoreModel.FontLicence(family: "Amiri", licenceFile: "Amiri-OFL.txt", fontFiles: ["Amiri.ttf"])
        #expect(try model.text(of: missing) == nil)
    }

    /// A file that is in the app but is not text is an error, not a missing
    /// licence. A font file stands in for it.
    @Test func aLicenceFileThatIsNotTextIsAnError() {
        let notText = MoreModel.FontLicence(family: "Newsreader", licenceFile: "Newsreader.ttf", fontFiles: [])
        #expect(throws: (any Error).self) { try model.text(of: notText) }
    }

    // MARK: The version

    @Test func theVersionIsTheBundlesTwoNumbers() {
        let info: [String: Any] = ["CFBundleShortVersionString": "0.1", "CFBundleVersion": "7"]
        #expect(MoreModel.AppVersion(infoDictionary: info) == MoreModel.AppVersion(marketingVersion: "0.1", buildNumber: "7"))
    }

    @Test func aBundleMissingEitherNumberHasNoVersion() {
        #expect(MoreModel.AppVersion(infoDictionary: ["CFBundleShortVersionString": "0.1"]) == nil)
        #expect(MoreModel.AppVersion(infoDictionary: ["CFBundleVersion": "7"]) == nil)
        #expect(MoreModel.AppVersion(infoDictionary: nil) == nil)
    }

    /// The model reads the app's own bundle, which records both.
    @Test func theAppRecordsItsVersion() throws {
        let info = try #require(Bundle.main.infoDictionary)
        let version = try #require(model.version)
        #expect(version.marketingVersion == info["CFBundleShortVersionString"] as? String)
        #expect(version.buildNumber == info["CFBundleVersion"] as? String)
    }
}
