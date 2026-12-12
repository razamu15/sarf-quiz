// The Study section's segmented controls: what each shows selected, and what a
// tap on a segment saves. Nothing here draws anything.

import Foundation
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class MoreStudySectionTests {
    private let storageName = "MoreStudySectionTests-\(UUID().uuidString)"
    private let settings: Settings
    private let model: MoreModel

    init() throws {
        settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        model = MoreModel(settings: settings, bundle: .main)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func row(_ id: SettingID) throws -> MoreModel.SettingRow {
        try #require(model.settingRows(in: .study).first { $0.id == id }, "no row for \(id)")
    }

    @Test func eachControlShowsItsRowsValue() throws {
        settings[.defaultQuizLength] = .five
        settings[.showWhatASetupAsks] = false
        #expect(MoreSettingRow.selection(of: try row(.appearance), in: model).wrappedValue
            == SettingOption(Appearance.system))
        #expect(MoreSettingRow.selection(of: try row(.defaultQuizLength), in: model).wrappedValue
            == SettingOption(QuizLengthChoice.five))
        #expect(MoreSettingRow.selection(of: try row(.showWhatASetupAsks), in: model).wrappedValue
            == SettingOption(false))
    }

    /// Tapping Night on the Appearance control saves it, and the row drawn next
    /// shows it.
    @Test func tappingASegmentSavesIt() throws {
        let appearance = MoreSettingRow.selection(of: try row(.appearance), in: model)
        appearance.wrappedValue = SettingOption(Appearance.night)
        #expect(settings[.appearance] == .night)
        #expect(MoreSettingRow.selection(of: try row(.appearance), in: model).wrappedValue
            == SettingOption(Appearance.night))
    }

    /// Tapping Off for Show what a setup asks saves it, and nothing else.
    @Test func tappingOffHidesWhatASetupAsks() throws {
        let asks = MoreSettingRow.selection(of: try row(.showWhatASetupAsks), in: model)
        #expect(asks.wrappedValue == SettingOption(true))
        asks.wrappedValue = SettingOption(false)
        #expect(settings[.showWhatASetupAsks] == false)
        #expect(settings[.defaultQuizLength] == .fifteen)
    }

    /// Tapping ∞ on the length control saves only the length.
    @Test func eachControlSavesItsOwnSetting() throws {
        let length = MoreSettingRow.selection(of: try row(.defaultQuizLength), in: model)
        length.wrappedValue = SettingOption(QuizLengthChoice.endless)
        #expect(settings[.defaultQuizLength] == .endless)
        #expect(settings[.appearance] == .system)
    }
}
