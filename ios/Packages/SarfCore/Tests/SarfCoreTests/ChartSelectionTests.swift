// Which stems and which endings each of the nine charts reads.

import Testing
@testable import SarfCore

@Suite("Chart selection")
struct ChartSelectionTests {
    /// Written out chart by chart, in the order of `ChartShape.all`.
    private let expected: [(tense: Tense, voice: Voice, mood: Mood?, stems: StemChart, endings: EndingSet)] = [
        (.madi,   .malum,  nil,    .madiMalum,    .madi),
        (.madi,   .majhul, nil,    .madiMajhul,   .madi),
        (.mudari, .malum,  .raf,   .mudariMalum,  .mudariRaf),
        (.mudari, .malum,  .nasb,  .mudariMalum,  .mudariNasb),
        (.mudari, .malum,  .jazm,  .mudariMalum,  .mudariJazm),
        (.mudari, .majhul, .raf,   .mudariMajhul, .mudariRaf),
        (.mudari, .majhul, .nasb,  .mudariMajhul, .mudariNasb),
        (.mudari, .majhul, .jazm,  .mudariMajhul, .mudariJazm),
        (.amr,    .malum,  nil,    .mudariMalum,  .mudariJazm),
    ]

    @Test func everyChartReadsItsStemsAndEndings() throws {
        #expect(expected.count == ChartShape.all.count)
        for row in expected {
            let shape = try #require(ChartShape(tense: row.tense, voice: row.voice, mood: row.mood))
            #expect(shape.stemChart == row.stems, "\(shape)")
            #expect(shape.endingSet == row.endings, "\(shape)")
        }
    }

    /// The mood moves the endings and never the stem.
    @Test func theThreeMoodsShareOneStem() {
        let moods = ChartShape.all.filter { $0.tense == .mudari && $0.voice == .malum }
        #expect(moods.count == 3)
        #expect(Set(moods.map(\.stemChart)) == [.mudariMalum])
        #expect(Set(moods.map(\.endingSet)).count == 3)
    }

    /// The command is the majzūm without its prefix, so it reads the majzūm's
    /// stems and endings.
    @Test func theCommandReadsTheMajzum() {
        let amr = ChartShape.all.first { $0.tense == .amr }!
        let majzum = ChartShape.all.first { $0.tense == .mudari && $0.voice == .malum && $0.mood == .jazm }!
        #expect(amr.stemChart == majzum.stemChart)
        #expect(amr.endingSet == majzum.endingSet)
    }
}
