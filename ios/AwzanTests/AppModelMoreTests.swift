// How the app makes the More tab's model: from its own settings, so what More
// saves is what the rest of the app reads. Nothing here draws anything.

import Foundation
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
        let appearance = try #require(more.settingRows.first { $0.id == .appearance })
        more.choose(SettingOption(Appearance.night), for: appearance)
        #expect(app.settings[.appearance].colorScheme == .dark)
    }
}
