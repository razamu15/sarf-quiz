// What the setup bar's closed line says: the count then the live kinds, a note for the kinds not asked, the one line alone when nothing can start, and the words a screen reader hears.

import Testing
@testable import Awzan

struct SetupBarSummaryTests {
    private static let live = SetupBarAsks.liveKinds([.form, .tense, .doer])
    private static let nothing = SetupBarAsks.nothing("Nothing — widen the selection")

    private func summary(
        count: String = "≈ 1,400", countLabel: String = "words",
        asks: SetupBarAsks = SetupBarSummaryTests.live, notAsked: String? = nil
    ) -> SetupBarSummary {
        SetupBarSummary(count: count, countLabel: countLabel, asks: asks, notAsked: notAsked)
    }

    /// Live kinds only: the count, its unit, then each kind, joined by dots, with no note.
    @Test func liveKindsOnlyReadAsTheCountThenTheKinds() {
        let line = summary()
        #expect(line.line == "≈ 1,400 words · Form · Tense · Doer")
        #expect(line.countPhrase == "≈ 1,400 words")
        #expect(line.kindsPhrase == " · Form · Tense · Doer")
        #expect(line.noteText == nil)
    }

    /// The printed line reads each kind's short label and the spoken one its full label.
    @Test func theLineReadsShortLabelsAndTheSpokenLabelFullOnes() {
        let line = summary(notAsked: nil)
        #expect(line.line.contains("Doer") && !line.line.contains("Who the doer can be"))
        #expect(line.spoken(heading: "This setup asks").contains("Who the doer can be"))
        #expect(!line.spoken(heading: "This setup asks").contains("Doer"))
    }

    /// Retired kinds add a note after the line, not inside it, so it survives truncation.
    @Test func retiredKindsAddANoteOutsideTheLine() {
        let line = summary(notAsked: "2 not asked")
        #expect(line.line == "≈ 1,400 words · Form · Tense · Doer")
        #expect(line.noteText == "· 2 not asked")
    }

    /// A single kind has no separator after the count's own.
    @Test func oneKindIsJoinedToTheCountOnly() {
        #expect(summary(asks: .liveKinds([.form])).line == "≈ 1,400 words · Form")
    }

    /// Nothing in scope: the line alone, with no count, no kinds and no note, even if
    /// kinds were retired.
    @Test func nothingInScopeIsTheLineAlone() {
        let line = summary(count: "Nothing", countLabel: "in scope", asks: Self.nothing, notAsked: "5 not asked")
        #expect(line == .blocked(line: "Nothing — widen the selection"))
        #expect(line.line == "Nothing — widen the selection")
        #expect(line.countPhrase == nil)
        #expect(line.kindsPhrase == nil)
        #expect(line.noteText == nil)
    }

    /// A Start that drew no question: the screen passes that line as the nothing line,
    /// and the count, which is still a number, is not shown.
    @Test func aStartThatDrewNothingShowsItsLineInPlaceOfTheCount() {
        let line = summary(asks: .nothing("No question could be drawn — widen the selection"), notAsked: "2 not asked")
        #expect(line.line == "No question could be drawn — widen the selection")
        #expect(line.noteText == nil)
    }

    /// Spoken, the dots become commas and the heading leads; a blocked line is read as is.
    @Test func theSpokenLabelReadsTheHeadingThenEachPart() {
        #expect(summary(notAsked: "2 not asked").spoken(heading: "This setup asks")
            == "This setup asks: ≈ 1,400 words, Form, Tense, Who the doer can be, 2 not asked")
        #expect(summary().spoken(heading: "This setup asks")
            == "This setup asks: ≈ 1,400 words, Form, Tense, Who the doer can be")
        #expect(summary(asks: Self.nothing, notAsked: "2 not asked").spoken(heading: "This setup asks")
            == "Nothing — widen the selection")
    }
}
