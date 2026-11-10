// The words the More sections write, kept apart from the views so they can be
// tested without drawing anything.

extension MoreModel.SettingRow {
    /// The row's options as the segmented control takes them.
    ///
    ///     System · Paper · Night
    ///
    /// Used by: the Study section.
    var segments: [Segment<SettingOption>] {
        options.map { Segment($0, english: $0.label) }
    }
}

extension MoreModel.AppVersion {
    // CHOICE: the build is shown after the version, not left out.

    /// "0.1 (1)": the version, then the build.
    ///
    /// Used by: the Version row.
    var text: String { "\(marketingVersion) (\(buildNumber))" }
}

/// The sentences and names with nothing of the student's in them.
///
/// Used by: the More screen, its sections and the licences page.
enum MoreCopy {
    static let screenTitle = "More"

    // Section labels are in sentence case: the design never uses spaced capitals.
    static let studySection = "Study"
    static let aboutSection = "About"

    static let licencesRow = "Licences"
    static let versionRow = "Version"
    static let versionMissing = "Not recorded in this build"
    static let licenceMissing = "The licence text is missing from this build."

    /// What the licences page says for a file that is there but can't be read,
    /// with the reason, so the file can be named from a screenshot.
    ///
    /// Used by: the licences page's LicenceText, and MoreWordingTests.
    static func licenceUnreadable(_ error: Error) -> String {
        "The licence text in this build could not be read. \(error.localizedDescription)"
    }

    /// What the Licences row says under its title.
    ///
    ///     Scheherazade New · Newsreader
    static func licencesSubtitle(_ licences: [MoreModel.FontLicence]) -> String {
        licences.map(\.family).joined(separator: " · ")
    }

    // CHOICE: with no version recorded the row stays and says so, rather than
    // being left out.

    /// What the Version row shows on its right.
    static func versionValue(_ version: MoreModel.AppVersion?) -> String {
        version?.text ?? versionMissing
    }
}
