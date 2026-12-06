// Tests for ClusterDifference: the differing letters of two words, for the Tables comparison.

import Testing
@testable import SarfCore

@Suite("ClusterDifference.between")
struct ClusterDifferenceTests {
    @Test func theSameWordIsNil() {
        #expect(ClusterDifference.between("نَصَرَ", "نَصَرَ") == nil)
        #expect(ClusterDifference.between("", "") == nil)
    }

    /// Marks in another order are the same letter, so the words are the same.
    @Test func marksInAnotherOrderAreTheSameWord() {
        #expect(ClusterDifference.between("ق\u{0651}\u{064E}", "ق\u{064E}\u{0651}") == nil)
    }

    /// manṣūb beside majzūm: only the last letter.
    @Test func onlyTheLastLetterDiffers() {
        let difference = ClusterDifference.between("يَكْتُبَ", "يَكْتُبْ")
        #expect(difference == ClusterDifference(left: 3..<4, right: 3..<4))
    }

    /// maʿrūf beside majhūl: the first and the third letter, and what lies between.
    @Test func theRunSpansFromTheFirstToTheLastDifference() {
        // كَتَبَ  كُتِبَ: كَ/كُ and تَ/تِ differ, بَ is shared.
        #expect(ClusterDifference.between("كَتَبَ", "كُتِبَ") == ClusterDifference(left: 0..<2, right: 0..<2))
    }

    /// A shadda belongs to its letter: Form I beside Form II marks the one letter.
    @Test func aShaddaIsPartOfItsLetter() {
        // كَتَبَ  كَتَّبَ
        #expect(ClusterDifference.between("كَتَبَ", "كَتَّبَ") == ClusterDifference(left: 1..<2, right: 1..<2))
    }

    /// One word only adds letters: that side's run has them, the other's is empty.
    @Test func addedLettersLeaveTheOtherSideEmpty() {
        // كَتَبَ  كَتَبَتْ
        #expect(ClusterDifference.between("كَتَبَ", "كَتَبَتْ") == ClusterDifference(left: 3..<3, right: 3..<4))
        #expect(ClusterDifference.between("كَتَبَتْ", "كَتَبَ") == ClusterDifference(left: 3..<4, right: 3..<3))
        #expect(ClusterDifference.between("", "نَ") == ClusterDifference(left: 0..<0, right: 0..<1))
    }

    /// The command beside the majzūm: the prefix is replaced.
    @Test func aReplacedStartIsMarked() {
        // يَكْتُبْ  اُكْتُبْ
        #expect(ClusterDifference.between("يَكْتُبْ", "اُكْتُبْ") == ClusterDifference(left: 0..<1, right: 0..<1))
    }

    /// The common start and end never overlap, even when a letter repeats.
    @Test func theCommonStartAndEndNeverOverlap() {
        #expect(ClusterDifference.between("كَكَ", "كَكَكَ") == ClusterDifference(left: 2..<2, right: 2..<3))
        #expect(ClusterDifference.between("مَدَّ", "مَدَدْتُ") == ClusterDifference(left: 1..<2, right: 1..<4))
    }

    @Test func wordsWithNothingInCommonDifferThroughout() {
        #expect(ClusterDifference.between("نَصَرَ", "كَتَبَ") == ClusterDifference(left: 0..<3, right: 0..<3))
    }

    /// Every range lies inside its word, and trimming them leaves the same letters
    /// on both sides.
    @Test func trimmingTheRunsLeavesTheSameLetters() throws {
        let pairs = [("يَكْتُبُونَ", "يَكْتُبُوا"), ("قَالَ", "قِيلَ"), ("رَمَى", "رُمِيَ"), ("مَدَّ", "مَدَدْنَ")]
        for (left, right) in pairs {
            let difference = try #require(ClusterDifference.between(left, right))
            var a = ArabicText.clusters(left)
            var b = ArabicText.clusters(right)
            a.removeSubrange(difference.left)
            b.removeSubrange(difference.right)
            #expect(a == b, "\(left) \(right)")
        }
    }
}
