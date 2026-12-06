// The words the comparison writes, kept apart from the views so they can be
// tested without drawing anything.

import SarfCore
import SarfQuiz

extension ChartComparison {
    /// What the right chart is, as the bar names it: only what differs from the
    /// left. Another verb names its form too.
    ///
    ///     majhūl      Form II · majhūl      Form I · مَدَّ      the same chart
    ///
    /// Used by: the comparison's bar.
    var rightSideName: String {
        isSameChart ? "the same chart" : Self.name(of: right, beside: left, pastWord: rightPastWord)
    }

    /// The left column's heading: the left's side of what differs.
    ///
    ///     maʿrūf   beside   majhūl
    ///
    /// Used by: the comparison's table.
    var leftHeading: String {
        isSameChart ? "This chart" : Self.name(of: left, beside: right, pastWord: leftPastWord)
    }

    /// The right column's heading.
    ///
    /// Used by: the comparison's table.
    var rightHeading: String {
        isSameChart ? "The same chart" : Self.name(of: right, beside: left, pastWord: rightPastWord)
    }

    /// The line under the presets: how many rows differ, or why there are none.
    ///
    ///     9 of 14 rows differ      1 of 6 rows differs      These two charts are identical
    ///
    /// Used by: the comparison's bar.
    var summary: String {
        switch outcome {
        case .noLeftChart:
            return TablesCopy.noChart
        case .noRightChart(let gap):
            return gap.sentence
        case .charts(let alignment):
            if alignment.isIdentical { return "These two charts are identical" }
            let count = alignment.differingCount
            return "\(count) of \(alignment.rows.count) rows \(count == 1 ? "differs" : "differ")"
        }
    }

    /// One side's values on the axes where the two sides differ: form, verb,
    /// tense, voice, mood. A voice beside the command, which has none, is left out.
    private static func name(of side: ChartAxes, beside other: ChartAxes, pastWord: String?) -> String {
        var parts: [String] = []
        if side.verb != other.verb || side.form != other.form {
            parts.append("Form \(side.form.rawValue)")
        }
        // The Arabic comes after the form, so the name starts in Latin and reads
        // left to right with the word in its place.
        if side.verb != other.verb { parts.append(pastWord ?? side.verb.letters) }
        if side.tense != other.tense { parts.append(side.tense.term.english) }
        if let voice = side.voice, let otherVoice = other.voice, voice != otherVoice { parts.append(voice.term.english) }
        if let mood = side.mood, mood != other.mood { parts.append(mood.term.english) }
        return parts.joined(separator: " · ")
    }
}

extension ComparisonVerb {
    /// The verb's letters apart, for when the engine has no past to name it by.
    ///
    ///     مدّ   →   "م د د"       the pattern   →   "ف ع ل"
    ///
    /// Used by: the comparison's names and its Verb row.
    var letters: String {
        switch self {
        case .lexicon(let root): return root.spacedLetters
        case .wazn: return "ف ع ل"
        }
    }
}

extension RightChartGap {
    /// What the screen says in place of the right chart: the reason, and what to tap.
    ///
    ///     مَدَّ has no Form II. Pick a form for the right side.
    ///
    /// Used by: the comparison's summary, and a greyed-out preset's reason.
    var sentence: String {
        switch self {
        case .formNotRecorded(let pastWord, let form):
            return "\(pastWord ?? "This verb") has no Form \(form.rawValue). Pick a form for the right side."
        case .moodOutsideThePresent(let mood):
            return "Only the muḍāriʿ has a \(mood.term.english) chart. Set Iʿrāb to Same."
        case .commandHasNoMajhul:
            return "The amr has no majhūl chart. Set Voice to Same."
        case .noMajhul(let gap):
            return gap.sentence
        case .noChart:
            return "There is no chart for the right side."
        }
    }
}

extension PresetGap {
    /// Why a preset is greyed out, as VoiceOver says it.
    ///
    ///     Pick the muḍāriʿ to compare iʿrāb.
    ///
    /// Used by: the comparison's presets.
    var sentence: String {
        switch self {
        case .commandHasNoVoice: return "The amr has no majhūl to compare."
        case .noMoodOnTheLeft: return "Pick the muḍāriʿ to compare iʿrāb."
        case .noOtherForm: return "This verb has this chart in no other form."
        case .missingChart(let gap): return gap.sentence
        }
    }
}

extension ComparisonPresetKind {
    /// The preset's chip.
    ///
    /// Used by: the comparison's bar.
    var label: String {
        switch self {
        case .voice: return "Voice"
        case .irab: return "Iʿrāb"
        case .tense: return "Tense"
        case .nextForm: return "Next form"
        case .wazn: return "Wazn"
        }
    }
}

/// The comparison's sentences and labels with nothing in them that changes.
///
/// Used by: the comparison's sections, and the Compare button.
enum TablesCompareCopy {
    static let compare = "Compare"
    static let comparedWith = "Compared with"
    static let presetsLabel = "Vary"
    static let differingRowsOnly = "Differing rows only"
    static let close = "Stop comparing"
    static let noWord = "no word"
    static let same = "Same"
    static let anotherVerb = "Another verb…"
    static let editorTitle = "Change the right side"
    static let editorLine = "Each row starts the same as the left."
    static let sameAsLeft = "Same as the left"
    static let editorDisclosure = DisclosureWords(
        expanded: "Expanded", collapsed: "Collapsed",
        hint: "Shows or hides a row for each part of the right chart")
}
