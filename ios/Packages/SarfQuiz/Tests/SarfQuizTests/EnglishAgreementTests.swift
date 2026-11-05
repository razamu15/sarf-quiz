// How English agrees a verb with each of the fourteen pronouns, typed out.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("English agreement")
struct EnglishAgreementTests {
    /// he was · she was · I was; everyone else were.
    @Test func thePastOfBe() {
        let was: Set<PronounSlot> = [.p3ms, .p3fs, .p1s]
        for slot in PronounSlot.allCases {
            #expect(slot.pastOfBe == (was.contains(slot) ? "was" : "were"), "\(slot)")
        }
    }

    /// I am · he is · she is; everyone else are.
    @Test func thePresentOfBe() {
        let expected: [PronounSlot: String] = [
            .p3ms: "is", .p3md: "are", .p3mp: "are", .p3fs: "is", .p3fd: "are", .p3fp: "are",
            .p2ms: "are", .p2md: "are", .p2mp: "are", .p2fs: "are", .p2fd: "are", .p2fp: "are",
            .p1s: "am", .p1p: "are",
        ]
        #expect(PronounSlot.allCases.count == expected.count)
        for slot in PronounSlot.allCases {
            #expect(slot.presentOfBe == expected[slot], "\(slot)")
        }
    }

    /// he writes · she writes; they two write, I write.
    @Test func onlyHeAndSheTakeTheS() {
        #expect(PronounSlot.allCases.filter(\.presentTakesS) == [.p3ms, .p3fs])
    }
}
