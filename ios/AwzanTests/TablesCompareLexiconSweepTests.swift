// Every preset over every chart of every verb in the lexicon: each one offered
// gives a right chart, and the charts that come out spelt the same as the left
// are listed, as an audit of the engines.

import Foundation
import SarfCore
import Testing
@testable import Awzan

@MainActor
struct TablesCompareLexiconSweepTests {
    /// One preset whose right chart spells every word as the left does.
    private struct IdenticalPair: CustomStringConvertible {
        let root: Root
        let form: VerbForm
        let shape: ChartShape
        let preset: ComparisonPresetKind
        /// The right chart's form: Next form moves it, the others keep it.
        let rightForm: VerbForm

        var description: String {
            "\(root.key) \(form.rawValue) \(shape.tense) \(shape.voice) \(shape.mood.map { "\($0)" } ?? "-") · \(preset.label)"
        }

        /// The two ways charts that a preset says differ really do spell alike:
        ///
        ///     يَمُدَّ   manṣūb beside majzūm   a doubled verb's majzūm ends in a fatha
        ///     يُنَالُ   Form I beside Form IV   both majhūl presents are يُفْعَلُ
        ///
        /// Anything else is a likely engine slip, or a preset gone wrong.
        var spellsAlikeForAKnownReason: Bool {
            switch preset {
            case .irab:
                return root.verbType.group == .mudaaf && shape.mood == .nasb
            case .nextForm:
                return shape.tense == .mudari && shape.voice == .majhul && Set([form, rightForm]) == [.i, .iv]
            case .voice, .tense, .wazn:
                return false
            }
        }
    }

    @Test func everyOfferedPresetGivesARightChart() throws {
        let rig = try TablesRig(gate: ContentGate(mahmuz: true, lafif: true))
        let model = rig.model
        var offered = 0
        var missing: [String] = []
        var identical: [IdenticalPair] = []
        for result in model.results(matching: "") {
            for form in result.root.recordedForms {
                for shape in ChartShape.all {
                    // Searching by the root's letters keeps each search short.
                    if model.chosen != nil { model.startSearching() }
                    model.search(result.root.key)
                    model.choose(try #require(model.results.first { $0.root.key == result.root.key }))
                    model.select(form: form)
                    model.select(tense: shape.tense)
                    model.select(voice: shape.voice)
                    if let mood = shape.mood { model.select(mood: mood) }
                    guard model.canCompare else { continue }
                    model.startComparing()
                    for preset in model.comparisonPresets where preset.isAvailable {
                        offered += 1
                        model.choose(preset: preset.kind)
                        let compared = try rig.compared()
                        switch compared.outcome {
                        case .charts(let alignment):
                            if alignment.isIdentical && !compared.isSameChart {
                                identical.append(IdenticalPair(root: result.root, form: form, shape: shape, preset: preset.kind,
                                                               rightForm: compared.right.form))
                            }
                        case .noLeftChart, .noRightChart:
                            missing.append("\(result.root.key) \(form.rawValue) \(shape) \(preset.kind.label)")
                        }
                    }
                    model.stopComparing()
                }
            }
        }
        #expect(offered > 10_000, "only \(offered) presets were offered")
        #expect(missing.count == 0, "\(missing.count) offered presets had no chart, first: \(missing.first ?? "")")

        // Set AWZAN_COMPARE_AUDIT (TEST_RUNNER_AWZAN_COMPARE_AUDIT for xcodebuild) to a
        // file path to get the whole list.
        if let path = ProcessInfo.processInfo.environment["AWZAN_COMPARE_AUDIT"] {
            let lines = ["offered \(offered)", "identical \(identical.count)"] + identical.map(\.description).sorted()
            try lines.joined(separator: "\n").write(toFile: path, atomically: true, encoding: .utf8)
        }
        let unexplained = identical.filter { !$0.spellsAlikeForAKnownReason }
        #expect(unexplained.count == 0, "\(unexplained.count) unexplained identical pairs, first: \(unexplained.first.map(\.description) ?? "")")
    }
}
