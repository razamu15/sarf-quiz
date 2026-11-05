// The table peek's heading: the citation, then which chart.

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
}
