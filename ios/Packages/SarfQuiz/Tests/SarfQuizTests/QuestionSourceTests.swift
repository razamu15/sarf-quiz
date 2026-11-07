// The three ways a run gets its questions, each keeping what it was made with.

import Testing
@testable import SarfQuiz

@Suite("Question sources")
struct QuestionSourceTests {
    /// A run drawn at the start keeps the rows none of its cards asks.
    @Test func drawnAtTheStartKeepsTheRowsItDropped() {
        guard case .drawnAtStart(let dropped) = QuestionSource.drawnAtStart(droppedForSession: [.voice]) else {
            Issue.record("not drawn at the start")
            return
        }
        #expect(dropped == [.voice])
    }

    /// An endless run keeps its stream, and the stream what it remembers.
    @Test func drawnOneAtATimeKeepsItsStream() throws {
        let recent = RecentQuestion(try QuestionSamples.parseCard())
        let source = QuestionSource.drawnOneAtATime(
            QuestionStream(droppedForSession: [.doer], recentQuestions: [recent], random: SteppingRandomSource()))
        guard case .drawnOneAtATime(let stream) = source else {
            Issue.record("not drawn one at a time")
            return
        }
        #expect(stream.droppedForSession == [.doer])
        #expect(stream.recentQuestions == [recent])
    }

    /// A source can go wherever its run's drawing goes.
    @Test func aSourceIsSendable() {
        let _: any Sendable.Type = QuestionSource.self
    }
}
