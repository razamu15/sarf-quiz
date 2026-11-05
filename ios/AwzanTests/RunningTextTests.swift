// Where RunningText finds the Arabic in an English sentence: whole runs, with the spaces between Arabic words inside them.

import Testing
@testable import Awzan

struct RunningTextTests {
    private func runs(_ text: String) -> [RunningTextRun] {
        RunningText.runs(of: text)
    }

    private func arabic(_ text: String) -> RunningTextRun { RunningTextRun(text: text, isArabic: true) }
    private func english(_ text: String) -> RunningTextRun { RunningTextRun(text: text, isArabic: false) }

    @Test func englishAloneIsOnePlainRun() {
        #expect(runs("It diverges at letter 4.") == [english("It diverges at letter 4.")])
    }

    @Test func nothingIsNoRuns() {
        #expect(runs("") == [])
    }

    /// The sheet's explanation of تَنْصُرُ starts with the word, so it starts with a run.
    @Test func aSentenceThatStartsWithArabicStartsWithItsRun() {
        #expect(runs("تَنْصُرُ is فِعْل مُضَارِع, Form I") == [
            arabic("تَنْصُرُ"), english(" is "), arabic("فِعْل مُضَارِع"), english(", Form I"),
        ])
    }

    /// فِعْل مُضَارِع مَعْلُوم مَرْفُوع is one phrase, so it is one run.
    @Test func arabicWordsWithSpacesBetweenThemAreOneRun() {
        #expect(runs("is فِعْل مُضَارِع مَعْلُوم مَرْفُوع.") == [
            english("is "), arabic("فِعْل مُضَارِع مَعْلُوم مَرْفُوع"), english("."),
        ])
    }

    /// A dash between two Arabic phrases is not Arabic, so the two stay apart and keep
    /// their order: يُكْتَبُوا, then فِعْل مُضَارِع.
    @Test func aDashBetweenArabicPhrasesKeepsThemApart() {
        #expect(runs("يُكْتَبُوا — فِعْل مُضَارِع") == [
            arabic("يُكْتَبُوا"), english(" — "), arabic("فِعْل مُضَارِع"),
        ])
    }

    /// The Arabic comma is Arabic, so هِيَ، أَنْتَ is one run.
    @Test func theArabicCommaStaysInsideTheRun() {
        #expect(runs("serves هِيَ، أَنْتَ alike") == [english("serves "), arabic("هِيَ، أَنْتَ"), english(" alike")])
    }

    /// The spaces before and after a run belong to the English around it.
    @Test func theSpacesAroundARunStayWithTheEnglish() {
        #expect(runs("both هِيَ and أَنْتَ") == [english("both "), arabic("هِيَ"), english(" and "), arabic("أَنْتَ")])
    }

    /// A shadda and a ḥaraka are Arabic too: لِّ stays whole, and so does the tatweel in تـ.
    @Test func marksAndTheTatweelAreArabic() {
        #expect(runs("The تـ prefix of يُعَلِّمُ") == [
            english("The "), arabic("تـ"), english(" prefix of "), arabic("يُعَلِّمُ"),
        ])
    }

    @Test func arabicAloneIsOneRun() {
        #expect(runs("نَصَرَ يَنْصُرُ") == [arabic("نَصَرَ يَنْصُرُ")])
    }

    @Test func theRunsPutTheTextBackTogether() {
        let text = "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike."
        #expect(runs(text).map(\.text).joined() == text)
    }
}
