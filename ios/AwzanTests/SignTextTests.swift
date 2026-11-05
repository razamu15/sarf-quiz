// Which letters SignText colours: whole grapheme clusters, by their place in the text.

import Testing
@testable import Awzan

struct SignTextTests {
    private func runs(_ text: String, _ marking: Set<Int>) -> [SignRun] {
        SignText.runs(of: text, marking: marking)
    }

    @Test func nothingMarkedIsOnePlainRun() {
        #expect(runs("تَنْصُرُ", []) == [SignRun(text: "تَنْصُرُ", isSign: false)])
    }

    /// يَظْهَرَ against يَظْهَرُ diverges at the fourth cluster: the رَ, with its ḥaraka.
    @Test func aClusterIsMarkedWithItsMarks() {
        #expect(runs("يَظْهَرُ", [3]) == [
            SignRun(text: "يَظْهَ", isSign: false),
            SignRun(text: "رُ", isSign: true),
        ])
    }

    /// A shadda and a ḥaraka on one letter stay on that letter: لِّ is one cluster.
    @Test func aShaddaAndItsHarakaStayWithTheirLetter() {
        #expect(runs("يُعَلِّمُ", [2]) == [
            SignRun(text: "يُعَ", isSign: false),
            SignRun(text: "لِّ", isSign: true),
            SignRun(text: "مُ", isSign: false),
        ])
    }

    /// The governing particle: its two clusters join into one run, and the space after
    /// it stays plain.
    @Test func neighbouringMarkedClustersJoin() {
        #expect(runs("لَمْ يُعَلِّمَا", [0, 1]) == [
            SignRun(text: "لَمْ", isSign: true),
            SignRun(text: " يُعَلِّمَا", isSign: false),
        ])
    }

    /// The affixes of تَنْصُرُ: the prefix and the last letter, apart.
    @Test func separateClustersMakeSeparateRuns() {
        #expect(runs("تَنْصُرُ", [0, 3]) == [
            SignRun(text: "تَ", isSign: true),
            SignRun(text: "نْصُ", isSign: false),
            SignRun(text: "رُ", isSign: true),
        ])
    }

    /// One divergence index is passed to both lines of a diff; the shorter word has
    /// no cluster there and stays plain.
    @Test func aClusterPastTheEndMarksNothing() {
        #expect(runs("نَصَرَ", [3]) == [SignRun(text: "نَصَرَ", isSign: false)])
    }

    @Test func theRunsPutTheTextBackTogether() {
        let text = "لَمْ يَتَعَلَّمْنَ"
        #expect(runs(text, [0, 4, 7]).map(\.text).joined() == text)
    }
}
