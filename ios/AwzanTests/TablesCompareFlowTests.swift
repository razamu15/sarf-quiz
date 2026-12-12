// Opening and closing a comparison, the Compare charts setting, the editor's
// rows, and choosing another verb for the right side.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesCompareFlowTests {
    // MARK: The setting

    @Test func withTheSettingOffThereIsNoButtonAndNoComparison() throws {
        let rig = try TablesRig(comparesCharts: { false })
        let model = rig.model
        try rig.show("كتب")
        #expect(!model.canCompare)
        model.startComparing()
        #expect(model.openComparison == nil)
        #expect(model.comparison == nil)
        #expect(model.chartComparison == nil)
        #expect(model.comparisonPresets.isEmpty)
        #expect(model.comparisonEditorRows == nil)
        model.choose(preset: .voice)
        #expect(model.comparison == nil)
    }

    /// Turning the setting off while comparing takes the comparison away.
    @Test func turningTheSettingOffHidesAnOpenComparison() throws {
        let setting = SettingSwitch()
        let rig = try TablesRig(comparesCharts: { setting.isOn })
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        setting.isOn = false
        #expect(rig.model.comparison == nil)
        #expect(rig.model.chartComparison == nil)
        #expect(!rig.model.canCompare)
    }

    // MARK: Opening and closing

    @Test func compareIsOfferedWhileAChartIsShown() throws {
        let rig = try TablesRig()
        #expect(!rig.model.canCompare)
        try rig.show("كتب")
        #expect(rig.model.canCompare)
        rig.model.viewTable()
        #expect(rig.model.canCompare)
        // حمر has no chart in Form IX.
        try rig.show("حمر", form: .ix)
        #expect(!rig.model.canCompare)
    }

    @Test func compareOpensOnTheSameChartAndHidesItsButton() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        rig.model.startComparing()
        #expect(rig.model.comparison?.delta == ChartDelta())
        #expect(rig.model.comparison?.isEditorOpen == false)
        #expect(!rig.model.canCompare)
        #expect(try rig.compared().isSameChart)
    }

    @Test func closingShowsThePlainTable() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        rig.model.stopComparing()
        #expect(rig.model.comparison == nil)
        #expect(rig.model.isTableOpen)
        guard case .open? = rig.model.chart else { Issue.record("the table is not open"); return }
    }

    /// The pickers change the left chart without closing the comparison.
    @Test func aComparisonOutlastsTheLeftChartChanging() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        rig.model.select(tense: .mudari)
        rig.model.select(form: .ii)
        #expect(rig.model.comparison?.delta == ChartDelta(voice: .majhul))
        #expect(try rig.rightWords() == rig.words("كتب", .ii, rig.shape(.mudari, .majhul, .raf)))
    }

    /// While the verb search is open there is nothing to compare; the comparison
    /// comes back with the verb.
    @Test func searchingHidesTheComparisonUntilAVerbIsBack() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        rig.model.startSearching()
        #expect(rig.model.chartComparison == nil)
        rig.model.cancelSearch()
        #expect(try rig.compared().rightSideName == "majhūl")
    }

    // MARK: The editor's rows

    @Test func everyRowStartsWithSameThenTheOtherValues() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        rig.model.startComparing()
        let rows = try #require(rig.model.comparisonEditorRows)
        #expect(rows.forms.map { $0.value?.form } == [nil, .ii, .iii, .iv, .vi, .viii, .x])
        #expect(rows.tenses.map(\.value) == [nil, .mudari, .amr])
        #expect(rows.voices?.map(\.value) == [nil, .majhul])
        #expect(rows.moods == nil)
        #expect(rows.verbs.map { $0.value?.verb } == [nil, .wazn])
        #expect(rows.forms.first?.isSelected == true)
    }

    @Test func voiceGoesForTheCommandUnlessTheDeltaSetsIt() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(tense: .amr))
        #expect(rig.model.comparisonEditorRows?.voices == nil)
        rig.model.comparison?.setRight(voice: .majhul)
        #expect(rig.model.comparisonEditorRows?.voices?.map(\.value) == [nil, .majhul])
    }

    /// Over a present left, Same is the left's mood; over a past left, nil is the marfūʿ.
    @Test func theIrabRowShowsForAPresentRight() throws {
        let rig = try TablesRig()
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        rig.model.startComparing()
        #expect(rig.model.comparisonEditorRows?.moods?.map(\.value) == [nil, .raf, .jazm])
        rig.model.stopComparing()
        try rig.show("كتب", tense: .madi)
        try rig.compare(ChartDelta(tense: .mudari))
        let moods = try #require(rig.model.comparisonEditorRows?.moods)
        #expect(moods.map(\.value) == [nil, .nasb, .jazm])
        #expect(moods.map(\.named) == [.raf, .nasb, .jazm])
        #expect(moods.first?.isSelected == true)
    }

    @Test func theFormRowOffersTheRightVerbsForms() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        #expect(rig.model.comparisonEditorRows?.forms.map { $0.value?.form } == [nil, .ii, .iv, .v, .viii, .x])
        rig.model.comparison?.setRight(verb: .wazn)
        #expect(rig.model.comparisonEditorRows?.forms.map { $0.value?.form }
                == [nil, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x])
    }

    /// The editor sets Form II and majhūl on top of nothing: two axes at once.
    @Test func theEditorSetsTwoAxes() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        rig.model.startComparing()
        rig.model.comparison?.setRight(form: .ii)
        rig.model.comparison?.setRight(voice: .majhul)
        #expect(try rig.compared().rightSideName == "Form II · majhūl")
        #expect(try rig.rightWords() == rig.words("كتب", .ii, rig.shape(.madi, .majhul)))
        let rows = try #require(rig.model.comparisonEditorRows)
        #expect(rows.forms.first { $0.isSelected }?.value?.form == .ii)
        #expect(rows.voices?.first { $0.isSelected }?.value == .majhul)
        rig.model.comparison?.setRight(form: nil)
        #expect(try rig.compared().rightSideName == "majhūl")
    }

    // MARK: Another verb

    @Test func anotherVerbIsFoundWithTheTablesSearch() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        rig.model.startComparing()
        let comparison = try #require(rig.model.comparison)
        #expect(rig.model.rightVerbListing == nil)
        comparison.startSearchingRightVerb()
        #expect(rig.model.rightVerbListing == rig.model.searchListing(matching: ""))
        comparison.searchRightVerb("مدد")
        let row = try #require(rig.model.rightVerbListing?.rows.first { $0.root.key == "مدد" })
        rig.model.chooseRightVerb(row)
        #expect(comparison.rightVerbQuery == nil)
        #expect(comparison.delta == ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        #expect(try rig.compared().rightSideName == "Form I · مَدَّ")
        let verbs = try #require(rig.model.comparisonEditorRows?.verbs)
        #expect(verbs.map { $0.value?.pastWord } == [nil, "فَعَلَ", "مَدَّ"])
        #expect(verbs.last?.isSelected == true)
    }

    @Test func cancellingTheSearchKeepsTheRightVerb() throws {
        let rig = try TablesRig()
        try rig.show("كتب")
        try rig.compare(ChartDelta(verb: .wazn))
        let comparison = try #require(rig.model.comparison)
        comparison.startSearchingRightVerb()
        comparison.searchRightVerb("نصر")
        comparison.cancelRightVerbSearch()
        #expect(comparison.rightVerbQuery == nil)
        #expect(comparison.delta == ChartDelta(verb: .wazn))
    }
}

/// The Compare charts setting, as a test flips it.
@MainActor
private final class SettingSwitch {
    var isOn = true
}
