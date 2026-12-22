// The settings: what they start as, what is saved, and what the content gate
// makes of them. Nothing here draws anything.

import Foundation
import SarfCore
import SarfQuiz
import Synchronization
import Testing
@testable import Awzan

/// Each test gets its own empty storage, deleted afterwards.
@MainActor
final class SettingsTests {
    private let storageName = "SettingsTests-\(UUID().uuidString)"
    private let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: storageName))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    /// What is on disk: the saved values by name.
    private func onDisk() -> [String: String]? {
        defaults.dictionary(forKey: "settings.v1") as? [String: String]
    }

    // MARK: Names

    /// Names and choices are written to storage, so each is pinned as a literal.
    @Test func storedNamesArePinned() {
        #expect(SettingID.allCases.map(\.rawValue) == [
            "aiExplain", "detailedStats", "compareCharts", "monetization",
            "mahmuzVerbs", "lafifVerbs", "doerRowName", "appearance", "defaultQuizLength", "doerQuestionStyle",
            "showWhatASetupAsks", "showHistory", "whyButtons", "wholeWordOnAnswerCard", "fullTablePersonLabels",
            "fullTableLabelLanguage", "fullTableGenderMark",
        ])
        #expect(Appearance.allCases.map(\.rawValue) == ["system", "paper", "night"])
        #expect(QuizLengthChoice.allCases.map(\.rawValue) == ["five", "fifteen", "endless"])
        #expect(DoerRowName.allCases.map(\.rawValue) == ["pronoun", "subject"])
    }

    @Test func everySettingIsListedOnce() {
        #expect(Settings.entries.map(\.id.rawValue).sorted() == SettingID.allCases.map(\.rawValue).sorted())
        #expect(Settings.entries.allSatisfy { !$0.label.isEmpty })
    }

    /// Settings lists the `user` ones and nothing else, the Full table ones last.
    @Test func tenAreForUsersTheRestAreLevers() {
        #expect(Settings.entries.filter { $0.audience == .user }.map(\.id) == [
            .appearance, .defaultQuizLength, .doerQuestionStyle, .showWhatASetupAsks, .showHistory, .whyButtons,
            .wholeWordOnAnswerCard,
            .fullTablePersonLabels, .fullTableLabelLanguage, .fullTableGenderMark,
        ])
        #expect(Settings.entries.filter { $0.audience == .dev }.map(\.id) == [
            .aiExplain, .detailedStats, .compareCharts, .monetization, .mahmuzVerbs, .lafifVerbs, .doerRowName,
        ])
    }

    // MARK: Starting values

    /// Written out here, not read from the table, so a wrong row shows.
    @Test func eachSettingStartsAsShipped() {
        let settings = Settings(defaults: defaults)
        #expect(settings[.aiExplain] == false)
        #expect(settings[.detailedStats] == true)
        #expect(settings[.compareCharts] == true)
        #expect(settings[.monetization] == false)
        #expect(settings[.mahmuzVerbs] == false)
        #expect(settings[.lafifVerbs] == false)
        #expect(settings[.doerRowName] == .pronoun)
        #expect(settings[.appearance] == .system)
        #expect(settings[.defaultQuizLength] == .fifteen)
        #expect(settings[.doerQuestionStyle] == .decidedBySetup)
        #expect(settings[.showWhatASetupAsks] == true)
        #expect(settings[.whyButtons] == true)
        #expect(settings[.wholeWordOnAnswerCard] == true)
        #expect(settings[.fullTablePersonLabels] == .right)
        #expect(settings[.fullTableLabelLanguage] == .arabicOverEnglish)
        #expect(settings[.fullTableGenderMark] == .text)
    }

    /// The setting is labelled as More shows it, starts on, and offers Off then On.
    @Test func showWhatASetupAsksIsAnOffOnRow() {
        let setting = Setting<Bool>.showWhatASetupAsks
        #expect(setting.label == "Show what a setup asks")
        #expect(setting.audience == .user)
        #expect(setting.options.map(\.label) == ["Off", "On"])
    }

    /// Explain buttons is a Study row that offers Off then On, and starts on.
    @Test func whyButtonsIsAnOffOnStudyRow() {
        let setting = Setting<Bool>.whyButtons
        #expect(setting.label == "Explain buttons")
        #expect(setting.audience == .user)
        #expect(setting.section == .study)
        #expect(setting.options.map(\.label) == ["Off", "On"])
    }

    /// Turned off, it is saved under its name and read back after a relaunch; turned
    /// on again, its initial, nothing is saved.
    @Test func whyButtonsOffSurvivesARelaunch() {
        let first = Settings(defaults: defaults)
        first[.whyButtons] = false
        #expect(onDisk() == ["whyButtons": "false"])
        #expect(Settings(defaults: defaults)[.whyButtons] == false)
        first[.whyButtons] = true
        #expect(onDisk() == [:])
    }

    @Test func quizLengthsCountQuestions() {
        #expect(QuizLengthChoice.five.questionCount == 5)
        #expect(QuizLengthChoice.fifteen.questionCount == 15)
        #expect(QuizLengthChoice.endless.questionCount == nil)
    }

    /// 10 and 20 were choices once. A saved one reads as the default, 15, and stays
    /// saved as it was until the student picks a length; any other setting saved
    /// meanwhile keeps it too.
    @Test(arguments: ["ten", "twenty"])
    func aSavedLengthThatIsNoLongerAChoiceReadsAsTheDefault(stored: String) {
        defaults.set(["defaultQuizLength": stored], forKey: "settings.v1")
        let settings = Settings(defaults: defaults)
        #expect(settings[.defaultQuizLength] == .fifteen)
        #expect(Setting<QuizLengthChoice>.defaultQuizLength.currentOption(in: settings)
            == SettingOption(QuizLengthChoice.fifteen))
        #expect(onDisk() == ["defaultQuizLength": stored])

        settings[.appearance] = .night
        #expect(onDisk() == ["defaultQuizLength": stored, "appearance": "night"])
        #expect(Settings(defaults: defaults)[.defaultQuizLength] == .fifteen)

        settings[.defaultQuizLength] = .five
        #expect(onDisk() == ["defaultQuizLength": "five", "appearance": "night"])
    }

    // MARK: Saving

    @Test func aChangeSurvivesARelaunch() {
        let first = Settings(defaults: defaults)
        first[.compareCharts] = false
        first[.appearance] = .night
        first[.defaultQuizLength] = .endless

        let second = Settings(defaults: defaults)
        #expect(second[.compareCharts] == false)
        #expect(second[.appearance] == .night)
        #expect(second[.defaultQuizLength] == .endless)
        #expect(second[.mahmuzVerbs] == false)
    }

    @Test func everyChoiceCanBeWrittenAndReadBack() {
        for value in [true, false] { #expect(Bool(stored: value.stored) == value) }
        for value in Appearance.allCases { #expect(Appearance(stored: value.stored) == value) }
        for value in QuizLengthChoice.allCases { #expect(QuizLengthChoice(stored: value.stored) == value) }
    }

    /// Setting a value back to what it started as leaves nothing saved.
    @Test func onlyDifferencesAreSaved() {
        let settings = Settings(defaults: defaults)
        #expect(onDisk() == nil)

        settings[.appearance] = .night
        #expect(onDisk() == ["appearance": "night"])

        settings[.appearance] = .system
        #expect(onDisk() == [:])
    }

    /// `practiceFlow` was a setting once. Its saved value must not come back.
    @Test func aNameThatIsNoLongerASettingIsDropped() {
        defaults.set(["practiceFlow": "wizard", "appearance": "night"], forKey: "settings.v1")
        let settings = Settings(defaults: defaults)
        #expect(settings[.appearance] == .night)

        settings[.defaultQuizLength] = .five
        #expect(onDisk() == ["appearance": "night", "defaultQuizLength": "five"])
    }

    @Test func aSavedValueThatIsNotAnOptionReadsAsUnset() {
        defaults.set(["appearance": "sepia", "compareCharts": "maybe"], forKey: "settings.v1")
        let settings = Settings(defaults: defaults)
        #expect(settings[.appearance] == .system)
        #expect(settings[.compareCharts] == true)
    }

    // MARK: Watching

    /// A screen that reads a setting is redrawn when it changes.
    @Test func aChangeIsSeenByWhoeverReadIt() {
        let settings = Settings(defaults: defaults)
        let changed = Mutex(false)
        withObservationTracking {
            _ = settings[.appearance]
        } onChange: {
            changed.withLock { $0 = true }
        }
        settings[.appearance] = .night
        #expect(changed.withLock { $0 })
    }

    // MARK: The content gate

    @Test func theGateStartsClosed() {
        let settings = Settings(defaults: defaults)
        #expect(ContentGate(from: settings) == ContentGate(mahmuz: false, lafif: false))
    }

    /// Each flag opens its own group and not the other.
    @Test func eachFlagOpensItsOwnGroup() {
        let settings = Settings(defaults: defaults)
        settings[.mahmuzVerbs] = true
        #expect(ContentGate(from: settings) == ContentGate(mahmuz: true, lafif: false))

        settings[.mahmuzVerbs] = false
        settings[.lafifVerbs] = true
        #expect(ContentGate(from: settings) == ContentGate(mahmuz: false, lafif: true))
    }
}
