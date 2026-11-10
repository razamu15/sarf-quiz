// Tests for HamzaSeating. Each input is a word as an engine builds it, with its
// hamza bare; each expected word is what the JS seatHamzas gives for that input.
// Words are compared scalar by scalar.

import Foundation
import Testing
@testable import SarfCore

/// A word as its scalar values. `==` on `String` would call أ and ا + hamza-above
/// the same letter, and ignore the order of marks.
///
/// Used by: every test in this file.
private func scalars(_ word: String) -> [UInt32] {
    word.unicodeScalars.map(\.value)
}

/// The word after the pass, as scalars.
///
/// Used by: every test in this file.
private func seated(_ word: String) -> [UInt32] {
    scalars(HamzaSeating.seatHamzas(word))
}

@Suite("Hamza seating: two hamzas")
struct TwoHamzasTests {
    /// The 1s muḍāriʿ prefix, or Form IV's own hamza, in front of a fāʾ-mahmūz root.
    @Test func aSakinHamzaAfterAVowelledOneBecomesTheLongVowelOfItsHaraka() {
        #expect(seated("أَءْخُذُ") == scalars("آخُذُ"))     // fatḥa → ا, then the madd
        #expect(seated("أُءْخَذُ") == scalars("أُوخَذُ"))    // ḍamma → و
        #expect(seated("أَءْذَنَ") == scalars("آذَنَ"))
        #expect(seated("إِءْذَان") == scalars("إِيذَان"))   // kasra → ي
    }

    /// A second hamza with a vowel of its own is said, and seated.
    @Test func aVowelledSecondHamzaKeepsItsSeat() {
        #expect(seated("ءَءِمَّة") == scalars("أَئِمَّة"))
    }
}

@Suite("Hamza seating: the seat")
struct SeatTests {
    /// A sukūn on either side never wins, so the other side decides alone.
    @Test func aSukunNeverWins() {
        #expect(seated("يَسْءَلُ") == scalars("يَسْأَلُ"))   // the sīn is sākin: the hamza's own fatḥa
        #expect(seated("رَءْس") == scalars("رَأْس"))         // the hamza is sākin: the rāʾ's fatḥa
        #expect(seated("يَءْخُذُ") == scalars("يَأْخُذُ"))    // the same, after the 3ms prefix
    }

    /// A letter with no ḥaraka written on it votes like a sukūn: the other side
    /// decides, and with no vowel on either side the hamza stays bare.
    @Test func nothingWrittenIsAsWeakAsASukun() {
        #expect(seated("يَسْءلُ") == scalars("يَسْءلُ"))     // nothing on the hamza, a sukūn in front
        #expect(seated("رَءس") == scalars("رَأس"))           // nothing on the hamza, a fatḥa in front
        #expect(seated("بءَل") == scalars("بأَل"))           // the hamza's fatḥa, nothing in front
    }

    /// Kasra beats ḍamma beats fatḥa, whichever side has it.
    @Test func theStrongerHarakaPicksTheCarrier() {
        #expect(seated("سُءِلَ") == scalars("سُئِلَ"))        // own kasra over ḍamma in front
        #expect(seated("مِءَة") == scalars("مِئَة"))          // kasra in front over own fatḥa
        #expect(seated("يُءَذِّنُ") == scalars("يُؤَذِّنُ"))   // ḍamma in front over own fatḥa
        #expect(seated("مَسْءُول") == scalars("مَسْؤُول"))    // own ḍamma over a sukūn
    }

    /// Nothing before it to compare with: an alif, under it for a kasra.
    @Test func aFirstHamzaIsAlwaysOnAnAlif() {
        #expect(seated("ءَخَذَ") == scalars("أَخَذَ"))
        #expect(seated("ءُخِذَ") == scalars("أُخِذَ"))
        #expect(seated("ءِذْن") == scalars("إِذْن"))
    }

    /// Its own ḥaraka is the mood ending, so يَقْرَأُ keeps its alif in every mood.
    @Test func aLastHamzaReadsOnlyTheLetterBeforeIt() {
        #expect(seated("يَقْرَءُ") == scalars("يَقْرَأُ"))
        #expect(seated("يَقْرَءَ") == scalars("يَقْرَأَ"))
        #expect(seated("يَقْرَءْ") == scalars("يَقْرَأْ"))
        #expect(seated("قُرِءَ") == scalars("قُرِئَ"))
        #expect(seated("قَارِء") == scalars("قَارِئ"))
        #expect(seated("شَيْء") == scalars("شَيْء"))         // a sukūn in front: bare
    }

