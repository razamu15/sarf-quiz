// A compared word: its text and how its clusters are cut into marked and plain runs.

import Testing
@testable import Awzan

struct ComparedWordTests {
    /// يَكْتُبُ is يَ كْ تُ بُ.
    private let clusters = ["يَ", "كْ", "تُ", "بُ"]

    @Test func theTextIsTheClustersJoined() {
        #expect(ComparedWord(clusters: clusters, differingClusters: nil).text == "يَكْتُبُ")
    }

    @Test func aWordThatIsTheSameHasOneUnmarkedRun() {
        #expect(ComparedWord(clusters: clusters, differingClusters: nil).runs == [
            SignRun(text: "يَكْتُبُ", isSign: false),
        ])
    }

    /// Only the third cluster is cut out, ḥaraka and all.
    @Test func theDifferingClustersAreTheirOwnRun() {
        #expect(ComparedWord(clusters: clusters, differingClusters: 2..<3).runs == [
            SignRun(text: "يَكْ", isSign: false), SignRun(text: "تُ", isSign: true), SignRun(text: "بُ", isSign: false),
        ])
    }

    @Test func neighbouringDifferingClustersShareARun() {
        #expect(ComparedWord(clusters: clusters, differingClusters: 0..<3).runs == [
            SignRun(text: "يَكْتُ", isSign: true), SignRun(text: "بُ", isSign: false),
        ])
    }

    /// The shorter of two words may be handed a range that runs past its end.
    @Test func aRangePastTheEndMarksOnlyWhatTheWordHas() {
        #expect(ComparedWord(clusters: ["نَ", "صَ"], differingClusters: 1..<4).runs == [
            SignRun(text: "نَ", isSign: false), SignRun(text: "صَ", isSign: true),
        ])
        #expect(ComparedWord(clusters: ["نَ", "صَ"], differingClusters: 3..<4).runs == [
            SignRun(text: "نَصَ", isSign: false),
        ])
    }

    /// A word on the left with no clusters is still no run, not an empty one.
    @Test func noClustersMakeNoRuns() {
        #expect(ComparedWord(clusters: [], differingClusters: nil).runs.isEmpty)
    }
}
