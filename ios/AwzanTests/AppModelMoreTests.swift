// How the app makes the More tab's models: from its own settings and its own
// history, so what More saves or deletes is what the rest of the app reads.
// Nothing here draws anything.

import Foundation
import SwiftData
import SwiftUI
import Testing
@testable import Awzan

/// Each test gets its own empty settings storage, deleted afterwards.
@MainActor
final class AppModelMoreTests {
    private let storageName = "AppModelMoreTests-\(UUID().uuidString)"
    private let app: AppModel

    init() throws {
        app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))))
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    @Test func theMoreTabSavesToTheAppsSettings() {
        #expect(app.more.settings === app.settings)
    }

    /// Night tapped on More is the scheme RootView applies to every tab.
    @Test func nightChosenOnMoreIsWhatTheAppDraws() throws {
        let more = app.more
        let appearance = try #require(more.settingRows(in: .study).first { $0.id == .appearance })
        more.choose(SettingOption(Appearance.night), for: appearance)
        #expect(app.settings[.appearance].colorScheme == .dark)
    }

    /// An answer a run saves through the app's history service shows on Delete my
    /// history, and Delete removes it from the app's store.
    @Test func theMoreTabDeletesTheAppsHistory() throws {
        let app = try AppModel.load(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))),
                                    historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
        // Stops here, before anything is saved, if the store handed in was not the one opened.
        try #require(app.historyContainer.configurations.map(\.isStoredInMemoryOnly) == [true])
        let session = try app.history.openSession(.custom, plan: HistoryContainer.practicePlan(),
                                                  startedAt: HistoryContainer.answeredAt)
        try app.history.record(try SampleAnswers.parseAnswer(at: HistoryContainer.answeredAt), in: session)

        app.moreHistory.refresh()
        #expect(app.moreHistory.storedHistory == .stored(questionCount: 1))
        app.moreHistory.askToDelete()
        app.moreHistory.confirmDelete()
        #expect(app.moreHistory.storedHistory == .nothingStored)
        let fresh = ModelContext(app.historyContainer)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedSession>()) == 0)
        #expect(try fresh.fetchCount(FetchDescriptor<SavedVerdict>()) == 0)
    }
}
