// The steps every engine takes on a word. Expected words are typed out here
// as scalars (the marks in order), so a mark in the wrong place shows.

import Foundation
import Testing
@testable import SarfCore

/// A word as its scalar values, for comparing marks in order. `==` on `String`
/// ignores the order of marks, so it can't be used here.
private func scalars(_ word: String) -> [UInt32] {
    word.unicodeScalars.map(\.value)
}

private let fatha = String(Mark.fatha)
private let damma = String(Mark.damma)
private let kasra = String(Mark.kasra)
private let sukun = String(Mark.sukun)
private let shadda = String(Mark.shadda)

@Suite("Fill")
struct FillTests {
    private let nasr = Radicals(fa: "ن", ayn: "ص", lam: "ر")

    @Test func putsTheRadicalsWhereTheDigitsAre() {
        #expect(scalars(Templates.fill("1" + fatha + "2" + fatha + "3", nasr)) == [0x646, 0x64E, 0x635, 0x64E, 0x631])
    }

    /// A merged muḍāʿaf stem has no 3.
    @Test func aTemplateWithNoThreeNeedsNoLastRadical() {
        let madda = Radicals(fa: "م", ayn: "د", lam: "د")
        #expect(scalars(Templates.fill("1" + fatha + "2" + shadda, madda)) == [0x645, 0x64E, 0x62F, 0x651])
    }

    @Test func leavesEverythingElseAlone() {
        #expect(scalars(Templates.fill("أ" + fatha + "1" + sukun + "2" + fatha + "3", nasr))
            == [0x623, 0x64E, 0x646, 0x652, 0x635, 0x64E, 0x631])
    }
}

@Suite("Join an ending")
struct JoinEndingTests {
    /// The merge: the sākin last letter and the ending's first letter become one.
    /// (The shadda sits before the ḍamma here; `norm` puts them in order.)
    @Test func aSakinLastLetterMergesWithTheSameLetterStartingTheEnding() {
        #expect(scalars(Templates.joinEnding("مُت", Affix(.sukun, "ت" + damma))) == [0x645, 0x64F, 0x62A, 0x651, 0x64F])
        #expect(scalars(Templates.joinEnding("يَقِن", Affix(.sukun, "ن" + fatha))) == [0x64A, 0x64E, 0x642, 0x650, 0x646, 0x651, 0x64E])
    }

    @Test func differentLettersKeepTheirSukun() {
        #expect(scalars(Templates.joinEnding("كَتَب", Affix(.sukun, "ت" + damma))) == [0x643, 0x64E, 0x62A, 0x64E, 0x628, 0x652, 0x62A, 0x64F])
    }

    @Test func aVowelledLastLetterNeverMerges() {
        #expect(scalars(Templates.joinEnding("كَتَب", Affix(.vowel(.fatha), "ا"))) == [0x643, 0x64E, 0x62A, 0x64E, 0x628, 0x64E, 0x627])
        // Same letter, but not sākin: كَتَبَ + بَ would not merge.
        #expect(scalars(Templates.joinEnding("كَتَب", Affix(.vowel(.fatha), "ب" + fatha))) == [0x643, 0x64E, 0x62A, 0x64E, 0x628, 0x64E, 0x628, 0x64E])
    }

    @Test func anEndingWithNoLettersJustTakesItsMark() {
        #expect(scalars(Templates.joinEnding("كَتَب", Affix(.sukun, ""))) == [0x643, 0x64E, 0x62A, 0x64E, 0x628, 0x652])
    }

    @Test func aBareLastLetterTakesNoMark() {
        #expect(scalars(Templates.joinEnding("كَتَب", Affix(.unmarked, "وا"))) == [0x643, 0x64E, 0x62A, 0x64E, 0x628, 0x648, 0x627])
    }

