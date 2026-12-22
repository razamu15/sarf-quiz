// The words the More sections write, kept apart from the views so they can be
// tested without drawing anything.

import Foundation

extension MoreModel.SettingRow {
    /// The row's options as the segmented control takes them.
    ///
    ///     System · Paper · Night
    ///     5 · 15 · ∞, the ∞ read out as "Endless"
    ///
    /// Used by: the Study and Full table sections.
    var segments: [Segment<SettingOption>] {
        options.map { option in
            Segment(option, english: option.label, spokenName: spokenName(of: option))
        }
    }

    /// What a screen reader says for an option in place of its label; nil reads the label.
    ///
    /// Used by: `segments`.
    private func spokenName(of option: SettingOption) -> String? {
        switch id {
        case .defaultQuizLength: QuizLengthChoice(stored: option.stored)?.spokenLabel
        case .aiExplain, .whyButtons, .wholeWordOnAnswerCard, .detailedStats, .compareCharts, .monetization, .mahmuzVerbs, .lafifVerbs,
             .doerRowName, .appearance, .doerQuestionStyle, .showWhatASetupAsks, .showHistory,
             .fullTablePersonLabels, .fullTableLabelLanguage, .fullTableGenderMark:
            nil
        }
    }

    // CHOICE: a line only where the name alone does not say what the setting does.
    /// The line under a setting's name saying what it does; nil for a setting whose
    /// name says it.
    ///
    ///     Explain buttons   On a missed row, a button that explains the mistake.
    ///
    /// Used by: MoreSettingRow, under the name; MoreWordingTests.
    var note: String? {
        switch id {
        case .whyButtons: "On a missed row, a button that explains the mistake."
        case .wholeWordOnAnswerCard: "Over your mistakes, the word your answer makes beside the right one."
        case .showWhatASetupAsks: "A ? beside Start on Practice that lists what the quiz will ask."
        case .doerQuestionStyle:
            "Auto asks the full pronoun when a card asks three or more things, and gender, person and number when it asks fewer."
        case .aiExplain, .detailedStats, .compareCharts, .monetization, .mahmuzVerbs, .lafifVerbs, .doerRowName,
             .appearance, .defaultQuizLength, .showHistory,
             .fullTablePersonLabels, .fullTableLabelLanguage, .fullTableGenderMark:
            nil
        }
    }
}

extension MoreModel.AppVersion {
    // CHOICE: the build is shown after the version, not left out.

    /// "0.1 (1)": the version, then the build.
    ///
    /// Used by: the Version row.
    var text: String { "\(marketingVersion) (\(buildNumber))" }
}

extension MoreHistoryModel.StoredHistory {
    /// What the Delete my history row says under its title.
    ///
    ///     2,341 questions stored on this device
    ///
    /// Used by: the Your data section.
    var subtitle: String {
        switch self {
        case .nothingStored: MoreCopy.nothingStored
        case .stored(1): "1 question stored on this device"
        case .stored(let questionCount): "\(MoreCopy.figure(questionCount)) questions stored on this device"
        case .countFailed(let reason): "The stored questions could not be counted. \(reason)"
        case .deleteFailed(let reason): "Your history could not be deleted. \(reason)"
        }
    }
}

extension MoreHistoryModel.DeleteConfirmation {
    // CHOICE: one question is "Delete 1 stored question?", not "all 1".

    /// The alert's title: "Delete all 2,341 stored questions?"
    ///
    /// Used by: the Your data section's alert.
    var title: String {
        questionCount == 1 ? "Delete 1 stored question?" : "Delete all \(MoreCopy.figure(questionCount)) stored questions?"
    }
}

/// The sentences and names with nothing of the student's in them.
///
/// Used by: the More screen, its sections and the licences page.
enum MoreCopy {
    static let screenTitle = "More"

    // Section labels are in sentence case: the design never uses spaced capitals.
    static let studySection = "Study"
    static let fullTableSection = "Full table"
    static let aboutSection = "About"

    static let yourDataSection = "Your data"
    static let deleteHistoryRow = "Delete my history"
    static let nothingStored = "Nothing stored yet"
    static let deleteCannotBeUndone = "This cannot be undone."
    static let delete = "Delete"
    static let cancel = "Cancel"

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

    // CHOICE: grouped as English writes it (2,341), whatever the phone's region,
    // because every word around the number is English.

    /// A count of questions as the row and its alert write it: 2,341.
    ///
    /// Used by: the Delete my history row's subtitle and its alert's title.
    static func figure(_ count: Int) -> String {
        count.formatted(.number.locale(Locale(identifier: "en_US")))
    }

    // CHOICE: with no version recorded the row stays and says so, rather than
    // being left out.

    /// What the Version row shows on its right.
    static func versionValue(_ version: MoreModel.AppVersion?) -> String {
        version?.text ?? versionMissing
    }
}
