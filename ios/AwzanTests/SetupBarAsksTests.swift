// What a setup asks decides whether it can start: only a setup with a live kind can.

import Testing
@testable import Awzan

struct SetupBarAsksTests {
    @Test func onlyASetupWithALiveKindCanStart() {
        #expect(SetupBarAsks.liveKinds(["Form", "Tense", "Who the doer is"]).canStart)
        #expect(SetupBarAsks.liveKinds(["Who the doer is"]).canStart)
        #expect(!SetupBarAsks.nothing("Nothing — widen the selection").canStart)
    }
}
