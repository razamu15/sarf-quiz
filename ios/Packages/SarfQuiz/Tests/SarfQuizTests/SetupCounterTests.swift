// A counter keeps the lexicon and the service it walks with, and can be handed to another task.

import SarfCore
import Testing
@testable import SarfQuiz

/// A counter made from the real lexicon and service.
///
/// Used by: the tests below.
private func counter() throws -> SetupCounter {
    SetupCounter(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
}

@Suite("Setup counters")
struct SetupCounterTests {
    /// The counter walks the lexicon it was made with: the first-open plan's
    /// verbs are 50 sound verbs in forms I, II and X.
    @Test func aCounterKeepsItsLexicon() throws {
        let made = try counter()
        #expect(made.lexicon.candidates(types: [.salim], forms: [.i, .ii, .x]).count == 50)
    }

    /// The counter's words come from the service it was made with: تَنْصُرُ,
    /// نصر in Form I, present, she.
    @Test func aCounterKeepsItsService() throws {
        let made = try counter()
        let nasara = try #require(made.lexicon.root(forKey: "نصر"), "نصر is not in the lexicon")
        let present = ConjugationSpec(root: nasara, form: .i, shape: .mudariMalumRaf)
        #expect(made.conjugation.conjugate(present, slot: .p3fs) == "تَنْصُرُ")
    }

    /// The model hands its counter to a recount that runs off the main actor.
    @Test func aCounterCanBeHandedToAnotherTask() async throws {
        let made = try counter()
        let handedOver = await Task.detached { made }.value
        #expect(handedOver.lexicon.candidates(types: [.salim], forms: [.i, .ii, .x]).count == 50)
    }
}
