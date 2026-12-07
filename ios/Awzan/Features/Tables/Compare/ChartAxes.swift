// The five choices that pick a chart, as a comparison names each side.

import SarfCore

/// Verb, form, tense, voice and mood: one side of a comparison, as it was asked
/// for. The right side's may not make a chart (a mood with the māḍī); `shape`
/// says whether the three chart choices fit together.
///
///     كتب · Form I · muḍāriʿ · majhūl · majzūm
///
/// Used by: the comparison, to build the right chart, name each side and say why
/// a chart is missing.
struct ChartAxes: Equatable {
    let verb: ComparisonVerb
    let form: VerbForm
    let tense: Tense
    /// Nil for the command, which has no voice.
    let voice: Voice?
    /// Nil when no mood is asked for. Only the present has one, so a mood with
    /// another tense makes no chart.
    let mood: Mood?

    /// The axes of the chart the Tables pickers show.
    ///
    /// Used by: the comparison's left side.
    init(base: ConjugationSpec) {
        verb = .lexicon(base.root)
        form = base.form
        tense = base.tense
        voice = base.tense == .amr ? nil : base.voice
        mood = base.mood
    }

    init(verb: ComparisonVerb, form: VerbForm, tense: Tense, voice: Voice?, mood: Mood?) {
        self.verb = verb
        self.form = form
        self.tense = tense
        self.voice = voice
        self.mood = mood
    }

    /// One of the nine charts, or nil when the choices don't fit together: a mood
    /// outside the present, or a majhūl command.
    ///
    /// Used by: the comparison, to build the right chart.
    var shape: ChartShape? {
        switch voice {
        case let voice?:
            return ChartShape(tense: tense, voice: voice, mood: mood)
        case nil:
            // The command has no voice; its one chart is filed as maʿrūf.
            return tense == .amr ? ChartShape(tense: .amr, voice: .malum, mood: mood) : nil
        }
    }
}
