// Where one right chip of a missed parse row is right: a chart cell that spells the card's word, with what tells it apart.

import SarfCore

/// Where the card's word is what one right chip says it is.
///
///     تُسَامِي, Iʿrāb, marfūʿ    →   cell(present marfūʿ · she, pronoun she)                  هِيَ تُسَامِي
///     تُسَامِي, Iʿrāb, manṣūb    →   cell(present manṣūb · you (f), pronoun you (f), لَنْ)      أَنْتِ لَنْ تُسَامِي
///     خِفْتَ, Voice, majhūl      →   cell(past majhūl · you (m), “you (m) were feared”)        خِفْتَ
///
/// Used by: RightChipReading, which holds one; the app's WhyCardRightAnswer, which draws it.
public enum RightChipPlace: Hashable, Sendable {
    /// A cell that spells the card's word and is what the chip names.
    ///
    /// - `pronoun`: the cell's pronoun, to read before the word. Nil on an Iʿrāb or Voice
    ///   row whose right chips all sit on one pronoun, which it wouldn't tell apart.
    /// - `particle`: لَنْ for a manṣūb cell and لَمْ for a majzūm one. Nil for any other.
    /// - `meaning`: the cell's English, on a Voice row whose words read the same:
    ///   “you (m) feared”. Nil on any other row, and where the English is the same too.
    case cell(ChartCell, pronoun: PronounSlot?, particle: GoverningParticle?, meaning: String?)
    /// No cell of the verb spells the card's word as the chip says. Only a saved question
    /// asked again can have one, when the verb's spelling in the app has changed since.
    case noCell
}
