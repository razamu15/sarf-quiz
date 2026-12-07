// What the right-hand chart of a comparison changes from the left: only the axes that differ.

import SarfCore

/// The right chart as a change to the left one. Every axis is optional, and nil
/// means "the same as the left". An empty delta is the left chart again.
///
///     ChartDelta(voice: .majhul)                 →   the left chart in the majhūl
///     ChartDelta(form: .ii, voice: .malum)       →   Form II maʿrūf beside Form I majhūl
///     ChartDelta(verb: .lexicon(مدّ))             →   مدّ beside كتب, in the same chart
///
/// The left chart is never stored here, so changing it changes both sides.
///
/// Used by: TablesComparison (holds the one the student set), the presets (each
/// writes one), the comparison's right side.
struct ChartDelta: Equatable {
    var verb: ComparisonVerb?
    var form: VerbForm?
    var tense: Tense?
    var voice: Voice?
    var mood: Mood?

    init(verb: ComparisonVerb? = nil, form: VerbForm? = nil, tense: Tense? = nil,
         voice: Voice? = nil, mood: Mood? = nil) {
        self.verb = verb
        self.form = form
        self.tense = tense
        self.voice = voice
        self.mood = mood
    }

    /// No axis differs.
    var isEmpty: Bool { self == ChartDelta() }

    /// The delta with every axis that repeats the left chart dropped, so a delta
    /// that only restates the left reads as empty and the summary says "identical".
    ///
    ///     ChartDelta(form: .i, voice: .majhul) over كتب Form I   →   ChartDelta(voice: .majhul)
    ///
    /// The command's chart is maʿrūf, so a maʿrūf voice over the command drops too.
    /// The stored delta is left alone: the dropped axis counts again once the left
    /// moves away from it.
    ///
    /// Used by: the comparison, before it builds or names the right side.
    func normalised(against base: ConjugationSpec) -> ChartDelta {
        var kept = self
        if case .lexicon(let root)? = verb, root == base.root { kept.verb = nil }
        if form == base.form { kept.form = nil }
        if tense == base.tense { kept.tense = nil }
        if voice == base.voice { kept.voice = nil }
        if mood == base.mood { kept.mood = nil }
        return kept
    }

    /// The right side's axes: the left's, changed where this delta says.
    ///
    /// An axis this delta doesn't set and the right tense lacks is left out, as the
    /// Tables pickers leave out a remembered voice or mood: a majhūl left beside a
    /// changed tense of amr is just the amr. An axis this delta does set stays,
    /// even where the tense lacks it, so the right chart is missing and says why,
    /// rather than quietly showing the left chart twice.
    ///
    ///     ChartDelta(tense: .amr)  over  māḍī majhūl          →   amr
    ///     ChartDelta(mood: .jazm)  over  māḍī maʿrūf          →   māḍī maʿrūf majzūm, no chart
    ///     ChartDelta(tense: .mudari)  over  māḍī maʿrūf       →   muḍāriʿ maʿrūf marfūʿ
    ///
    /// Used by: the comparison's right side.
    func axes(over base: ConjugationSpec) -> ChartAxes {
        let tense = self.tense ?? base.tense
        // The command's chart carries maʿrūf, so a command on the left gives a
        // maʿrūf right side once the tense changes.
        let voice = self.voice ?? (tense == .amr ? nil : base.voice)
        let mood: Mood?
        if let asked = self.mood {
            mood = asked
        } else if tense != .mudari {
            mood = nil
        } else if let leftMood = base.mood {
            mood = leftMood
        } else {
            // CHOICE: a right side that becomes the present, with no mood set and
            // none on the left, is the marfūʿ: the chart a verb is named by. It
            // shows in the right side's name, and the Iʿrāb row offers the other two.
            mood = .raf
        }
        return ChartAxes(verb: verb ?? .lexicon(base.root), form: form ?? base.form,
                         tense: tense, voice: voice, mood: mood)
    }
}
