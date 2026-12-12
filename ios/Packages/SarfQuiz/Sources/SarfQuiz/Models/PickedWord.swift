// What one wrong pick on a parse row makes of the card's word: a word, a made-up word in a form the verb isn't listed in, or no word and why.

import SarfCore

/// What picking one wrong chip makes of the card's word.
///
///     يُكْتَبُ, maʿrūf picked             →   word(يَكْتُبُ beside يُكْتَبُ)
///     يَكْتُبُ, manṣūb picked             →   word(يَكْتُبَ beside يَكْتُبُ, after لَنْ)
///     يُدَلَّى, Form III picked            →   asIfInUnlistedForm(يُدَالَى beside يُدَلَّى, III)
///     نَوَّلْنَ, command picked            →   noWord(noCommandForPronoun(هُنَّ))
///
/// Used by: WrongPickWords, for the Quiz screen's Explain card; IntroductionExample, for
/// the welcome screen's two words.
public enum PickedWord: Hashable, Sendable {
    /// A word of the verb, beside the card's. `after` is the particle an iʿrāb state
    /// picked is read behind: لَنْ for manṣūb, لَمْ for majzūm. Nil for marfūʿ and for a
    /// chip of any other row.
    case word(PickedWordPair, after: GoverningParticle?)
    /// The word the form's pattern would make of the root, beside the card's. The verb
    /// isn't listed in that form, so the word is made up and must be shown as such.
    case asIfInUnlistedForm(PickedWordPair, VerbForm)
    /// No word to show, and why.
    case noWord(NoPickedWordReason)
}
