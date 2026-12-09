// A conjugation chart named in words, as Tables and the Full table peek name it.

import SarfCore
import SarfQuiz

/// How the screens name a chart: its form and tense, then its voice and mood when
/// the chart has them.
///
/// Used by: Tables' chart line; the Full table peek's head, through
/// QuizModel.FullTableChart.label; ChartWordingTests.
enum ChartWording {
    /// The chart in words. A nil voice or mood is left out.
    ///
    ///     .i, madi, malum, nil          Form I · māḍī · maʿrūf
    ///     .i, mudari, majhul, nasb      Form I · muḍāriʿ · majhūl · manṣūb
    ///     .ii, amr, nil, nil            Form II · amr
    ///
    /// Used by: TablesModel.ChartLine.title, QuizModel.FullTableChart.label.
    static func label(form: VerbForm, tense: Tense, voice: Voice?, mood: Mood?) -> String {
        var parts = [form.name, tense.term.english]
        if let voice { parts.append(voice.term.english) }
        if let mood { parts.append(mood.term.english) }
        return parts.joined(separator: " · ")
    }
}
