// Each setting's choices and their labels, and reading and writing a setting
// by option without knowing its type. Nothing here draws anything.

import Foundation
import Testing
@testable import Awzan

/// Each test gets its own empty storage, deleted afterwards.
@MainActor
final class SettingOptionsTests {
    private let storageName = "SettingOptionsTests-\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    // MARK: Choices and labels

    /// What a screen offers, in order. The labels are the spec's.
    @Test func theChoicesAndTheirLabelsArePinned() {
        #expect(Appearance.choices == [.system, .paper, .night])
        #expect(Appearance.choices.map(\.choiceLabel) == ["System", "Paper", "Night"])
        #expect(QuizLengthChoice.choices == [.five, .ten, .twenty, .endless])
        #expect(QuizLengthChoice.choices.map(\.choiceLabel) == ["5", "10", "20", "∞"])
        #expect(Bool.choices == [false, true])
        #expect(Bool.choices.map(\.choiceLabel) == ["Off", "On"])
    }

    /// Every value once, each with its own label, and the starting value among them.
    @Test func everySettingOffersEachValueOnceWithItsOwnLabel() {
        let settings = Settings(defaults: defaults)
        for entry in Settings.entries {
            let options = entry.options
            #expect(!options.isEmpty, "\(entry.id)")
            #expect(Set(options.map(\.stored)).count == options.count, "\(entry.id)")
            #expect(Set(options.map(\.label)).count == options.count, "\(entry.id)")
            #expect(options.allSatisfy { !$0.label.isEmpty }, "\(entry.id)")
            #expect(options.contains(entry.currentOption(in: settings)), "\(entry.id)")
        }
    }

    @Test func anOptionIsItsStoredNameAndItsLabel() {
        #expect(SettingOption(Appearance.night) == SettingOption(stored: "night", label: "Night"))
        #expect(SettingOption(QuizLengthChoice.endless) == SettingOption(stored: "endless", label: "∞"))
        #expect(SettingOption(true) == SettingOption(stored: "true", label: "On"))
    }

    // MARK: Reading and writing by option

    @Test func anEntryReadsTheValueItHasNow() {
        let settings = Settings(defaults: defaults)
        let appearance: any SettingEntry = Setting<Appearance>.appearance
        #expect(appearance.currentOption(in: settings) == SettingOption(Appearance.system))

        settings[.appearance] = .night
        #expect(appearance.currentOption(in: settings) == SettingOption(Appearance.night))
    }

    @Test func choosingAnOptionSavesTheValueItNames() {
        let settings = Settings(defaults: defaults)
        let length: any SettingEntry = Setting<QuizLengthChoice>.defaultQuizLength
        length.choose(SettingOption(QuizLengthChoice.endless), in: settings)
        #expect(settings[.defaultQuizLength] == .endless)
        #expect(Settings(defaults: defaults)[.defaultQuizLength] == .endless)
    }

    /// Each of a setting's own options names its value.
    @Test func eachOwnOptionNamesItsValue() {
        let appearance = Setting<Appearance>.appearance
        #expect(Appearance.allCases.map { appearance.value(for: SettingOption($0)) } == [.system, .paper, .night])
        #expect(Setting<Bool>.compareCharts.value(for: SettingOption(false)) == false)
    }

    /// An option that is not the setting's own names no value, even when its
    /// stored name is one: choosing it would stop the app.
    @Test func aForeignOptionNamesNoValue() {
        let appearance = Setting<Appearance>.appearance
        #expect(appearance.value(for: SettingOption(stored: "night", label: "Dark")) == nil)
        #expect(appearance.value(for: SettingOption(stored: "sepia", label: "Sepia")) == nil)
        #expect(appearance.value(for: SettingOption(QuizLengthChoice.five)) == nil)
        #expect(Setting<Bool>.compareCharts.value(for: SettingOption(stored: "true", label: "Yes")) == nil)
    }

    /// Choosing the starting value again leaves nothing saved, as a typed write does.
    @Test func choosingTheStartingValueSavesNothing() {
        let settings = Settings(defaults: defaults)
        let appearance: any SettingEntry = Setting<Appearance>.appearance
        appearance.choose(SettingOption(Appearance.paper), in: settings)
        #expect(defaults.dictionary(forKey: "settings.v1") as? [String: String] == ["appearance": "paper"])

        appearance.choose(SettingOption(Appearance.system), in: settings)
        #expect(defaults.dictionary(forKey: "settings.v1") as? [String: String] == [:])
    }
}
