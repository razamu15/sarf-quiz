// A stream's next question: none of the last 30 again, dry after 250 failures, and a parse row dropped only where no word fits.

import Testing
@testable import SarfQuiz

/// Up to `count` questions from one stream, stopping at the first nil.
///
/// Used by: the tests below.
private func drawn(_ count: Int, from pool: WordPool, by stream: inout QuestionStream) -> [Question] {
    var questions: [Question] = []
    while questions.count < count, let question = stream.next(from: pool) { questions.append(question) }
    return questions
}

@Suite("A stream's next question")
struct QuestionStreamNextTests {
    /// A new stream has asked nothing and dropped nothing, and draws from the source it is handed.
    @Test func aNewStreamHasAskedNothingAndDroppedNothing() {
        var source = SteppingRandomSource()
        let firstNumber = source.next()
        var stream = QuestionStream(random: SteppingRandomSource())
        #expect(stream.droppedForSession.isEmpty)
        #expect(stream.recentQuestions.isEmpty)
        #expect(stream.random.next() == firstNumber)
    }

    /// Each question handed out is remembered, oldest first, and only the last 30 are kept.
    @Test func itRemembersTheLastThirty() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        var stream = QuestionStream(random: SeededRandomSource(seed: 1))
        let first = drawn(2, from: pool, by: &stream)
        #expect(stream.recentQuestions == first.map(RecentQuestion.init))
        let rest = drawn(38, from: pool, by: &stream)
        #expect(rest.count == 38)
        #expect(stream.recentQuestions == (first + rest).suffix(30).map(RecentQuestion.init))
    }

    /// No question matches one of the 30 before it, over a long endless session of every kind.
    @Test(arguments: [QuizType.identify, .produce, .fromMeaning, .derived])
    func noQuestionMatchesOneOfTheThirtyBeforeIt(quizType: QuizType) throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(quizType, length: .endless))
        var stream = QuestionStream(random: SeededRandomSource(seed: 2))
        let questions = drawn(200, from: pool, by: &stream)
        #expect(questions.count == 200)
        for (index, question) in questions.enumerated() {
            let before = questions[max(0, index - 30)..<index].map(RecentQuestion.init)
            #expect(!before.contains(RecentQuestion(question)), "question \(index) repeats one of the 30 before it")
        }
    }

    /// Write the word asks for a cell, so an endless session goes on well past the 14 slots of a chart.
    @Test func anEndlessWriteTheWordSessionGoesPastFourteen() throws {
        let pool = try RunPools.walked(RunPools.firstOpenPlan(.produce, length: .endless))
        var stream = QuestionStream(random: SeededRandomSource(seed: 4))
        #expect(drawn(100, from: pool, by: &stream).count == 100)
    }

    /// A pool of 13 words gives each once, then runs dry: its failures were repeats, so no row is dropped.
    @Test func aPoolOfRepeatsRunsDryAndDropsNothing() throws {
        let pool = try RunPools.nasaraInThePast(length: .endless)
        var stream = QuestionStream(random: SeededRandomSource(seed: 6))
        let questions = drawn(20, from: pool, by: &stream)
        let words = questions.compactMap { question -> String? in
            guard case .word(let text, _) = question.prompt else { return nil }
            return text
        }
        #expect(questions.count == 13)
        #expect(Set(words).count == 13)
        #expect(stream.next(from: pool) == nil)
        #expect(stream.droppedForSession.isEmpty)
    }

    /// A repeat is one failure of the 250, so the 13-word pool gives all 13, whatever the seed. Once 12 are out
    /// about one draw in 14 finds the last, so 20 repeats in a row come about once in four seeds, 50 about once
    /// in a hundred, and 250 next to never.
    @Test func aPoolOfRepeatsGivesEveryWordWhateverTheSeed() throws {
        let pool = try RunPools.nasaraInThePast(length: .endless)
        for seed in UInt64(0)..<100 {
            var stream = QuestionStream(random: SeededRandomSource(seed: seed))
            #expect(drawn(13, from: pool, by: &stream).count == 13, "seed \(seed) ran dry early")
        }
    }

    /// No word fits Voice and the doer together: after 250 draws Voice is dropped, the card asks the rest,
    /// and relevance retires Voice for the session.
    @Test func aRowNoWordFitsIsDroppedAndTheCardAsksTheRest() throws {
        let pool = try RunPools.voiceNoWordHas(length: .endless)
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
            Issue.record("not a parse card")
            return
        }
        #expect(live.map(\.axis).contains(.voice))
        var stream = QuestionStream(random: SeededRandomSource(seed: 8))
        let next = stream.next(from: pool)
        let question = try #require(next)
        guard case .parse(let rows) = question.response else {
            Issue.record("not a parse card")
            return
        }
        #expect(stream.droppedForSession == [.voice])
        #expect(rows.map(\.axis) == live.map(\.axis).filter { $0 != .voice })
        let afterTheDrop = Relevance(of: pool, droppedForSession: stream.droppedForSession)
        #expect(afterTheDrop.retired.contains(RetiredRule(judgementCategory: .voice, reason: .noWordFitsEveryRow)))
    }

    /// Draws that fail only now and then drop nothing: only 250 failures in a row do. In this pool about one
    /// draw in 15 finds a word that fits every row, so 20 failures in a row come about once in four questions,
    /// and 250 next to never.
    @Test func aRowIsKeptWhileSomeDrawsStillFindAWord() throws {
        let pool = try RunPools.voiceNoWordHas(length: .endless, nasaraEvery: 1_200)
        var stream = QuestionStream(random: SeededRandomSource(seed: 9))
        let questions = drawn(20, from: pool, by: &stream)
        #expect(questions.count == 20)
        #expect(stream.droppedForSession.isEmpty)
        for question in questions {
            guard case .parse(let rows) = question.response else {
                Issue.record("not a parse card")
                return
            }
            #expect(rows.map(\.axis).contains(.voice))
        }
    }

    /// When leaving out no one row's requirement lets a word through, nothing is dropped and the pool is dry.
    @Test func noRowIsDroppedWhenDroppingOneWouldNotHelp() throws {
        let pool = try RunPools.empty(.identify, length: .endless)
        var stream = QuestionStream(random: SeededRandomSource(seed: 10))
        #expect(stream.next(from: pool) == nil)
        #expect(stream.droppedForSession.isEmpty)
    }

    /// A session of kinds has no row to drop: a pool that gives none of them is dry.
    @Test(arguments: [QuizType.produce, .fromMeaning, .derived])
    func aSessionOfKindsDropsNothing(quizType: QuizType) throws {
        let pool = try RunPools.empty(quizType, length: .endless)
        var stream = QuestionStream(random: SeededRandomSource(seed: 10))
        #expect(stream.next(from: pool) == nil)
        #expect(stream.droppedForSession.isEmpty)
    }

    /// The same seed gives the same questions, in the same order.
    @Test func aSeededStreamGivesTheSameQuestionsTwice() throws {
        let pool = try RunPools.walked(QuizRunSamples.firstOpenPlan)
        var first = QuestionStream(random: SeededRandomSource(seed: 12))
        var second = QuestionStream(random: SeededRandomSource(seed: 12))
        #expect(drawn(20, from: pool, by: &first) == drawn(20, from: pool, by: &second))
    }
}
