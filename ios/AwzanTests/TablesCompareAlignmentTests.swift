// Two charts lined up by pronoun: rows a chart lacks, the count of rows that
// differ, the differing-rows filter, and the letters each row marks.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesCompareAlignmentTests {
    let rig: TablesRig
    var model: TablesModel { rig.model }

    init() throws {
        rig = try TablesRig()
    }

    /// The māḍī's 14 rows beside the amr's 6: the 8 the amr lacks have no right word.
    @Test func fourteenRowsBesideSix() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(tense: .amr))
        let compared = try rig.compared()
        let rows = try #require(compared.alignment?.rows)
        #expect(rows.map(\.slot) == PronounSlot.allCases)
        #expect(rows.filter { $0.right == nil }.map(\.slot) == [.p3ms, .p3md, .p3mp, .p3fs, .p3fd, .p3fp, .p1s, .p1p])
        #expect(rows.filter { $0.left == nil }.isEmpty)
        #expect(rows.filter(\.differs).count == rows.count)
        #expect(try rig.compared().summary == "14 of 14 rows differ")
    }

    /// The amr on the left: the rows only the right has come in chart order too.
    @Test func sixRowsBesideFourteen() throws {
        try rig.show("كتب", tense: .amr)
        try rig.compare(ChartDelta(tense: .mudari))
        let compared = try rig.compared()
        let rows = try #require(compared.alignment?.rows)
        #expect(rows.count == 14)
        #expect(rows.filter { $0.left == nil }.count == 8)
    }

    /// Manṣūb beside majzūm: only the five rows that end in a vowel differ.
    @Test func mansubBesideMajzumDiffersInFiveRows() throws {
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        try rig.compare(ChartDelta(mood: .jazm))
        let compared = try rig.compared()
        let alignment = try #require(compared.alignment)
        #expect(alignment.rows.filter(\.differs).map(\.slot) == [.p3ms, .p3fs, .p2ms, .p1s, .p1p])
        #expect(compared.summary == "5 of 14 rows differ")
    }

    @Test func theDifferingRowsFilterKeepsOnlyThose() throws {
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        try rig.compare(ChartDelta(mood: .jazm))
        let compared = try rig.compared()
        #expect(compared.shownRows(differingOnly: false).count == 14)
        let shown = compared.shownRows(differingOnly: true)
        #expect(shown.count == 5)
        #expect(shown.filter(\.differs).count == shown.count)
    }

    @Test func theFilterLeavesNothingForIdenticalChartsOrAMissingOne() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta())
        #expect(try rig.compared().shownRows(differingOnly: true).isEmpty)
        model.comparison?.replaceDelta(ChartDelta(mood: .jazm))
        #expect(try rig.compared().shownRows(differingOnly: false).isEmpty)
    }

    @Test func theCountIsSingularForOneRow() {
        let alignment = ChartAlignment(left: [.p3ms: "كَتَبَ", .p3fs: "كَتَبَتْ"], right: [.p3ms: "كُتِبَ", .p3fs: "كَتَبَتْ"])
        let axes = ChartAxes(verb: .wazn, form: .i, tense: .madi, voice: .malum, mood: nil)
        let compared = ChartComparison(left: axes, right: axes, leftPastWord: nil, rightPastWord: nil,
                                       outcome: .charts(alignment))
        #expect(compared.summary == "1 of 2 rows differs")
    }

    // MARK: A row as the table draws it

    @Test func aRowMarksTheDifferingLettersOnEachSide() throws {
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        try rig.compare(ChartDelta(mood: .jazm))
        let compared = try rig.compared()
        let he = try #require(compared.alignment?.rows.first { $0.slot == .p3ms })
        let row = he.comparisonRow
        #expect(row.pronoun == "هُوَ" && row.pronounHint == "he")
        #expect(row.left == ComparedWord(clusters: ["يَ", "كْ", "تُ", "بَ"], differingClusters: 3..<4))
        #expect(row.right == ComparedWord(clusters: ["يَ", "كْ", "تُ", "بْ"], differingClusters: 3..<4))
        #expect(row.differs)
    }

    @Test func aRowThatIsTheSameMarksNothing() throws {
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        try rig.compare(ChartDelta(mood: .jazm))
        let compared = try rig.compared()
        let they = try #require(compared.alignment?.rows.first { $0.slot == .p3mp })
        #expect(they.comparisonRow.left?.differingClusters == nil)
        #expect(they.comparisonRow.right?.differingClusters == nil)
        #expect(!they.comparisonRow.differs)
    }

    /// A word only one side has is drawn unmarked; the other side has no word.
    @Test func aRowWithOneWordHasNothingOnTheOtherSide() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(tense: .amr))
        let compared = try rig.compared()
        let he = try #require(compared.alignment?.rows.first { $0.slot == .p3ms }).comparisonRow
        #expect(he.right == nil)
        #expect(he.left?.differingClusters == nil)
        #expect(he.differs)
    }

    /// كَتَبَ beside كَتَبَتْ: the left has nothing to mark, the right its تْ.
    @Test func addedLettersMarkOnlyTheLongerWord() {
        let row = AlignedChartRow(slot: .p3fs, left: "كَتَبَ", right: "كَتَبَتْ").comparisonRow
        #expect(row.left?.differingClusters == 3..<3)
        #expect(row.right?.differingClusters == 3..<4)
        #expect(row.differs)
    }
}
