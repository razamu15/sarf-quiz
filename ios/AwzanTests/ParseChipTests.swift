// A parse chip's state before Check, worked out from whether it is picked.

import Testing
@testable import Awzan

struct ParseChipTests {
    @Test func aChipIsPickedOrUntouchedBeforeCheck() {
        let she = ChipLabel(english: "she", arabic: "هِيَ")
        #expect(ParseChip(she, isPicked: true) {}.state == .picked)
        #expect(ParseChip(she, isPicked: false) {}.state == .untouched)
    }
}