    /// The carrier a hamza arrives on says nothing: each of the five is read
    /// as a hamza and seated again.
    @Test func everyCarrierIsReadAsAHamza() {
        for carrier in ["ء", "أ", "إ", "ؤ", "ئ"] {
            #expect(seated("يَسْ" + carrier + "َلُ") == scalars("يَسْأَلُ"), "\(carrier)")
            #expect(seated(carrier + "ِذْن") == scalars("إِذْن"), "\(carrier)")
        }
    }
}

@Suite("Hamza seating: a long vowel in front")
struct LongVowelInFrontTests {
    /// ا + أ, و + ؤ, ي + ئ would be the same letter twice. ي + ئ drops only at the
    /// end of the word.
    @Test func aCarrierThatRepeatsTheLongVowelIsDropped() {
        #expect(seated("جَاءَ") == scalars("جَاءَ"))
        #expect(seated("جَاأَ") == scalars("جَاءَ"))
        #expect(seated("مَقْرُوء") == scalars("مَقْرُوء"))
        #expect(seated("يَجِيءُ") == scalars("يَجِيءُ"))
        #expect(seated("تَسَاءَلَ") == scalars("تَسَاءَلَ"))
    }

    /// The hamza's kasra beats the alif's fatḥa, so ئ is not the alif's letter.
    @Test func aStrongerOwnVowelKeepsItsSeat() {
        #expect(seated("سَاءِل") == scalars("سَائِل"))
    }

    /// A long vowel in front counts as its ḥaraka: the wāw is a ḍamma, which beats
    /// the hamza's fatḥa, and ؤ after و is then dropped.
    @Test func theLongVowelVotesWithItsHaraka() {
        #expect(seated("مُرُوءَة") == scalars("مُرُوءَة"))
        #expect(seated("مُرُوأَة") == scalars("مُرُوءَة"))
    }

    /// A yāʾ with a sukūn is a consonant, so the hamza after it reads a sukūn.
    @Test func aMarkedLetterIsNotALongVowel() {
        #expect(seated("يَيْءَسُ") == scalars("يَيْأَسُ"))
    }

    /// After a long ī, a hamza inside the word keeps its yāʾ seat. The six Form I
    /// commands and the two masdars are the corpus's يءس words.
    @Test func aHamzaInsideTheWordKeepsItsYaSeatAfterALongI() {
        #expect(seated("اِيءَسْ") == scalars("اِيئَسْ"))
        #expect(seated("اِيءَسَا") == scalars("اِيئَسَا"))
        #expect(seated("اِيءَسُوا") == scalars("اِيئَسُوا"))
        #expect(seated("اِيءَسِي") == scalars("اِيئَسِي"))
        #expect(seated("اِيءَسْنَ") == scalars("اِيئَسْنَ"))
        #expect(seated("إِيءَاس") == scalars("إِيئَاس"))
        #expect(seated("اِسْتِيءَاس") == scalars("اِسْتِيئَاس"))
        #expect(seated("خَطِيءَة") == scalars("خَطِيئَة"))
    }

    /// The hamza's own vowel doesn't matter there: a ḍamma or a kasra keeps the
    /// yāʾ seat too.
    ///
    /// CHOICE: no corpus word has one; these pin the rule as written.
    @Test func aDammaOrKasraHamzaKeepsItsYaSeatAfterALongI() {
        #expect(seated("يَجِيءُونَ") == scalars("يَجِيئُونَ"))
        #expect(seated("مَجِيءِهِ") == scalars("مَجِيئِهِ"))
    }

    /// At the end of the word a hamza after a long ī is bare, whatever its ending.
    @Test func aLastHamzaAfterALongIIsBare() {
        #expect(seated("تَبْرِيء") == scalars("تَبْرِيء"))
        #expect(seated("تَهْنِيئ") == scalars("تَهْنِيء"))
        #expect(seated("يَجِيءَ") == scalars("يَجِيءَ"))
        #expect(seated("مَجِيءِ") == scalars("مَجِيءِ"))
        #expect(seated("بَرِيءْ") == scalars("بَرِيءْ"))
    }
}

