// The mechanical steps every engine performs on a word.

import Foundation

/// Filling a stem with a root's letters, joining it to its ending, and
/// finishing the word.
///
/// A template is a stem with 1, 2 and 3 where the radicals go:
///
///     "1َ2َ3" filled with ن ص ر   →   نَصَر
///
/// Everything here works on Unicode scalars, never on `Character`s. A
/// `Character` is a letter together with its marks ("تَ"), and these steps
/// need the letter and the mark apart.
///
/// Used by: every engine.
enum Templates {
    /// Puts the root's three letters into a template. A merged muḍāʿaf stem has
    /// only 1 and 2, and then there is simply no 3 to replace. Not normalised;
    /// see `norm`.
    static func fill(_ template: String, _ radicals: Radicals) -> String {
        var word = String.UnicodeScalarView()
        for scalar in template.unicodeScalars {
            switch scalar {
            case "1": word.append(radicals.fa)
            case "2": word.append(radicals.ayn)
            case "3": word.append(radicals.lam)
            default:  word.append(scalar)
            }
        }
        return String(word)
    }

    /// Joins a stem to its ending. Where the stem ends in a sākin letter and the
    /// ending starts with that same letter, the two become one letter with a
    /// shadda.
    ///
    ///     مُت + sukūn + تُ   →   مُتُّ      not مُتْتُ
    ///     يَقِن + sukūn + نَ  →   يَقِنَّ     not يَقِنْنَ
    ///     كَتَب + sukūn + تُ  →   كَتَبْتُ    (different letters, so no merge)
    ///
    /// Any verb type can hit this, because it only needs the last radical to match
    /// the ending's first letter.
    static func joinEnding(_ stem: String, _ affix: Affix) -> String {
        let plain = stem + affix.mark.string + affix.suffix
        // Only a sākin last letter can merge. A vowelled one keeps the letters apart.
        guard affix.mark == .sukun else { return plain }
        // And only when the ending starts with the letter the stem ended on.
        guard let first = affix.suffix.unicodeScalars.first, stem.unicodeScalars.last == first else {
            return plain
        }
        // The sukūn and the repeated letter both go: a shadda stands for the pair.
        return stem + String(Mark.shadda) + String(affix.suffix.unicodeScalars.dropFirst())
    }

    /// What an amr word starts with, given the stem it is built on. Empty when it
    /// needs nothing.
    ///
    /// The amr is the majzūm muḍāriʿ without its prefix. That can leave the word
    /// starting on a sākin, which Arabic cannot, so a hamzat al-waṣl is put in
    /// front.
    ///
    ///     كْتُب  →  اُكْتُبْ     (the waṣl's vowel copies the muḍāriʿ's: ḍamma for يَكْتُبُ)
    ///     ضْرِب  →  اِضْرِبْ     (kasra for يَضْرِبُ)
    ///     عَلِّم →  عَلِّمْ       (already starts on a vowel)
    ///
    /// Form IV is different: its hamza is part of the form (أَفْعَلَ → أَفْعِلْ), so
    /// it stays even where the stem starts on a vowel.
    ///
    /// `stem` is the template, before it is filled, so its second scalar is the
    /// sukūn after the first radical.
    static func amrOpening(form: VerbForm, stem: String, bab: Bab?) -> String {
        if form == .iv { return "أ" + String(Mark.fatha) }
        let scalars = Array(stem.unicodeScalars)
        guard scalars.count > 1, scalars[1] == Mark.sukun else { return "" }
        // Only Form I has a ḍamma here, and its bāb says which.
        return "ا" + String(bab?.mudariVowel == .damma ? Mark.damma : Mark.kasra)
    }

    /// Each ḥaraka with the long vowel it makes.
    private static let maddPairs: [(mark: Unicode.Scalar, letter: Unicode.Scalar)] = [
        (Mark.damma, "و"),
        (Mark.kasra, "ي"),
        (Mark.fatha, "ا"),
    ]

    /// Takes the sukūn off every long vowel in a finished word.
    ///
    /// A sākin و, ي or ا after its own ḥaraka is a long vowel, and a long vowel
    /// is never written with a sukūn:
    ///
    ///     يُوْصَلُ  →  يُوصَلُ        (ḍamma + wāw)
    ///     اِيْقَنْ  →  اِيقَنْ        (kasra + yāʾ)
    ///
    /// Any other pairing is a consonant and keeps its sukūn: يَيْقَنُ (fatḥa + yāʾ),
    /// يَوْجَلُ (fatḥa + wāw).
    ///
    /// It has to run on the finished word, because the ḥaraka in front of the
    /// letter is added after the stem is chosen.
    ///
    /// Used by: MithalConjugator.
    static func unmarkMaddLetters(_ word: String) -> String {
        let scalars = Array(word.unicodeScalars)
        var kept = String.UnicodeScalarView()
        for (index, scalar) in scalars.enumerated() {
            if scalar == Mark.sukun, index >= 2,
               maddPairs.contains(where: { $0.mark == scalars[index - 2] && $0.letter == scalars[index - 1] }) {
                continue
            }
            kept.append(scalar)
        }
        return String(kept)
    }

    /// NFC, the last step of building any word. It puts the marks of a letter in
    /// a fixed order (fatḥa before shadda), so words compare equal however they
    /// were typed or templated.
    static func norm(_ word: String) -> String {
        word.precomposedStringWithCanonicalMapping
    }
}
