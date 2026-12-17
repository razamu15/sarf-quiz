// The welcome screen's intro: its beats in order, the last one staying, and the steps adding up one by one.

import Testing
@testable import Awzan

@Suite("The welcome screen's intro")
struct WelcomeIntroPhaseTests {
    /// Following `next` from the wordmark visits every beat once, in order.
    @Test func theBeatsPlayInOrder() {
        var played: [WelcomeIntroPhase] = []
        var phase: WelcomeIntroPhase? = .logo
        while let shown = phase {
            played.append(shown)
            phase = shown.next
        }
        #expect(played == [.logo, .tagline, .readAVerb, .breakItDown, .learnFromEveryMistake])
        #expect(played == WelcomeIntroPhase.allCases)
    }

    /// Every beat but the last holds for a while and has one after it; the last stays.
    @Test func onlyTheLastStays() {
        for phase in WelcomeIntroPhase.allCases where phase != .learnFromEveryMistake {
            #expect(phase.next != nil)
            #expect((phase.hold ?? .zero) > .zero)
        }
        #expect(WelcomeIntroPhase.learnFromEveryMistake.next == nil)
        #expect(WelcomeIntroPhase.learnFromEveryMistake.hold == nil)
        #expect(WelcomeIntroPhase.readAVerb.hold == .milliseconds(2500))
    }

    /// The header sits in the middle until a step shows; each step joins the ones before it.
    @Test func whatEachBeatShows() {
        #expect(WelcomeIntroPhase.allCases.map(\.headerPlace) == [.middle, .middle, .top, .top, .top])
        #expect(WelcomeIntroPhase.allCases.map(\.showsTagline) == [false, true, true, true, true])
        #expect(WelcomeIntroPhase.allCases.map(\.shownSteps)
                == [[], [], [.readAVerb], [.readAVerb, .breakItDown], WelcomeStep.allCases])
    }

    @Test func theStepsNumbersAndWords() {
        #expect(WelcomeStep.allCases.map(\.number) == [1, 2, 3])
        #expect(WelcomeStep.allCases.map(\.heading)
                == [WelcomeWording.readAVerb, WelcomeWording.breakItDown, WelcomeWording.learnFromEveryMistake])
        #expect(WelcomeStep.allCases.map(\.line)
                == [nil, WelcomeWording.breakItDownLine, WelcomeWording.learnFromEveryMistakeLine])
    }
}
