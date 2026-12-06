// The comparison's words: the right side's name, the column headings, the
// sentences that stand in for a missing chart, and the editor's chip labels.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesCompareWordingTests {
    let rig: TablesRig
    var model: TablesModel { rig.model }

    init() throws {
        rig = try TablesRig()
    }

    // MARK: Names

    @Test func oneAxisIsNamedByItsValue() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        let compared = try rig.compared()
        #expect(compared.rightSideName == "majhūl")
        #expect(compared.leftHeading == "maʿrūf")
        #expect(compared.rightHeading == "majhūl")
    }

    @Test func twoAxesAreNamedInPickerOrder() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(form: .ii, voice: .majhul))
        #expect(try rig.compared().rightSideName == "Form II · majhūl")
        #expect(try rig.compared().leftHeading == "Form I · maʿrūf")
    }

    @Test func theSameChartIsNamedSo() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta())
        let compared = try rig.compared()
        #expect(compared.rightSideName == "the same chart")
        #expect(compared.leftHeading == "This chart")
        #expect(compared.rightHeading == "The same chart")
    }

    @Test func anotherVerbIsNamedByItsPastAndForm() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        let compared = try rig.compared()
        #expect(compared.rightSideName == "Form I · مَدَّ")
        #expect(compared.leftHeading == "Form I · كَتَبَ")
    }

    /// A missing right chart is still named for what was asked.
    @Test func aMissingChartIsNamedForWhatWasAsked() throws {
        try rig.show("كتب", form: .iii)
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        #expect(try rig.compared().rightSideName == "Form III · م د د")
    }

    /// The command has no voice, so beside one only the tense is named.
    @Test func aVoiceBesideTheCommandIsNotNamed() throws {
        try rig.show("كتب", tense: .amr)
        try rig.compare(ChartDelta(tense: .madi))
        #expect(try rig.compared().rightSideName == "māḍī")
        #expect(try rig.compared().leftHeading == "amr")
    }

    // MARK: Sentences

    @Test func aMissingRightChartSaysWhyAndWhatToTap() {
        #expect(RightChartGap.formNotRecorded(pastWord: "مَدَّ", form: .iii).sentence
                == "مَدَّ has no Form III. Pick a form for the right side.")
        #expect(RightChartGap.formNotRecorded(pastWord: nil, form: .iii).sentence
                == "This verb has no Form III. Pick a form for the right side.")
        #expect(RightChartGap.moodOutsideThePresent(.jazm).sentence
                == "Only the muḍāriʿ has a majzūm chart. Set Iʿrāb to Same.")
        #expect(RightChartGap.commandHasNoMajhul.sentence == "The amr has no majhūl chart. Set Voice to Same.")
        #expect(RightChartGap.noMajhul(.intransitive(pastWord: "خَرَجَ")).sentence
                == "خَرَجَ is intransitive — it has no majhūl.")
        #expect(RightChartGap.noChart.sentence == "There is no chart for the right side.")
    }

    @Test func theSummaryIsTheReasonWhenAChartIsMissing() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(mood: .jazm))
        #expect(try rig.compared().summary == "Only the muḍāriʿ has a majzūm chart. Set Iʿrāb to Same.")
    }

    // MARK: Chip labels

    @Test func theEditorChipsNameTheirValues() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(tense: .mudari))
        let rows = try #require(model.comparisonEditorRows)
        #expect(rows.verbs.map(\.chipLabel) == [ChipLabel(english: "Same"), ChipLabel(english: "Wazn", arabic: "فَعَلَ")])
        #expect(rows.forms.first?.chipLabel == ChipLabel(english: "Same"))
        #expect(rows.forms.dropFirst().first?.chipLabel == ChipLabel(numeral: "II", arabic: "فَعَّلَ"))
        #expect(rows.tenses.map(\.chipLabel) == [ChipLabel(english: "Same"), ChipLabel(english: "muḍāriʿ", arabic: "مُضَارِع"),
                                                 ChipLabel(english: "amr", arabic: "أَمْر")])
        #expect(rows.moods?.map(\.chipLabel) == ["marfūʿ", "manṣūb", "majzūm"].map { ChipLabel(english: $0) })
    }
}
