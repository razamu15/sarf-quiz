// The words on every guide card: Next, Done on the last step, Skip, and the step count.

import Testing
@testable import Awzan

@Suite("Guide card words")
struct GuideWordingTests {
    @Test func theCardsWords() {
        #expect(GuideWording.next == "Next")
        #expect(GuideWording.done == "Done")
        #expect(GuideWording.skip == "Skip")
        #expect(GuideWording.stepCount(3, of: 4) == "3 of 4")
        #expect(GuideWording.stepCount(7, of: 7) == "7 of 7")
    }
}
