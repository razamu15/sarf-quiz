// The card's word and what one wrong pick on a missed parse row makes of it.

import SarfCore

/// What a missed row's one wrong pick made of the card's word, and the card's word itself.
///
///     يَكْتُبُ, manṣūb picked          word(يَكْتُبَ …, after لَنْ)   ·   يَكْتُبُ
///     لَنْ يَكْتُبَ, majzūm picked      word(يَكْتُبْ …, after لَمْ)   ·   يَكْتُبَ after لَنْ
///     نَوَّلْنَ, command picked         noWord(…)                  ·   نَوَّلْنَ
///
/// Used by: Answer.wrongPickWords(in:root:conjugation:), for one row, and
/// Answer.wholeAnswerWords(root:conjugation:), for every pick together, which make it; the
/// Quiz screen's Explain card and answer sheet.
public struct WrongPickWords: Hashable, Sendable {
    public let pickedWord: PickedWord
    /// The card's word as the question shows it: يُكْتَبُ.
    public let cardWord: String
    /// The particle the card's word is read behind on the Iʿrāb row: لَنْ when manṣūb is
    /// the row's one right state, لَمْ when majzūm is. Nil on every other row.
    public let cardWordAfter: GoverningParticle?
}
