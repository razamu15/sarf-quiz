// The stream checks from web-prototype/test/smoke.mjs, ported as they are: a set length is drawn whole, an endless stream keeps going, and every card is complete.

import Testing
@testable import SarfQuiz

@Suite("The question stream, as smoke.mjs checks it") @MainActor
struct QuestionStreamSmokeTests {
    /// smoke.mjs's plan for this block: the first-open verbs and charts, twelve questions.
    private static let plan = RunPools.firstOpenPlan(.identify, length: .fixed(12))

    /// `smoke.mjs`: "fixed quiz delivers the requested count".
    @Test func aFixedQuizDeliversTheRequestedCount() throws {
        let run = try #require(QuizRun.start(
            drawingFrom: try RunPools.walked(Self.plan), as: .custom, recorder: NoHistoryRecorder(),
            random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty }))
        #expect(run.questions.count == 12, "fixed quiz delivers the requested count")
    }

    /// `smoke.mjs`: "endless stream keeps producing (40 pulled)", and "every streamed question is complete":
    /// a kind, a word on the card, and a right answer on every row.
    @Test func anEndlessStreamKeepsProducingCompleteQuestions() throws {
        let pool = try RunPools.walked(Self.plan)
        var stream = QuestionStream(random: SeededRandomSource(seed: 2))
        var drawn: [Question] = []
        while drawn.count < 40, let question = stream.next(from: pool) { drawn.append(question) }
        #expect(drawn.count == 40, "endless stream keeps producing (40 pulled)")
        for question in drawn {
            guard case .word(let text, _) = question.prompt, case .parse(let rows) = question.response else {
                Issue.record("every streamed question is complete: \(question.category) is not a parse card")
                continue
            }
            #expect(question.category == .parse && !text.isEmpty && !rows.isEmpty
                    && rows.allSatisfy { !$0.correctKeys.isEmpty }, "every streamed question is complete")
        }
    }
}