@Suite("Hamza seating: the madd")
struct MaddTests {
    @Test func hamzaWithFathaThenAlifIsWrittenAsMadd() {
        #expect(seated("قَرَءَا") == scalars("قَرَآ"))
        #expect(seated("يَقْرَءَانِ") == scalars("يَقْرَآنِ"))
        #expect(seated("تَءَامَرَ") == scalars("تَآمَرَ"))
        #expect(seated("ءَاخِذ") == scalars("آخِذ"))
    }

    /// Only an alif seat contracts: ؤَا keeps its alif.
    @Test func anotherSeatBeforeAnAlifStaysApart() {
        #expect(seated("يُءَاخِذُ") == scalars("يُؤَاخِذُ"))
    }
}

@Suite("Hamza seating: reading the marks")
struct ReadingTheMarksTests {
    private let shadda = String(Mark.shadda)
    private let kasra = String(Mark.kasra)

    /// A template writes shadda then kasra, NFC kasra then shadda. Both are a kasra,
    /// and the marks keep the order they came in.
    @Test func theHarakaIsFoundInEitherOrderOfMarks() {
        #expect(seated("تُرُء" + shadda + kasra + "سَ") == scalars("تُرُئ" + shadda + kasra + "سَ"))
        #expect(seated("تُرُء" + kasra + shadda + "سَ") == scalars("تُرُئ" + kasra + shadda + "سَ"))
        #expect(seated("تُرُئ" + kasra + shadda + "سَ") == scalars("تُرُئ" + kasra + shadda + "سَ"))
    }

    /// The pass reads أ as the one scalar U+0623, as the engines write it. The
    /// same letter spelled ا + hamza-above is equal as a `String`, and is left alone.
    ///
    /// CHOICE: pinned as the JS has it, so reading it as a hamza is a decision
    /// that breaks this test, not a slip.
    @Test func aHamzaSpelledAsAlifWithHamzaAboveIsNotRead() {
        let decomposed = "ا\u{0654}\u{064E}ا"
        #expect(decomposed == "أَا")
        #expect(seated(decomposed) == scalars(decomposed))
    }

    @Test func aWordWithNoHamzaIsUnchanged() {
        #expect(seated("كَتَبْتُ") == scalars("كَتَبْتُ"))
        #expect(seated("") == [])
    }
}

/// Every word the JS engines produced was already seated, so seating it again
/// changes none of them. A word this would still change comes from an engine that
/// does not run the pass. Ported from smoke.mjs ("every generated word is already
/// seated"), which compares after NFC.
///
/// CHOICE: here the word is compared as the pass returns it, because mithāl and
/// nāqiṣ normalise before the pass, not after; and the derived nouns are checked too.
@Suite("Hamza seating against every corpus word")
struct HamzaSeatingCorpusTests {
    let corpus: GoldenCorpus

    init() throws {
        corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
    }

    /// The words with a hamza in them are counted too, to show the check reaches
    /// words the pass has work in.
    @Test func everyChartWordIsAlreadySeated() {
        let hamzaLetters = Set("ءأإؤئآ".unicodeScalars)
        var words = 0
        var withHamza = 0
        var changed: [String] = []
        for (key, blocks) in corpus.roots {
            for (form, block) in blocks {
                for (shape, table) in block.charts {
                    for (slot, word) in table {
                        words += 1
                        if word.unicodeScalars.contains(where: hamzaLetters.contains) { withHamza += 1 }
                        if seated(word) != scalars(word) { changed.append("\(key) \(form) \(shape) \(slot): \(word)") }
                    }
                }
            }
        }
        #expect(words == 54_566)
        #expect(withHamza == 9_074)
        #expect(changed.isEmpty, "\(changed.count) change, for example \(changed.prefix(5))")
    }

    /// The engines run the same pass on their derived nouns.
    @Test func everyDerivedNounIsAlreadySeated() {
        var nouns = 0
        var changed: [String] = []
        for (key, blocks) in corpus.roots {
            for (form, block) in blocks {
                for (type, noun) in block.derived {
                    nouns += 1
                    if seated(noun) != scalars(noun) { changed.append("\(key) \(form) \(type): \(noun)") }
                }
            }
        }
        #expect(nouns == 1_490)
        #expect(changed.isEmpty, "\(changed.count) change, for example \(changed.prefix(5))")
    }
}
