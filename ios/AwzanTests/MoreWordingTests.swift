// The words and options the More sections write: the labels, a row's segments,
// the Licences subtitle, the version, and Delete my history's row and question.

import Foundation
import Testing
@testable import Awzan

@MainActor
final class MoreWordingTests {
    private let storageName = "MoreWordingTests-\(UUID().uuidString)"
    private let model: MoreModel

    init() throws {
        model = MoreModel(settings: Settings(defaults: try #require(UserDefaults(suiteName: storageName))), bundle: .main)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: storageName)
    }

    @Test func theNamesOnTheScreen() {
        #expect(MoreCopy.screenTitle == "More")
        #expect(MoreCopy.licencesRow == "Licences")
        #expect(MoreCopy.versionRow == "Version")
    }

    /// Sentence case, never spaced capitals.
    @Test func theSectionLabelsAreInSentenceCase() {
        #expect(MoreCopy.studySection == "Study")
        #expect(MoreCopy.fullTableSection == "Full table")
        #expect(MoreCopy.yourDataSection == "Your data")
        #expect(MoreCopy.aboutSection == "About")
    }

    /// Four settings have a line under their name: the others' names say what they do.
    @Test func onlyFourSettingsHaveALineUnderTheirName() {
        let rows = SettingSection.allCases.flatMap { MoreModel.SettingRow.rows(in: $0, of: model.settings) }
        #expect(rows.first { $0.id == .whyButtons }?.note == "On a missed row, a button that explains the mistake.")
        #expect(rows.first { $0.id == .wholeWordOnAnswerCard }?.note
                == "Over your mistakes, the word your answer makes beside the right one.")
        #expect(rows.first { $0.id == .showWhatASetupAsks }?.note == "A ? beside Start on Practice that lists what the quiz will ask.")
        #expect(rows.first { $0.id == .doerQuestionStyle }?.note
                == "Auto asks the full pronoun when a card asks three or more things, and gender, person and number when it asks fewer.")
        #expect(rows.filter { $0.note != nil }.map(\.id) == [.doerQuestionStyle, .showWhatASetupAsks, .whyButtons,
                                                              .wholeWordOnAnswerCard])
    }

    // MARK: Delete my history

    @Test func theDeleteRowSaysWhatIsStored() {
        #expect(MoreCopy.deleteHistoryRow == "Delete my history")
        #expect(MoreHistoryModel.StoredHistory.nothingStored.subtitle == "Nothing stored yet")
        #expect(MoreHistoryModel.StoredHistory.stored(questionCount: 1).subtitle == "1 question stored on this device")
        #expect(MoreHistoryModel.StoredHistory.stored(questionCount: 2341).subtitle
            == "2,341 questions stored on this device")
    }

    /// A failure says so, with the reason, and never reads as nothing stored.
    @Test func aFailedCountOrDeleteSaysWhy() {
        #expect(MoreHistoryModel.StoredHistory.countFailed(reason: "The disk is full.").subtitle
            == "The stored questions could not be counted. The disk is full.")
        #expect(MoreHistoryModel.StoredHistory.deleteFailed(reason: "The disk is full.").subtitle
            == "Your history could not be deleted. The disk is full.")
    }

    /// The spec's own example, and one answer.
    @Test func theQuestionGivesTheCount() {
        #expect(MoreHistoryModel.DeleteConfirmation(questionCount: 2341).title == "Delete all 2,341 stored questions?")
        #expect(MoreHistoryModel.DeleteConfirmation(questionCount: 1).title == "Delete 1 stored question?")
        #expect(MoreCopy.deleteCannotBeUndone == "This cannot be undone.")
        #expect(MoreCopy.delete == "Delete")
        #expect(MoreCopy.cancel == "Cancel")
    }

    /// Grouped with a comma, whatever the phone's region.
    @Test func aCountIsGroupedAsEnglishWritesIt() {
        #expect(MoreCopy.figure(5) == "5")
        #expect(MoreCopy.figure(2341) == "2,341")
        #expect(MoreCopy.figure(1_200_000) == "1,200,000")
    }

    /// Each segment is one option, labelled as the setting labels it.
    @Test func aRowsSegmentsAreItsOptions() throws {
        let appearance = try #require(model.settingRows(in: .study).first)
        #expect(appearance.segments.map(\.value) == appearance.options)
        #expect(appearance.segments.map(\.english) == ["System", "Paper", "Night"])

        let length = try #require(model.settingRows(in: .study).first { $0.id == .defaultQuizLength })
        #expect(length.segments.map(\.value) == length.options)
        #expect(length.segments.map(\.english) == ["5", "15", "∞"])
    }

    /// The quiz length's ∞ is read out as "Endless"; every other segment reads as drawn.
    @Test func theEndlessLengthIsReadOutAsEndless() throws {
        let length = try #require(model.settingRows(in: .study).first { $0.id == .defaultQuizLength })
        #expect(length.segments.map(\.spokenName) == [nil, nil, "Endless"])
        let others = [SettingSection.study, .fullTable].flatMap { model.settingRows(in: $0) }.filter { $0.id != .defaultQuizLength }
        for row in others {
            #expect(row.segments.allSatisfy { $0.spokenName == nil }, "\(row.id)")
        }
    }

    /// No row offers a segment it switches off ("Soon"), and none has Arabic.
    @Test func noRowHasASegmentSwitchedOff() {
        let rows = [SettingSection.study, .fullTable].flatMap { model.settingRows(in: $0) }
        #expect(!rows.isEmpty)
        for row in rows {
            #expect(row.segments.allSatisfy { $0.isEnabled }, "\(row.id)")
            #expect(row.segments.allSatisfy { $0.arabic == nil }, "\(row.id)")
        }
    }

    @Test func theLicencesRowNamesBothFamilies() {
        #expect(MoreCopy.licencesSubtitle(model.licences) == "Scheherazade New · Newsreader")
    }

    @Test func theVersionIsTheNumberThenTheBuild() {
        let version = MoreModel.AppVersion(marketingVersion: "0.1", buildNumber: "7")
        #expect(version.text == "0.1 (7)")
        #expect(MoreCopy.versionValue(version) == "0.1 (7)")
    }

    /// A missing version says so; it is never shown as a number.
    @Test func aMissingVersionSaysSo() {
        #expect(MoreCopy.versionValue(nil) == "Not recorded in this build")
    }

    @Test func aMissingLicenceSaysSo() {
        #expect(MoreCopy.licenceMissing == "The licence text is missing from this build.")
    }

    /// An unreadable one says so too, with the reason, and is not called missing.
    @Test func anUnreadableLicenceSaysWhy() {
        let error = CocoaError(.fileReadInapplicableStringEncoding)
        #expect(MoreCopy.licenceUnreadable(error)
            == "The licence text in this build could not be read. \(error.localizedDescription)")
    }
}
