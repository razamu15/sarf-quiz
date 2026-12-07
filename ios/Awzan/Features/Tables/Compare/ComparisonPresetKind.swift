// The five one-tap comparisons, and the delta each writes from the left chart.

import SarfCore

/// A one-tap comparison. Each writes one axis of the delta, worked out from the
/// left chart, and replaces whatever the delta held.
///
///     .voice      māḍī maʿrūf      →   ChartDelta(voice: .majhul)
///     .irab       muḍāriʿ marfūʿ   →   ChartDelta(mood: .nasb)
///     .tense      amr              →   ChartDelta(tense: .mudari)
///     .nextForm   كتب Form I        →   ChartDelta(form: .ii)
///     .wazn       كتب Form I        →   ChartDelta(verb: .wazn)
///
/// Used by: the comparison's preset row.
enum ComparisonPresetKind: CaseIterable, Identifiable {
    case voice, irab, tense, nextForm, wazn

    var id: Self { self }

    /// The delta this preset writes over the left chart, or why it has none.
    /// `formHasChart` says whether the left verb has the left chart in a form.
    ///
    /// A preset with a delta can still be greyed out, when the chart it asks for
    /// is missing (the majhūl of a verb with no passive).
    ///
    /// Used by: the comparison's presets, to offer each and to tell which is on.
    func delta(over base: ConjugationSpec, formHasChart: (VerbForm) -> Bool) -> PresetDelta {
        switch self {
        case .voice:
            guard base.tense != .amr else { return .none(.commandHasNoVoice) }
            return .writes(ChartDelta(voice: base.voice == .malum ? .majhul : .malum))
        case .irab:
            guard let mood = base.mood else { return .none(.noMoodOnTheLeft) }
            return .writes(ChartDelta(mood: Self.mood(after: mood)))
        case .tense:
            return .writes(ChartDelta(tense: Self.tense(comparedWith: base.tense)))
        case .nextForm:
            // CHOICE: the next form that has this chart, skipping one that hasn't
            // (Form IX, or Form VII beside a majhūl), so the preset is greyed out
            // only when no other form of the verb has it.
            let forms = base.root.recordedForms
            guard let index = forms.firstIndex(of: base.form) else {
                preconditionFailure("\(base.root.key) is shown in Form \(base.form.rawValue), which it doesn't record")
            }
            let after = forms[(index + 1)...] + forms[..<index]
            guard let next = after.first(where: formHasChart) else { return .none(.noOtherForm) }
            return .writes(ChartDelta(form: next))
        case .wazn:
            return .writes(ChartDelta(verb: .wazn))
        }
    }

    /// The iʿrāb after this one: marfūʿ, manṣūb, majzūm, then marfūʿ again.
    private static func mood(after mood: Mood) -> Mood {
        switch mood {
        case .raf: return .nasb
        case .nasb: return .jazm
        case .jazm: return .raf
        }
    }

    /// The tense a tense is compared with: the past with the present, the present
    /// with the past, and the command with the present it is made from.
    private static func tense(comparedWith tense: Tense) -> Tense {
        switch tense {
        case .madi: return .mudari
        case .mudari: return .madi
        case .amr: return .mudari
        }
    }
}
