// The welcome screen's intro: its beats in order, settled last, and what each beat shows.

import Testing
@testable import Awzan

@Suite("The welcome screen's intro")
struct WelcomeIntroPhaseTests {
    /// Following `next` from the wordmark visits every beat once, in order, and ends settled.
    @Test func theBeatsPlayInOrderAndSettleLast() {
        var played: [WelcomeIntroPhase] = []
        var phase: WelcomeIntroPhase? = .logo
        while let shown = phase {
            played.append(shown)
            phase = shown.next
        }
        #expect(played == [.logo, .tagline, .readAVerb, .breakItDown, .learnFromEveryMistake, .settled])
        #expect(played == WelcomeIntroPhase.allCases)
    }

    /// Every beat but settled holds for a while and has one after it; settled stays.
    @Test func onlySettledStays() {
        for phase in WelcomeIntroPhase.allCases where phase != .settled {
            #expect(phase.next != nil)
            #expect((phase.hold ?? .zero) > .zero)
        }
        #expect(WelcomeIntroPhase.settled.next == nil)
        #expect(WelcomeIntroPhase.settled.hold == nil)
        #expect(WelcomeIntroPhase.readAVerb.hold == .milliseconds(2500))
    }

    /// The header sits in the middle until a step shows; each step shows alone, then all three.
    @Test func whatEachBeatShows() {
        #expect(WelcomeIntroPhase.allCases.map(\.headerPlace) == [.middle, .middle, .top, .top, .top, .top])
        #expect(WelcomeIntroPhase.allCases.map(\.showsTagline) == [false, true, true, true, true, true])
        #expect(WelcomeIntroPhase.allCases.map(\.shownSteps)
                == [[], [], [.readAVerb], [.breakItDown], [.learnFromEveryMistake], WelcomeStep.allCases])
    }

    @Test func theStepsNumbersAndWords() {
        #expect(WelcomeStep.allCases.map(\.number) == [1, 2, 3])
        #expect(WelcomeStep.allCases.map(\.heading)
                == [WelcomeWording.readAVerb, WelcomeWording.breakItDown, WelcomeWording.learnFromEveryMistake])
        #expect(WelcomeStep.allCases.map(\.line)
                == [nil, WelcomeWording.breakItDownLine, WelcomeWording.learnFromEveryMistakeLine])
    }
}
