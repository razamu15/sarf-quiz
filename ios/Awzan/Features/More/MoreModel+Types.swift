// The values the More model hands to its screen.

extension MoreModel {
    /// One setting as a row: what it can be set to, and what it is set to now.
    ///
    ///     Appearance   System · Paper · Night   (System)
    ///
    /// Used by: the Study and Full table sections.
    struct SettingRow: Identifiable {
        let entry: any SettingEntry
        /// In the order the row offers them.
        let options: [SettingOption]
        /// The value saved now, or the setting's initial one.
        let selectedOption: SettingOption

        var id: SettingID { entry.id }
        var title: String { entry.label }

        /// One row per setting in `section`, in the order the settings table
        /// lists them, each showing what is saved now.
        ///
        /// Used by: MoreModel.settingRows(in:), MoreDebugModel.leverRows (the
        /// developer section).
        @MainActor static func rows(in section: SettingSection, of settings: Settings) -> [SettingRow] {
            Settings.entries.filter { $0.section == section }.map { entry in
                SettingRow(entry: entry, options: entry.options, selectedOption: entry.currentOption(in: settings))
            }
        }
    }

    /// A bundled font family and the licence text that ships with it. The SIL
    /// Open Font License asks for the text to go wherever the font goes.
    ///
    ///     Newsreader   Newsreader-OFL.txt   covers Newsreader.ttf, Newsreader-Italic.ttf
    ///
    /// Used by: the About section and the licences page.
    struct FontLicence: Identifiable, Hashable {
        let family: String
        // CHOICE: the whole name, as a test fixture is named, not a bare name
        // with ".txt" assumed.

        /// The whole file name, as it sits in the bundle.
        let licenceFile: String
        /// Every font file the licence covers.
        let fontFiles: [String]

        var id: String { family }

        /// The two families in Resources/Fonts, the Arabic first.
        static let bundled = [
            FontLicence(
                family: "Scheherazade New",
                licenceFile: "ScheherazadeNew-OFL.txt",
                fontFiles: ["ScheherazadeNew-Regular.ttf"]),
            FontLicence(
                family: "Newsreader",
                licenceFile: "Newsreader-OFL.txt",
                fontFiles: ["Newsreader.ttf", "Newsreader-Italic.ttf"]),
        ]
    }

    /// The app's version as its bundle records it.
    ///
    ///     CFBundleShortVersionString "0.1", CFBundleVersion "1"   →   0.1 (1)
    ///
    /// Used by: the Version row.
    struct AppVersion: Equatable {
        /// The version a store page shows: "0.1".
        let marketingVersion: String
        /// Which build of that version: "1".
        let buildNumber: String
    }
}

extension MoreModel.AppVersion {
    /// Nil unless the bundle records both.
    init?(infoDictionary: [String: Any]?) {
        guard let marketingVersion = infoDictionary?["CFBundleShortVersionString"] as? String,
              let buildNumber = infoDictionary?["CFBundleVersion"] as? String
        else { return nil }
        self.init(marketingVersion: marketingVersion, buildNumber: buildNumber)
    }
}
