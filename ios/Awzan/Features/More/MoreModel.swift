// What the More tab shows: the student's settings, the fonts' licences and the
// app's version.

import Foundation

// CHOICE: a struct with no state, made again each time the More tab draws, not
// an observable class. It becomes one when the tab has state to keep.

/// The settings rows of each section, read from the settings table, and the one way to change
/// them; the licences and the version, read from the app's bundle.
///
///     model.settingRows(in: .study).map(\.title)   →   ["Appearance", "Default quiz length", …]
///     model.choose(night, for: appearanceRow)     // settings[.appearance] is now .night
///     model.version                               →   0.1 (1)
///
/// It holds no state of its own. A row is read from the settings each time the
/// screen draws, so what it shows is always what is saved.
///
/// Used by: AppModel.more (for the More tab), the More screen and its sections.
@MainActor
struct MoreModel {
    let settings: Settings
    /// Nil when the bundle does not record one.
    let version: AppVersion?
    /// Every bundled font family, with the licence that ships beside it.
    let licences = FontLicence.bundled
    /// Where the licence texts are read from.
    private let bundle: Bundle

    #if DEBUG
    /// What the debug section's Seed history row writes through. Nil where there is no history to write to.
    ///
    /// Used by: MoreDebugSection; set by AppModel.more.
    var historySeeding: DebugHistorySeeding?

    /// Forgets the guides and the coverage, for the debug section's Show the guides again row. Nil where
    /// the app has none, as in previews.
    ///
    /// Used by: MoreDebugSection; set by AppModel.more.
    var forgetGuidesAndCoverage: (() -> Void)?
    #endif

    init(settings: Settings, bundle: Bundle) {
        self.settings = settings
        self.bundle = bundle
        version = AppVersion(infoDictionary: bundle.infoDictionary)
    }

    /// One row per setting in `section`, in the order the settings table lists
    /// them. A new setting is a new row here with no change to the screen.
    ///
    /// Used by: the Study and Full table sections, each for its own rows.
    func settingRows(in section: SettingSection) -> [SettingRow] {
        // Show history belongs to the Stats page, so it is listed only while that page is offered.
        SettingRow.rows(in: section, of: settings).filter { row in
            row.id != .showHistory || settings.showsStatsAndHistory
        }
    }

    /// Saves a row's new value. Appearance takes effect at once: RootView reads
    /// it as it draws.
    func choose(_ option: SettingOption, for row: SettingRow) {
        row.entry.choose(option, in: settings)
    }

    // CHOICE: a file that is there but unreadable is shown as an error on the
    // page, neither taken for a missing one nor a reason to stop the app.

    /// The licence as it ships. Nil if the file is missing from the bundle;
    /// throws if it is there but can't be read as text.
    func text(of licence: FontLicence) throws -> String? {
        guard let url = bundle.url(forResource: licence.licenceFile, withExtension: nil) else { return nil }
        return try String(contentsOf: url, encoding: .utf8)
    }
}
