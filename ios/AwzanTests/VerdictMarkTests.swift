// The ✓ and ✕: which symbol each draws, in which colour, on the answer sheet and elsewhere, and what VoiceOver says.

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

    /// On the answer sheet's verdict a ✓ stays `correct` and a ✕ is `missedVerdict`, so
    /// a miss reads as one there; no ✓ is ever drawn in it.
    @Test func theAnswerSheetsVerdictDrawsAMissInMissedVerdict() {
        #expect(VerdictMark.tick.answerSheetColor == Midad.correct)
        #expect(VerdictMark.cross.answerSheetColor == Midad.missedVerdict)
    }
}
