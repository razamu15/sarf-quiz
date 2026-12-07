// Tests for SpellingDifference: every wrong ḥaraka when the letters line up, the first place they part when they don't.

import Testing
@testable import SarfCore

@Suite("SpellingDifference.between")
struct SpellingDifferenceTests {
    @Test func theSameWordIsNil() {
        #expect(SpellingDifference.between("يَنْصُرَ", "يَنْصُرَ") == nil)
        #expect(SpellingDifference.between("", "") == nil)
    }

    /// Shadda-then-fatha and fatha-then-shadda are the same letter.
    @Test func marksInAnotherOrderAreTheSame() {
        #expect(SpellingDifference.between("عَل\u{0651}\u{064E}مَ", "عَل\u{064E}\u{0651}مَ") == nil)
    }

    /// One wrong ḥaraka marks that one letter, as before.
    @Test func oneWrongHarakaIsOneLetter() {
        #expect(SpellingDifference.between("يَنْصُرُ", "يَنْصُرَ") == .harakat(at: [3]))
        #expect(SpellingDifference.between("يَنْصِرَ", "يَنْصُرَ") == .harakat(at: [2]))
    }

    /// Every wrong ḥaraka is a letter of its own, however far apart.
    @Test func everyWrongHarakaIsMarked() {
        #expect(SpellingDifference.between("يَنْصِرُ", "يَنْصُرَ") == .harakat(at: [2, 3]))
        #expect(SpellingDifference.between("يُنْصِرُ", "يَنْصُرَ") == .harakat(at: [0, 2, 3]))
        #expect(SpellingDifference.between("تُنْصِرَانَ", "تُنْصَرَانِ") == .harakat(at: [2, 5]))
    }

    /// A letter with no ḥaraka differs from the same letter with one: a bare word marks
    /// every letter that should carry a mark.
    @Test func aMissingHarakaIsMarked() {
        #expect(SpellingDifference.between("يَنْصُر", "يَنْصُرَ") == .harakat(at: [3]))
        #expect(SpellingDifference.between("ينصر", "يَنْصُرَ") == .harakat(at: [0, 1, 2, 3]))
    }

    /// A mark on a letter that takes none: a fatḥa or a sukūn on a long vowel.
    @Test func anExtraHarakaIsMarked() {
        #expect(SpellingDifference.between("قَاَلَ", "قَالَ") == .harakat(at: [1]))
        #expect(SpellingDifference.between("يَدْعُوْ", "يَدْعُو") == .harakat(at: [3]))
    }

    /// The shadda and the vowel on one letter are marked together, whichever is wrong.
    @Test func aShaddaLetterIsMarkedWhole() {
        #expect(SpellingDifference.between("عَلِّمَ", "عَلَّمَ") == .harakat(at: [1]))
        #expect(SpellingDifference.between("عَلَمَ", "عَلَّمَ") == .harakat(at: [1]))
        #expect(SpellingDifference.between("عَلَّمَ", "عَلَمَ") == .harakat(at: [1]))
        #expect(SpellingDifference.between("عَلُّمُ", "عَلَّمَ") == .harakat(at: [1, 2]))
    }

    /// Tanwīn is a mark on its letter. Tanwīn fatḥ written with its alif adds a letter.
    @Test func tanwinIsAMarkUnlessItBringsAnAlif() {
        #expect(SpellingDifference.between("نَصَرٌ", "نَصَرَ") == .harakat(at: [2]))
        #expect(SpellingDifference.between("نَصَرًا", "نَصَرَ") == .letters(firstAt: 2))
    }

    /// A letter short, a letter more, or another letter: only where they first part.
    @Test func lettersThatDifferGiveOnlyTheFirstPlace() {
        #expect(SpellingDifference.between("نَصَرَ", "نَصَرَتْ") == .letters(firstAt: 3))
        #expect(SpellingDifference.between("يَنْصُرُوا", "يَنْصُرُ") == .letters(firstAt: 4))
        #expect(SpellingDifference.between("سَئَلَ", "سَأَلَ") == .letters(firstAt: 1))
        #expect(SpellingDifference.between("اَكَلَ", "أَكَلَ") == .letters(firstAt: 0))
    }

    /// A wrong ḥaraka before the letters part is where they first part, and nothing after it is marked.
    @Test func aHarakaBeforeTheLettersPartIsTheFirstPlace() {
        #expect(SpellingDifference.between("يَنْصِرُوا", "يَنْصُرُ") == .letters(firstAt: 2))
    }

    @Test func theClustersKnownToDiffer() {
        #expect(SpellingDifference.harakat(at: [2, 3]).clustersKnownToDiffer == [2, 3])
        #expect(SpellingDifference.letters(firstAt: 3).clustersKnownToDiffer == [3])
    }

    /// The first marked letter is always where grade() says the answer diverged.
    @Test func theFirstKnownLetterIsWhereItDiverged() {
        let pairs = [("يَنْصِرُ", "يَنْصُرَ"), ("ينصر", "يَنْصُرَ"), ("نَصَرَ", "نَصَرَتْ"), ("يَنْصِرُوا", "يَنْصُرُ")]
        for (written, right) in pairs {
            let difference = SpellingDifference.between(written, right)
            #expect(difference?.clustersKnownToDiffer.min() == ArabicText.firstDifferingCluster(written, right),
                    "\(written)")
        }
    }
}
