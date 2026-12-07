// The Tables rig's helpers for an open comparison.

import SarfCore
import Testing
@testable import Awzan

extension TablesRig {
    /// Shows a verb in a chart, as a student would set the pickers.
    func show(_ key: String, form: VerbForm? = nil, tense: Tense, voice: Voice = .malum, mood: Mood = .raf) throws {
        try show(key, form: form)
        model.select(tense: tense)
        model.select(voice: voice)
        model.select(mood: mood)
    }

    /// Opens a comparison and sets its delta, as a preset or the editor would.
    func compare(_ delta: ChartDelta) throws {
        model.startComparing()
        let comparison = try #require(model.comparison, "no comparison opened")
        comparison.replaceDelta(delta)
    }

    /// The open comparison, worked out.
    func compared() throws -> ChartComparison {
        try #require(model.chartComparison, "no comparison is open")
    }

    /// The right chart's words, or nil when it is missing.
    func rightWords() throws -> [PronounSlot: String]? {
        guard let alignment = try compared().alignment else { return nil }
        return Dictionary(uniqueKeysWithValues: alignment.rows.compactMap { row in row.right.map { (row.slot, $0) } })
    }

    /// The left verb's chart shown by the pickers, as a spec.
    func shownSpec() throws -> ConjugationSpec {
        try #require(model.shownSpec, "no verb is shown")
    }

    func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood? = nil) throws -> ChartShape {
        try #require(ChartShape(tense: tense, voice: voice, mood: mood))
    }
}
