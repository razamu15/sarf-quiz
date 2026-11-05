// The words and options the More sections write: the labels, a row's segments,
// the Licences subtitle and the version.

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
        #expect(MoreCopy.aboutSection == "About")
    }

    /// Each segment is one option, labelled as the setting labels it.
    @Test func aRowsSegmentsAreItsOptions() throws {
        let appearance = try #require(model.settingRows.first)
        #expect(appearance.segments.map(\.value) == appearance.options)
        #expect(appearance.segments.map(\.english) == ["System", "Paper", "Night"])

        let length = try #require(model.settingRows.last)
        #expect(length.segments.map(\.value) == length.options)
        #expect(length.segments.map(\.english) == ["5", "10", "20", "∞"])
    }

    /// No row offers a segment it switches off ("Soon"), and none has Arabic.
    @Test func noRowHasASegmentSwitchedOff() {
        #expect(!model.settingRows.isEmpty)
        for row in model.settingRows {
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