    /// A last letter that matches the ending's first only because the mark is
    /// ignored must not merge: بَـ followed by ب is the point.
    @Test func theMergeLooksAtLettersNotAtLettersWithTheirMarks() {
        // "يَقِن" ends in ن (U+0646). As Characters it ends in "ن" alone, and the
        // ending's first Character is "نَ" (with its fatḥa): never equal.
        let stem = "يَقِن"
        let suffix = "ن" + fatha
        #expect(stem.last != suffix.first)
        #expect(scalars(Templates.joinEnding(stem, Affix(.sukun, suffix))).contains(0x651))
    }

    @Test func afterNormTheMarksAreInOrder() {
        let merged = Templates.joinEnding("مُت", Affix(.sukun, "ت" + damma))
        #expect(scalars(Templates.norm(merged)) == [0x645, 0x64F, 0x62A, 0x64F, 0x651])
    }
}

@Suite("Amr opening")
struct AmrOpeningTests {
    private func stem(_ vowel: String) -> String { "1" + sukun + "2" + vowel + "3" }

    /// The waṣl's vowel is the muḍāriʿ's: ḍamma for يَكْتُبُ and يَكْرُمُ.
    @Test func formIOpensWithTheMudariVowelOfItsBab() {
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(damma), bab: .au)) == [0x627, 0x64F])
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(damma), bab: .uu)) == [0x627, 0x64F])
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(kasra), bab: .ai)) == [0x627, 0x650])
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(kasra), bab: .ii)) == [0x627, 0x650])
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(fatha), bab: .aa)) == [0x627, 0x650])
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(fatha), bab: .ia)) == [0x627, 0x650])
    }

    @Test func everyBabHasTheVowelItsMudariHas() {
        for bab in Bab.allCases {
            let opening = Templates.amrOpening(form: .i, stem: stem(String(bab.mudariVowel.scalar)), bab: bab)
            #expect(scalars(opening) == [0x627, bab.mudariVowel == .damma ? 0x64F : 0x650], "\(bab)")
        }
    }

    @Test func aMazeedFormWhoseStemOpensOnASakinTakesKasra() {
        let tenth = "س" + sukun + "ت" + fatha + "1" + sukun + "2" + kasra + "3"
        #expect(scalars(Templates.amrOpening(form: .x, stem: tenth, bab: nil)) == [0x627, 0x650])
    }

    @Test func aStemThatStartsOnAVowelNeedsNothing() {
        let second = "1" + fatha + "2" + shadda + kasra + "3"
        #expect(Templates.amrOpening(form: .ii, stem: second, bab: nil) == "")
    }

    /// Form IV keeps its hamza even where the stem starts on a vowel.
    @Test func formIVOpensWithItsHamza() {
        #expect(scalars(Templates.amrOpening(form: .iv, stem: stem(kasra), bab: nil)) == [0x623, 0x64E])
    }

    /// The second Character of "1ْ2ُ3" is "2ُ", not the sukūn; the sukūn is the
    /// second scalar.
    @Test func theSukunIsFoundAmongTheScalarsNotTheCharacters() {
        let template = stem(damma)
        #expect(Array(template)[1] != Character(sukun))
        #expect(Templates.amrOpening(form: .i, stem: template, bab: .au) != "")
    }

    @Test func aTemplateTooShortToHaveASecondScalarNeedsNothing() {
        #expect(Templates.amrOpening(form: .i, stem: "1", bab: .au) == "")
        #expect(Templates.amrOpening(form: .i, stem: "", bab: nil) == "")
    }

    /// Form I with no bāb recorded gets kasra, as every non-ḍamma bāb does.
    @Test func aFormIWithNoBabTakesKasra() {
        #expect(scalars(Templates.amrOpening(form: .i, stem: stem(damma), bab: nil)) == [0x627, 0x650])
    }
}

@Suite("Long vowels lose their sukūn")
struct UnmarkMaddLettersTests {
    private func unmarked(_ word: String) -> [UInt32] { scalars(Templates.unmarkMaddLetters(word)) }

