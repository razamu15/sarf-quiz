// The ✓ and ✕: which symbol each draws, in which colour, and what VoiceOver says.

import Testing
@testable import Awzan

struct VerdictMarkTests {
    @Test func theTickIsACheckmarkInCorrect() {
        #expect(VerdictMark.tick.symbolName == "checkmark")
        #expect(VerdictMark.tick.color == Midad.correct)
        #expect(VerdictMark.tick.accessibilityName == "correct")
    }

    /// The cross is `wrong`, a neutral ink: red belongs to the sign.
    @Test func theCrossIsAnXmarkInWrong() {
        #expect(VerdictMark.cross.symbolName == "xmark")
        #expect(VerdictMark.cross.color == Midad.wrong)
        #expect(VerdictMark.cross.accessibilityName == "wrong")
    }
}
