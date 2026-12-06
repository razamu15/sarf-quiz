// A comparison row: when it is drawn as a difference, and what VoiceOver reads for it.

import Testing
@testable import Awzan

struct ComparisonRowTests {
    private func word(_ text: String) -> ComparedWord {
        ComparedWord(clusters: text.map(String.init), differingClusters: nil)
    }

    private func row(left: String?, right: String?, differs: Bool, hint: String = "he") -> ComparisonRow {
        ComparisonRow(id: "3ms", pronoun: "هُوَ", pronounHint: hint,
                      left: left.map(word), right: right.map(word), differs: differs)
    }

    @Test func aRowThatDiffersShowsAsDiffering() {
        #expect(row(left: "يَكْتُبُ", right: "يُكْتَبُ", differs: true).showsAsDiffering)
    }

    @Test func aRowThatIsTheSameDoesNot() {
        #expect(!row(left: "يَكْتُبُ", right: "يَكْتُبُ", differs: false).showsAsDiffering)
    }

    /// A word against nothing counts as a difference, whatever `differs` says.
    @Test func aSideWithNoWordShowsAsDiffering() {
        #expect(row(left: "كَتَبَ", right: nil, differs: false).showsAsDiffering)
        #expect(row(left: nil, right: "اُكْتُبْ", differs: false).showsAsDiffering)
    }

    @Test func theSpokenLabelNamesThePronounAndBothWords() {
        let spoken = row(left: "يَكْتُبُ", right: "يُكْتَبُ", differs: true)
            .spokenLabel(absentWords: "no word", differLabel: "differ", sameLabel: "the same")
        #expect(spoken == "he: يَكْتُبُ, and يُكْتَبُ, differ")
    }

    @Test func aRowThatIsTheSameSaysSo() {
        let spoken = row(left: "يَكْتُبُ", right: "يَكْتُبُ", differs: false)
            .spokenLabel(absentWords: "no word", differLabel: "differ", sameLabel: "the same")
        #expect(spoken == "he: يَكْتُبُ, and يَكْتُبُ, the same")
    }

    @Test func anAbsentSideIsReadAsTheAbsentWords() {
        let spoken = row(left: "كَتَبَ", right: nil, differs: false)
            .spokenLabel(absentWords: "no word", differLabel: "differ", sameLabel: "the same")
        #expect(spoken == "he: كَتَبَ, and no word, differ")
    }

    /// With no English hint, the Arabic pronoun names the row.
    @Test func withoutAHintThePronounNamesTheRow() {
        let spoken = row(left: "كَتَبَ", right: "كَتَبَ", differs: false, hint: "")
            .spokenLabel(absentWords: "no word", differLabel: "differ", sameLabel: "the same")
        #expect(spoken.hasPrefix("هُوَ: "))
    }
}
