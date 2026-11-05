// The meter's two weights: how tall each is, and what fills it.

import Testing
@testable import Awzan

struct MeterWeightTests {
    @Test func aLightMeterIsFourPointsOfMutedInk() {
        #expect(MeterWeight.light.height == 4)
        #expect(MeterWeight.light.ink == Midad.inkMuted)
    }

    @Test func aHeavyMeterIsEightPointsOfInk() {
        #expect(MeterWeight.heavy.height == 8)
        #expect(MeterWeight.heavy.ink == Midad.ink)
    }

    /// A low score is information, not a rebuke: no meter is ever red or `wrong`.
    @Test func noMeterIsSignOrWrong() {
        for weight in MeterWeight.allCases {
            #expect(weight.ink != Midad.sign)
            #expect(weight.ink != Midad.wrong)
        }
    }
}
