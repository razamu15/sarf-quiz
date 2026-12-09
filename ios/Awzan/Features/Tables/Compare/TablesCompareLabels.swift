// What the comparison's table rows, presets and editor chips draw, worked out
// from the model's values without drawing anything.

import SarfCore
import SarfQuiz

extension AlignedChartRow {
    /// The row as the comparison table draws it: the pronoun, each word as its
    /// letters, and the letters that differ marked on each side.
    ///
    ///     she   كَتَبَتْ   كُتِبَتْ   →   كَ تَ marked on both sides
    ///
    /// A word beside no word is drawn unmarked; the row itself shows the difference.
    ///
    /// Used by: the comparison's table.
    var comparisonRow: ComparisonRow {
        let difference = difference
        return ComparisonRow(
            id: slot.rawValue,
            pronoun: slot.term.arabic,
            pronounHint: slot.term.english,
            left: left.map { Self.comparedWord($0, marking: difference?.left) },
            right: right.map { Self.comparedWord($0, marking: difference?.right) },
            differs: differs)
    }

    private static func comparedWord(_ word: String, marking differing: Range<Int>?) -> ComparedWord {
        ComparedWord(clusters: ArabicText.clusters(word).map(String.init), differingClusters: differing)
    }
}

extension ComparisonPresetOption {
    /// The preset as the bar's chip takes it.
    ///
    /// Used by: the comparison's bar.
    var chip: ComparisonPreset {
        // The label is the chip's id: the bar hands the chip back when it is tapped.
        ComparisonPreset(id: kind.label, label: kind.label, isAvailable: isAvailable, isOn: isOn,
                         unavailableReason: gap?.sentence)
    }
}

extension ComparisonAxisChoice where Value == ComparedVerbChoice {
    /// "Same", the pattern as Wazn فَعَلَ, or another verb by its past.
    var chipLabel: ChipLabel {
        guard let named else { return ChipLabel(english: TablesCompareCopy.same) }
        let word = named.pastWord ?? named.verb.letters
        switch named.verb {
        case .wazn: return ChipLabel(english: ComparisonPresetKind.wazn.label, arabic: word)
        case .lexicon: return ChipLabel(arabic: word)
        }
    }
}

extension ComparisonAxisChoice where Value == TablesModel.FormOption {
    /// "Same", or the form's numeral and pattern: II فَعَّلَ.
    var chipLabel: ChipLabel {
        guard let named else { return ChipLabel(english: TablesCompareCopy.same) }
        return ChipLabel(numeral: named.form.rawValue, arabic: named.wazn)
    }
}

extension ComparisonAxisChoice where Value == Tense {
    /// "Same", or the tense as the Tables tense row names it: muḍāriʿ مُضَارِع.
    var chipLabel: ChipLabel {
        guard let named else { return ChipLabel(english: TablesCompareCopy.same) }
        return ChipLabel(english: named.term.english, arabic: named.term.arabic)
    }
}

extension ComparisonAxisChoice where Value == Voice {
    /// "Same", or the voice in Latin letters, as the Tables voice row names it.
    var chipLabel: ChipLabel {
        ChipLabel(english: named?.term.english ?? TablesCompareCopy.same)
    }
}

extension ComparisonAxisChoice where Value == Mood {
    /// "Same", or the iʿrāb in Latin letters, as the Tables iʿrāb row names it.
    var chipLabel: ChipLabel {
        ChipLabel(english: named?.term.english ?? TablesCompareCopy.same)
    }
}
