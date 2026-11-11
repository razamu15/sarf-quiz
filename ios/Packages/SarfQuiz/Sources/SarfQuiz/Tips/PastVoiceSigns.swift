// How a past word's two voices are told apart: the signs the voice tips name.

import SarfCore

// CHOICE: read off what the grammar declares, the verb type and the past slot's
// ending class, not off the two spellings, which a tip can't write: it has the
// answer, not the conjugation service. Over every past cell with both voices,
// the classes match what the spellings carry.
/// How a past word's maʿrūf and majhūl differ, read off its verb type, form and
/// slot.
///
///     dammaFirstKasraBeforeLast   كَتَبَ · كُتِبَ     a ḍamma first, a kasra before the last
///     hollowFirstVowel            قَالَ · قِيلَ       Form I hollow: the first vowel alone
///     doubledKasraInShadda        مَدَّ · مُدَّ        a merged doubled cell
///     defectivePluralNoKasra      رَمَوْا · رُمُوا    the kasra goes with the weak lām
///
/// Used by: TipTrigger.drawnWithPastVoiceSigns, for the voice tips of the past.
enum PastVoiceSigns: Hashable, Sendable {
    case dammaFirstKasraBeforeLast
    case hollowFirstVowel
    case doubledKasraInShadda
    case defectivePluralNoKasra

    /// The doubled forms whose merged majhūl past hides the kasra in the shadda:
    /// مُدَّ, اُمْتُدَّ. IV and X move it back onto the first radical (أُمِدَّ,
    /// اُسْتُمِدَّ), III and VI don't merge in the majhūl (مُودِدَ), II and V never
    /// merge, and VII has no majhūl.
    private static let kasraInShaddaForms: [VerbForm] = [.i, .viii]

    /// The signs of this word's two voices. Nil for a word that is not a past.
    ///
    /// Used by: TipTrigger.drawnWithPastVoiceSigns.
    init?(of wordSpec: WordSpec) {
        guard wordSpec.tense == .madi, let slot = wordSpec.slot else { return nil }
        switch wordSpec.verbType {
        case .ajwafWaw, .ajwafYa:
            // Form I's hollow ʿayn drops or turns to a long vowel, taking the ḍamma and the kasra with it.
            if wordSpec.form == .i {
                self = .hollowFirstVowel
                return
            }
        case .mudaaf:
            // A sākin slot merges the ʿayn and the lām: مَدَّ, but مَدَدْتُ.
            if Self.kasraInShaddaForms.contains(wordSpec.form) && slot.madiEndingClass == .sakin {
                self = .doubledKasraInShadda
                return
            }
        // CHOICE: the lafīf types too, by their weak lām, though no engine writes them yet.
        case .naqisWaw, .naqisYa, .lafifMafruq, .lafifMaqrun:
            // The weak lām drops before the plural's wāw, and the ʿayn takes its ḍamma.
            if slot == .p3mp {
                self = .defectivePluralNoKasra
                return
            }
        case .salim, .mahmuz, .mithalWaw, .mithalYa:
            break
        }
        self = .dammaFirstKasraBeforeLast
    }
}
