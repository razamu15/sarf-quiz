// The comparison's delta: how it is normalised against the left chart, how the
// right chart is built from it, why one is missing, and what happens to it when
// the left chart changes.

import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesCompareDeltaTests {
    let rig: TablesRig
    var model: TablesModel { rig.model }

    init() throws {
        rig = try TablesRig()
    }

    // MARK: Normalising

    @Test func anEmptyDeltaIsTheSameChartAndSaysSo() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta())
        let compared = try rig.compared()
        #expect(compared.isSameChart)
        #expect(compared.alignment?.isIdentical == true)
        #expect(compared.summary == "These two charts are identical")
    }

    @Test func anAxisThatRepeatsTheLeftIsDropped() throws {
        try rig.show("كتب")
        let base = try rig.shownSpec()
        let root = try rig.root("كتب")
        let restated = ChartDelta(verb: .lexicon(root), form: .i, tense: .madi, voice: .majhul, mood: nil)
        #expect(restated.normalised(against: base) == ChartDelta(voice: .majhul))
    }

    @Test func aDeltaThatOnlyRestatesTheLeftIsReportedIdentical() throws {
        try rig.show("كتب", tense: .mudari, mood: .nasb)
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("كتب")), form: .i, tense: .mudari, voice: .malum, mood: .nasb))
        let compared = try rig.compared()
        #expect(compared.isSameChart)
        #expect(compared.alignment?.isIdentical == true)
    }

    /// The command's chart is maʿrūf, so maʿrūf over it changes nothing.
    @Test func maarufOverTheCommandIsTheSameChart() throws {
        try rig.show("كتب", tense: .amr)
        try rig.compare(ChartDelta(voice: .malum))
        #expect(try rig.compared().isSameChart)
    }

    // MARK: The right side's axes

    @Test func aCarriedOverVoiceTheCommandLacksIsLeftOut() throws {
        try rig.show("كتب", tense: .madi, voice: .majhul)
        try rig.compare(ChartDelta(tense: .amr))
        let compared = try rig.compared()
        #expect(compared.right.voice == nil)
        #expect(try rig.rightWords() == rig.words("كتب", .i, rig.shape(.amr, .malum)))
    }

    /// The marfūʿ is the chart chosen when the right becomes the present.
    @Test func aRightSideThatBecomesThePresentIsTheMarfu() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(tense: .mudari))
        #expect(try rig.compared().right.mood == .raf)
        #expect(try rig.rightWords() == rig.words("كتب", .i, rig.shape(.mudari, .malum, .raf)))
    }

    @Test func aPresentLeftLendsItsMoodToAPresentRight() throws {
        try rig.show("كتب", tense: .mudari, mood: .jazm)
        try rig.compare(ChartDelta(voice: .majhul))
        #expect(try rig.rightWords() == rig.words("كتب", .i, rig.shape(.mudari, .majhul, .jazm)))
    }

    @Test func aMoodSetOutsideThePresentHasNoChart() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(mood: .jazm))
        #expect(try rig.compared().outcome == .noRightChart(.moodOutsideThePresent(.jazm)))
    }

    @Test func majhulSetOnTheCommandHasNoChart() throws {
        try rig.show("كتب", tense: .amr)
        try rig.compare(ChartDelta(voice: .majhul))
        #expect(try rig.compared().outcome == .noRightChart(.commandHasNoMajhul))
    }

    @Test func aVerbWithNoPassiveHasNoMajhulChart() throws {
        try rig.show("خرج")
        try rig.compare(ChartDelta(voice: .majhul))
        #expect(try rig.compared().outcome == .noRightChart(.noMajhul(.intransitive(pastWord: "خَرَجَ"))))
    }

    // MARK: Two axes, and another verb

    @Test func formIMajhulBesideFormIIMaruf() throws {
        try rig.show("كتب", tense: .madi, voice: .majhul)
        try rig.compare(ChartDelta(form: .ii, voice: .malum))
        #expect(try rig.rightWords() == rig.words("كتب", .ii, rig.shape(.madi, .malum)))
        let compared = try rig.compared()
        #expect(compared.leftHeading == "Form I · majhūl")
        #expect(compared.rightSideName == "Form II · maʿrūf")
    }

    @Test func anotherVerbInTheSameChart() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        #expect(try rig.rightWords() == rig.words("مدد", .i, rig.shape(.madi, .malum)))
        #expect(try rig.compared().rightSideName == "Form I · مَدَّ")
    }

    /// The other verb keeps the left's form only if it has it; otherwise the
    /// right chart waits for a form.
    @Test func anotherVerbWithoutTheLeftsFormWaitsForOne() throws {
        try rig.show("كتب", form: .iii)
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        #expect(try rig.compared().outcome == .noRightChart(.formNotRecorded(pastWord: "مَدَّ", form: .iii)))
        model.comparison?.setRight(form: .ii)
        #expect(try rig.rightWords() == rig.words("مدد", .ii, rig.shape(.madi, .malum)))
    }

    // MARK: The left chart changes

    @Test func changingTheLeftChangesBothSides() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        model.select(form: .ii)
        let compared = try rig.compared()
        let rows = try #require(compared.alignment?.rows)
        let leftWords = Dictionary(uniqueKeysWithValues: rows.compactMap { r in r.left.map { (r.slot, $0) } })
        #expect(try leftWords == rig.words("كتب", .ii, rig.shape(.madi, .malum)))
        #expect(try rig.rightWords() == rig.words("كتب", .ii, rig.shape(.madi, .majhul)))
    }

    /// A majzūm kept over a māḍī left says why there is no chart, and comes back
    /// with the present.
    @Test func aMoodKeptOverAPastLeftSaysWhy() throws {
        try rig.show("كتب", tense: .mudari)
        try rig.compare(ChartDelta(mood: .jazm))
        model.select(tense: .madi)
        #expect(model.comparison?.delta == ChartDelta(mood: .jazm))
        #expect(try rig.compared().outcome == .noRightChart(.moodOutsideThePresent(.jazm)))
        model.select(tense: .mudari)
        #expect(try rig.rightWords() == rig.words("كتب", .i, rig.shape(.mudari, .malum, .jazm)))
    }

    @Test func aFormKeptOverAVerbWithoutItSaysWhy() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(form: .ii))
        model.startSearching()
        model.search("نصر")
        model.choose(try #require(model.results.first { $0.root.key == "نصر" }))
        #expect(try rig.compared().outcome == .noRightChart(.formNotRecorded(pastWord: "نَصَرَ", form: .ii)))
    }

    @Test func majhulKeptOverACommandLeftSaysWhy() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(voice: .majhul))
        model.select(tense: .amr)
        #expect(try rig.compared().outcome == .noRightChart(.commandHasNoMajhul))
    }

    @Test func theOtherVerbBecomingTheLeftIsTheSameChart() throws {
        try rig.show("كتب")
        try rig.compare(ChartDelta(verb: .lexicon(try rig.root("مدد"))))
        model.startSearching()
        model.choose(try #require(model.results.first { $0.root.key == "مدد" }))
        let compared = try rig.compared()
        #expect(compared.isSameChart)
        #expect(compared.rightSideName == "the same chart")
    }

    /// No case shows the left chart twice while the name claims a difference.
    @Test func aNamedDifferenceIsNeverTheLeftChartAgain() throws {
        let deltas = [ChartDelta(mood: .jazm), ChartDelta(voice: .majhul), ChartDelta(form: .ii), ChartDelta(tense: .amr)]
        for tense in Tense.allCases {
            for delta in deltas {
                try rig.show("نصر", tense: tense)
                try rig.compare(delta)
                let compared = try rig.compared()
                if case .charts(let alignment) = compared.outcome, !compared.isSameChart {
                    #expect(!alignment.isIdentical, "\(tense) \(delta)")
                }
                model.stopComparing()
            }
        }
    }
}
