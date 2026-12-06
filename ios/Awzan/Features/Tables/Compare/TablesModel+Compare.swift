// The open comparison worked out from the Tables pickers and the delta: both
// sides, the right chart or why it is missing, and the presets.

import SarfCore

extension TablesModel {
    /// The open comparison, or nil when none is open or the Compare charts
    /// setting is off.
    ///
    /// Used by: the Tables screen and every comparison section.
    var comparison: TablesComparison? {
        comparesCharts() ? openComparison : nil
    }

    /// The Compare button shows: the setting is on, the pickers name a chart,
    /// and no comparison is open.
    ///
    /// Used by: the line above the table, and `startComparing`.
    var canCompare: Bool {
        guard comparesCharts(), openComparison == nil else { return false }
        switch chart {
        case .waiting?, .open?: return true
        case .missing?, nil: return false
        }
    }

    /// Both sides of the open comparison, and the rows or why there are none.
    /// Nil when no comparison is open, or while searching.
    ///
    /// Used by: the comparison's bar, editor and table.
    var chartComparison: ChartComparison? {
        guard let comparison, let base = shownSpec else { return nil }
        let left = ChartAxes(base: base)
        let right = comparison.delta.normalised(against: base).axes(over: base)
        let outcome: ChartComparison.Outcome
        if let leftWords = conjugation.fullTable(base) {
            switch rightChart(over: base, axes: right) {
            case .words(let rightWords):
                outcome = .charts(ChartAlignment(left: leftWords, right: rightWords))
            case .missing(let gap):
                outcome = .noRightChart(gap)
            }
        } else {
            outcome = .noLeftChart
        }
        return ChartComparison(
            left: left, right: right,
            leftPastWord: pastWord(of: left.verb, in: left.form, over: base),
            rightPastWord: pastWord(of: right.verb, in: right.form, over: base),
            outcome: outcome)
    }

    // MARK: The right chart

    /// The words of the chart the right side's axes ask for, or why there are
    /// none. The engine decides whether the chart exists; this only says why not.
    ///
    /// Used by: `chartComparison`, and the presets, to grey out one with no chart.
    func rightChart(over base: ConjugationSpec, axes: ChartAxes) -> RightChart {
        let root = root(of: axes.verb, in: axes.form, over: base)
        guard let shape = axes.shape else { return .missing(Self.whyNoShape(axes)) }
        let spec = ConjugationSpec(root: root, form: axes.form, shape: shape)
        if let words = conjugation.fullTable(spec) { return .words(words) }
        if root.forms[axes.form] == nil {
            let firstForm = root.recordedForms.first
            return .missing(.formNotRecorded(pastWord: firstForm.flatMap { pastWord(of: axes.verb, in: $0, over: base) },
                                             form: axes.form))
        }
        if shape.voice == .majhul && !conjugation.hasPassive(root, form: axes.form) {
            return .missing(.noMajhul(.intransitive(pastWord: pastWord(of: axes.verb, in: axes.form, over: base))))
        }
        return .missing(.noChart)
    }

    /// Why three chart choices don't fit together. Only a choice the delta set
    /// can clash; the ones it carries over from the left are fitted to the tense.
    private static func whyNoShape(_ axes: ChartAxes) -> RightChartGap {
        if let mood = axes.mood, axes.tense != .mudari { return .moodOutsideThePresent(mood) }
        if axes.tense == .amr && axes.voice == .majhul { return .commandHasNoMajhul }
        preconditionFailure("\(axes.tense) \(String(describing: axes.voice)) \(String(describing: axes.mood)) fits no chart for no known reason")
    }

    /// The root a side is built on. The pattern is ف ع ل in that form, with the
    /// left verb's bāb in that form, which Form I needs.
    func root(of verb: ComparisonVerb, in form: VerbForm, over base: ConjugationSpec) -> Root {
        switch verb {
        case .lexicon(let root): return root
        case .wazn: return ConjugationService.waznRoot(form: form, bab: base.root.bab(for: form))
        }
    }

    /// A verb's past in a form, the first word of its citation: كَتَبَ, مَدَّ, فَعَلَ.
    /// Nil when the engine has no citation for it.
    func pastWord(of verb: ComparisonVerb, in form: VerbForm, over base: ConjugationSpec) -> String? {
        let citation = conjugation.citation(root(of: verb, in: form, over: base), form: form)
        return citation?.split(separator: " ").first.map(String.init)
    }

    // MARK: Presets

    /// The five presets, each with whether it can be tapped and whether its
    /// delta is the one shown.
    ///
    /// Used by: the comparison's bar.
    var comparisonPresets: [ComparisonPresetOption] {
        guard let comparison, let base = shownSpec else { return [] }
        let shown = comparison.delta.normalised(against: base)
        return ComparisonPresetKind.allCases.map { kind in
            switch presetDelta(kind, over: base) {
            case .none(let gap):
                return ComparisonPresetOption(kind: kind, gap: gap, isOn: false)
            case .writes(let delta):
                return ComparisonPresetOption(kind: kind, gap: nil, isOn: delta == shown)
            }
        }
    }

    // CHOICE: a preset that is on stays on when tapped again, like a segment: the
    // editor or another preset changes it.
    /// Puts a preset's delta in place of the whole delta. Nothing happens for a
    /// preset that is greyed out.
    func choose(preset kind: ComparisonPresetKind) {
        guard let comparison, let base = shownSpec, case .writes(let delta) = presetDelta(kind, over: base) else { return }
        comparison.replaceDelta(delta)
    }

    /// A preset's delta, or why it has none, counting a chart that would be missing.
    private func presetDelta(_ kind: ComparisonPresetKind, over base: ConjugationSpec) -> PresetDelta {
        let written = kind.delta(over: base) { form in
            conjugation.fullTable(ConjugationSpec(root: base.root, form: form, shape: base.shape)) != nil
        }
        guard case .writes(let delta) = written else { return written }
        if case .missing(let gap) = rightChart(over: base, axes: delta.axes(over: base)) {
            return .none(.missingChart(gap))
        }
        return written
    }
}