    @Test func aWawAfterDammaAndAYaaAfterKasra() {
        #expect(unmarked("يُوْصَلُ") == scalars("يُوصَلُ"))
        #expect(unmarked("اِيْقَنْ") == scalars("اِيقَنْ"))
    }

    @Test func anAlifAfterFathaToo() {
        #expect(unmarked("فَاْ") == scalars("فَا"))
    }

    /// يَيْقَنُ is the canary: a yāʾ after a fatḥa is a consonant and keeps its mark.
    @Test func otherPairingsKeepTheirSukun() {
        #expect(unmarked("يَيْقَنُ") == scalars("يَيْقَنُ"))
        #expect(unmarked("يَوْجَلُ") == scalars("يَوْجَلُ"))
        // Kasra before a wāw, ḍamma before a yāʾ: not the pairs.
        #expect(unmarked("اِوْ") == scalars("اِوْ"))
        #expect(unmarked("اُيْ") == scalars("اُيْ"))
    }

    @Test func everyMatchInTheWordGoesAndNothingElse() {
        #expect(unmarked("اُوْجُوْدْ") == scalars("اُوجُودْ"))
    }

    /// Only the sukūn that follows the pair goes. A second one, after the first is
    /// gone, is not behind a pair and stays.
    @Test func aSecondSukunInARowStays() {
        #expect(unmarked("فَاْْ") == scalars("فَاْ"))
    }

    @Test func aWordWithNoneIsUnchanged() {
        #expect(unmarked("كَتَبْتُ") == scalars("كَتَبْتُ"))
        #expect(unmarked("") == [])
    }
}

@Suite("Normalise")
struct NormTests {
    /// Shadda and fatḥa are the pair that matters: NFC puts the fatḥa first.
    @Test func putsTheMarksOfALetterInOrder() {
        let typed = "د" + shadda + fatha
        #expect(scalars(typed) == [0x62F, 0x651, 0x64E])
        #expect(scalars(Templates.norm(typed)) == [0x62F, 0x64E, 0x651])
    }

    @Test func leavesAWordInOrderAlone() {
        let ordered = "د" + fatha + shadda
        #expect(scalars(Templates.norm(ordered)) == scalars(ordered))
    }
}

/// Every word the JS engines produced went through these steps, so none of them
/// may change it. And a long vowel written with a sukūn is put right by the same
/// function that left the finished word alone.
@Suite("Against every corpus word")
struct TemplatesCorpusTests {
    @Test func normLeavesEveryWordAsItIs() throws {
        let words = try corpusWords()
        let changed = words.filter { scalars(Templates.norm($0)) != scalars($0) }
        #expect(!words.isEmpty)
        #expect(changed.isEmpty, "\(changed.prefix(5))")
    }

    @Test func unmarkLeavesEveryWordAsItIs() throws {
        let changed = try corpusWords().filter { scalars(Templates.unmarkMaddLetters($0)) != scalars($0) }
        #expect(changed.isEmpty, "\(changed.prefix(5))")
    }

    /// Mark every long vowel in a word with a sukūn, then take them off: the word
    /// comes back.
    @Test func markingEveryLongVowelAndUnmarkingGivesTheWordBack() throws {
        let pairs: [(Unicode.Scalar, Unicode.Scalar)] = [(Mark.damma, "و"), (Mark.kasra, "ي"), (Mark.fatha, "ا")]
        var marked = 0
        for word in try corpusWords() {
            var withSukun = String.UnicodeScalarView()
            var previous: Unicode.Scalar?
            for scalar in word.unicodeScalars {
                withSukun.append(scalar)
                if let previous, pairs.contains(where: { $0.0 == previous && $0.1 == scalar }) {
                    withSukun.append(Mark.sukun)
                    marked += 1
                }
                previous = scalar
            }
            #expect(scalars(Templates.unmarkMaddLetters(String(withSukun))) == scalars(word), "\(word)")
        }
        #expect(marked > 1000)
    }
}
