// What a setup asks decides whether it can start: only a setup with a live kind can.

import Testing
@testable import Awzan

struct SetupBarAsksTests {
    /// A kind is named twice and both names are kept: the full one is not the short one.
    @Test func aKindKeepsItsFullAndItsShortLabel() {
        #expect(SetupBarAsks.Kind.doer.label == "Who the doer can be")
        #expect(SetupBarAsks.Kind.doer.shortLabel == "Doer")
    }

    @Test func onlyASetupWithALiveKindCanStart() {
        #expect(SetupBarAsks.liveKinds(named: ["Form", "Tense", "Who the doer is"]).canStart)
        #expect(SetupBarAsks.liveKinds(named: ["Who the doer is"]).canStart)
        #expect(!SetupBarAsks.nothing("Nothing — widen the selection").canStart)
    }
}
