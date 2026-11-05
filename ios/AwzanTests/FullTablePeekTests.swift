// The table peek: its heading, the citation then which chart, and the dimmed quiz that goes back when tapped.

import Testing
@testable import Awzan

@MainActor
struct FullTablePeekTests {
    /// The design's own heading, from screenshot 04.
    @Test func theHeadingIsTheCitationThenTheChart() {
        #expect(FullTablePeek.heading(citation: "كَتَبَ يَكْتُبُ", chartLabel: "Form I · muḍāriʿ · majhūl · manṣūb")
            == "كَتَبَ يَكْتُبُ · Form I · muḍāriʿ · majhūl · manṣūb")
    }

    /// The citation stays one Arabic run, ahead of the English, once RunningText cuts the heading.
    @Test func theCitationIsTheHeadingsFirstRun() {
        let heading = FullTablePeek.heading(citation: "قَالَ يَقُولُ", chartLabel: "Form I · amr")
        #expect(RunningText.runs(of: heading).first == RunningTextRun(text: "قَالَ يَقُولُ", isArabic: true))
    }

    /// The dimmed quiz behind the panel answers a tap.
    ///
    /// CHOICE: a test can't tap a view, so this reads the body's type, which names every
    /// gesture in it; the scrim's is the only one. It does not see what the tap calls.
    @Test func theDimmedQuizAnswersATap() {
        #expect(String(reflecting: FullTablePeek.Body.self).contains("TapGesture"))
    }
}
