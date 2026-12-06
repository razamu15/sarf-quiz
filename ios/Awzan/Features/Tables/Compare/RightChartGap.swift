// Why the right-hand chart of a comparison doesn't exist.

import SarfCore

/// The reason there is no right chart for what the delta asks, so the screen can
/// say it instead of showing nothing, or the left chart twice.
///
///     مدّ beside كتب Form II          →   .formNotRecorded(pastWord: "مَدَّ", form: .ii)
///     majzūm over a māḍī left         →   .moodOutsideThePresent(.jazm)
///     majhūl of خرج                    →   .noMajhul(.intransitive(pastWord: "خَرَجَ"))
///
/// Used by: the comparison's right side, and the presets, which are greyed out
/// when theirs would be missing.
enum RightChartGap: Equatable {
    /// The right verb isn't used in that form. `pastWord` names the verb by its
    /// first form; nil when the engine has no citation for it.
    case formNotRecorded(pastWord: String?, form: VerbForm)
    /// A mood was asked for with a tense that has none.
    case moodOutsideThePresent(Mood)
    /// Majhūl was asked for with the command.
    case commandHasNoMajhul
    /// The right verb has no passive in that form.
    case noMajhul(TablesModel.MajhulGap)
    /// The engine has no words for that chart (Form IX, or the pattern in Form I
    /// when the left verb's bāb isn't recorded).
    case noChart
}
