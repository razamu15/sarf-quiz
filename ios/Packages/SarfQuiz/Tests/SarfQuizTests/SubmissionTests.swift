// What the quiz run hands grade(): the picks as sets, so the order of taps is not part of them.

import Testing
@testable import SarfQuiz

@Suite("Submissions")
struct SubmissionTests {
    /// Tapping تُنْصَرُ then تُنْصَرَ picks the same as the other way round.
    @Test func theOrderOfTapsIsNotPartOfAChoice() {
        #expect(Submission.choice(picked: [.word("تُنْصَرَ"), .word("تُنْصَرُ")])
            == Submission.choice(picked: [.word("تُنْصَرُ"), .word("تُنْصَرَ")]))
    }

    /// On a parse card, neither the order of rows nor the order of chips in a
    /// row is part of what was picked.
    @Test func theOrderOfTapsIsNotPartOfAParse() {
        let sheTappedFirst = Submission.parse(picked: [
            .tense: [.tense(.mudari)],
            .doer: [.pronounSlot(.p3fs), .pronounSlot(.p2ms)],
        ])
        let youTappedFirst = Submission.parse(picked: [
            .doer: [.pronounSlot(.p2ms), .pronounSlot(.p3fs)],
            .tense: [.tense(.mudari)],
        ])
        #expect(sheTappedFirst == youTappedFirst)
    }
}
