// A chart named in words: the Full table peek's label, and Tables' line reading the same.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct ChartWordingTests {
    /// The chart in words: the past names its voice, the present its voice and mood, the command neither.
    @Test(arguments: [
        (VerbForm.i, ChartShape(tense: .madi, voice: .malum, mood: nil), "Form I · māḍī · maʿrūf"),
        (VerbForm.i, ChartShape(tense: .madi, voice: .majhul, mood: nil), "Form I · māḍī · majhūl"),
        (VerbForm.i, ChartShape(tense: .mudari, voice: .majhul, mood: .nasb), "Form I · muḍāriʿ · majhūl · manṣūb"),
        (VerbForm.x, ChartShape(tense: .mudari, voice: .malum, mood: .jazm), "Form X · muḍāriʿ · maʿrūf · majzūm"),
        (VerbForm.ii, ChartShape(tense: .amr, voice: .malum, mood: nil), "Form II · amr"),
    ])
    func theChartsLabel(form: VerbForm, shape: ChartShape?, label: String) throws {
        let shape = try #require(shape)
        let wordSpec = try LexiconWordSpecs.wordSpec("كتب", form, .chartCell(shape: shape, slot: shape.tense.slots[0]))
        #expect(QuizModel.FullTableChart(wordSpec: wordSpec, shape: shape, outlinedSlots: [], otherMoods: []).label == label)
    }

    /// Every chart Tables can name, in every form: the line above View the table and
    /// the peek's label are the same words. A form with no majhūl is walked in maʿrūf.
    @Test func tablesAndTheQuizNameEveryChartAlike() throws {
        let rig = try TablesRig()
        rig.model.search("")
        let roots = rig.model.results.map(\.root)
        var compared = 0
        for form in VerbForm.allCases {
            let withForm = roots.filter { $0.recordedForms.contains(form) }
            let root = try #require(withForm.first { rig.conjugation.hasPassive($0, form: form) } ?? withForm.first,
                                    "no verb in \(form.name)")
            try rig.show(root.key, form: form)
            for shape in ChartShape.all where shape.voice == .malum || rig.conjugation.hasPassive(root, form: form) {
                rig.model.select(tense: shape.tense)
                rig.model.select(voice: shape.voice)
                if let mood = shape.mood { rig.model.select(mood: mood) }
                let line: TablesModel.ChartLine
                switch try #require(rig.model.chart) {
                case .waiting(let shown), .open(let shown, _): line = shown
                case .missing: continue
                }
                let wordSpec = WordSpec(root: root, form: form,
                                        position: .chartCell(shape: shape, slot: shape.tense.slots[0]))
                let peekChart = QuizModel.FullTableChart(wordSpec: wordSpec, shape: shape, outlinedSlots: [], otherMoods: [])
                #expect(line.title == peekChart.label, "\(root.key) \(form.name) \(shape)")
                compared += 1
            }
        }
        // Ten forms of nine charts, less the four majhūl charts of VII and IX, and
        // IX's five maʿrūf charts, which the engine has no words for.
        #expect(compared == 77)
    }
}
