// The debug page's model: the developer levers, each changeable, and each verb
// type's backing and recorded read. Nothing here draws anything.

#if DEBUG
import Foundation
import SarfCore
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class MoreDebugModelTests {
    private let storageName = "MoreDebugModelTests-\(UUID().uuidString)"
    private let settings: Settings
    private let model: MoreDebugModel

    init() throws {
        settings = Settings(defaults: try #require(UserDefaults(suiteName: storageName)))
        model = MoreModel(settings: settings, bundle: .main).debug
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    private func lever(_ id: SettingID) throws -> MoreModel.SettingRow {
        try #require(model.leverRows.first { $0.id == id }, "no lever for \(id)")
    }

    // MARK: The levers

    /// Every `dev` setting, in table order, and no student setting.
    @Test func theLeversAreTheDevSettingsInTableOrder() {
        #expect(model.leverRows.map(\.id)
            == [.aiExplain, .detailedStats, .compareCharts, .monetization, .mahmuzVerbs, .lafifVerbs, .doerRowName])
        #expect(model.leverRows.map(\.id) == Settings.entries.filter { $0.audience == .dev }.map(\.id))
        #expect(model.leverRows.map(\.title) == ["AI explanations", "Detailed stats", "Compare charts", "Subscription",
                                                 "Mahmūz verbs", "Lafīf verbs", "Doer row name"])
    }

    /// Off · On on each but the doer row name, which offers Pronoun · Subject; all off as shipped but
    /// Detailed stats and Compare charts, and the doer row name on Pronoun.
    @Test func eachLeverShowsWhatIsSet() throws {
        for row in model.leverRows where row.id != .doerRowName {
            #expect(row.options.map(\.label) == ["Off", "On"], "\(row.id)")
        }
        #expect(try lever(.doerRowName).options.map(\.label) == ["Pronoun", "Subject"])
        #expect(model.leverRows.map(\.selectedOption.label) == ["Off", "On", "On", "Off", "Off", "Off", "Pronoun"])
    }

    /// The doer row name lever saves Subject, and reads it back after a relaunch.
    @Test func theDoerRowNameLeverSavesSubject() throws {
        let subject = try #require(try lever(.doerRowName).options.last)
        model.choose(subject, for: try lever(.doerRowName))
        #expect(settings[.doerRowName] == .subject)
        #expect(try lever(.doerRowName).selectedOption.label == "Subject")
    }

    @Test func turningALeverOnSavesIt() throws {
        let mahmuz = try lever(.mahmuzVerbs)
        model.choose(SettingOption(true), for: mahmuz)
        #expect(settings[.mahmuzVerbs])
        #expect(try lever(.mahmuzVerbs).selectedOption.label == "On")
        #expect(!settings[.lafifVerbs])
    }

    @Test func turningALeverOffSavesIt() throws {
        model.choose(SettingOption(false), for: try lever(.compareCharts))
        #expect(!settings[.compareCharts])
    }

    // MARK: The verb types

    @Test func everyGroupIsListedInItsOrder() {
        #expect(model.verbTypeRows.map(\.group) == VerbTypeGroup.allCases)
        #expect(model.verbTypeRows.map(\.term.english)
            == ["Sound", "Hamzated", "Doubled", "Assimilated", "Hollow", "Defective", "Lafīf"])
    }

    /// Each backing is SarfCore's own: every group on its engine but lafīf, which is unbuilt.
    @Test func eachBackingIsTheServicesOwn() {
        for row in model.verbTypeRows {
            #expect(row.engineBacking == engineBacking(for: row.group), "\(row.group)")
        }
        #expect(model.verbTypeRows.map(\.engineBacking)
            == [.engine, .engine, .engine, .engine, .engine, .engine, .unbuilt])
    }

    /// Sālim's read and muḍāʿaf's calibration read are recorded; nothing is for the rest.
    @Test func eachReadIsAsRecorded() {
        #expect(model.verbTypeRows.map(\.engineReadState)
            == [.read, .notRecorded, .calibrationRead, .notRecorded, .notRecorded, .notRecorded, .notRecorded])
    }
}
#endif
