// A mistake in the code that drives a run stops the app, each with its own message; none of the stops is an assertion.

import Foundation
import Testing
@testable import SarfQuiz

@Suite("A mistake driving a run stops the app")
struct QuizRunStopTests {
    /// Every Swift file in `Sources/SarfQuiz/Run`, with its text, found from this file's own path.
    ///
    /// Used by: the test below.
    private static func runSources() throws -> [(name: String, text: String)] {
        var packageRoot = URL(fileURLWithPath: #filePath)
        for _ in 0..<3 { packageRoot.deleteLastPathComponent() }
        let run = packageRoot.appending(path: "Sources/SarfQuiz/Run")
        let names = try FileManager.default.contentsOfDirectory(atPath: run.path)
            .filter { $0.hasSuffix(".swift") }
            .sorted()
        return try names.map { name in
            (name, try String(contentsOf: run.appending(path: name), encoding: .utf8))
        }
    }

    /// An exit test passes for an assertion too, so the exit tests below can't catch one written in a stop's
    /// place; the source is read instead.
    @Test func noStopInTheRunIsAnAssertion() throws {
        let files = try Self.runSources()
        #expect(files.contains { $0.name == "QuizRun+Answering.swift" }, "no Run folder beside this package's tests")
        for file in files {
            #expect(!file.text.contains("assert(") && !file.text.contains("assertionFailure("),
                    "\(file.name) stops with an assertion, which a release build drops")
        }
    }
}

// The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
#if os(macOS)

/// Starts drawing a run from the samples' hand-made pool for `plan`.
///
/// Used by: the start's stop tests.
@MainActor
private func startDrawing(_ plan: QuizPlan, as sessionKind: SessionKind) throws {
    _ = QuizRun.start(drawingFrom: try QuizRunSamples.pool(plan), as: sessionKind, recorder: NoHistoryRecorder(),
                      random: SeededRandomSource(seed: 1), now: { QuizRunSamples.nineThirty })
}

/// A run asking these questions, as Drill these again would.
///
/// Used by: the intents' stop tests.
@MainActor
private func givenRun(_ questions: [Question]) throws -> QuizRun {
    QuizRun.start(asking: questions, from: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan),
                  recorder: NoHistoryRecorder(), now: { QuizRunSamples.nineThirty })
}

/// A run given these questions whose submission is in another mode than its question's, which no intent makes.
///
/// Used by: the stop tests of a submission out of step with its question.
@MainActor
private func runOutOfStep(_ question: Question, submission: Submission) throws -> QuizRun {
    QuizRun(sessionKind: .custom, pool: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan), source: .given,
            questions: [question], currentIndex: 0, submission: submission, answers: [], endedAt: nil,
            recorder: NoHistoryRecorder(), now: { QuizRunSamples.nineThirty })
}

/// The parse sample with its Voice row taken off.
///
/// Used by: aPickInARowTheCardDoesNotAskStops.
private func cardWithoutVoice() throws -> Question {
    let card = try QuestionSamples.parseCard()
    guard case .parse(let rows) = card.response else { throw NotAParseCard() }
    return Question(category: card.category, wordSpec: card.wordSpec, prompt: card.prompt,
                    response: .parse(rows: rows.filter { $0.axis != .voice }), feedback: card.feedback)
}

/// The parse sample is not a parse card. Used by: cardWithoutVoice.
private struct NotAParseCard: Error {}

extension QuizRunStopTests {
    // MARK: Starting

    /// Drill these again asks what it is given; drawing it is a mistake in the caller.
    @Test func drawingTheMissesStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.firstOpenPlan, as: .drillTheMisses)
        }
        #expect(standardError(result).contains("Drill these again asks the questions it is given, and draws none"))
    }

    /// Practice for a set length, with an endless plan.
    @Test func aCustomSessionWithAnEndlessPlanStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.endlessPlan, as: .custom)
        }
        #expect(standardError(result).contains("a custom session has a set length, but its plan is endless"))
    }

    /// A Home drill, with an endless plan.
    @Test func aDrillWithAnEndlessPlanStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.endlessPlan, as: .preset(.salim))
        }
        #expect(standardError(result).contains("a salim session has a set length, but its plan is endless"))
    }

    /// Home's mix of what is covered, with an endless plan.
    @Test func aCoveredMixWithAnEndlessPlanStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.endlessPlan, as: .coveredMix)
        }
        #expect(standardError(result).contains("a coveredMix session has a set length, but its plan is endless"))
    }

    /// A drill of the weak spot, with an endless plan.
    @Test func aWeakSpotDrillWithAnEndlessPlanStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.endlessPlan, as: .drillTheWeakSpot)
        }
        #expect(standardError(result).contains("a drillTheWeakSpot session has a set length, but its plan is endless"))
    }

    /// Practice endless, with a plan of a set length.
    @Test func anEndlessSessionWithASetLengthStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await startDrawing(QuizRunSamples.firstOpenPlan, as: .endless)
        }
        #expect(standardError(result).contains("an endless session's plan has a set length"))
    }

    /// Drill these again shows only after a miss, so asking no questions is a mistake.
    @Test func askingNoQuestionsStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            _ = try await givenRun([])
        }
        #expect(standardError(result).contains("a session was asked to ask no questions"))
    }

    // MARK: Picking and typing in the wrong mode

    @Test func pickingAnOptionOnAParseCardStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await givenRun([try QuestionSamples.parseCard()]).pick(.form(.i))
        }
        #expect(standardError(result).contains("pick(_:) is for a choice question, and this parse question isn't one"))
    }

    @Test func pickingAChipOnAChoiceQuestionStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await givenRun([try QuestionSamples.fromMeaning()]).pick(.form(.i), in: .form)
        }
        #expect(standardError(result).contains("pick(_:in:) is for a parse card, and this fromMeaning question isn't one"))
    }

    @Test func typingOnAParseCardStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await givenRun([try QuestionSamples.parseCard()]).enterText("نَصَرَ")
        }
        #expect(standardError(result).contains("enterText(_:) is for a typed question, and this parse question isn't one"))
    }

    /// The card asks four rows; a pick in the fifth is a mistake.
    @Test func aPickInARowTheCardDoesNotAskStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await givenRun([try cardWithoutVoice()]).pick(.voice(.malum), in: .voice)
        }
        #expect(standardError(result).contains("a pick in the voice row, which the card doesn't ask"))
    }

    // MARK: A submission out of step with its question

    @Test func anOptionPickedIntoAnotherModeStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await runOutOfStep(try QuestionSamples.fromMeaning(), submission: .typed(text: "")).pick(.word("تُنْصَرَ"))
        }
        #expect(standardError(result).contains("the submission is not in the choice question's mode"))
    }

    @Test func aChipPickedIntoAnotherModeStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await runOutOfStep(try QuestionSamples.parseCard(), submission: .choice(picked: []))
                .pick(.form(.i), in: .form)
        }
        #expect(standardError(result).contains("the submission is not in the parse card's mode"))
    }

    @Test func textTypedIntoAnotherModeStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await runOutOfStep(try QuestionSamples.produce(), submission: .parse(picked: [:])).enterText("يَنْصُرَ")
        }
        #expect(standardError(result).contains("the submission is not in the typed question's mode"))
    }

    // MARK: After the question is checked

    @Test func pickingAChipOnceCheckedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await checkedRun([try QuestionSamples.parseCard()]).pick(.form(.i), in: .form)
        }
        #expect(standardError(result).contains("pick(_:in:) after the question on screen was checked"))
    }

    @Test func pickingAnOptionOnceCheckedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await checkedRun([try QuestionSamples.fromMeaning()]).pick(.word("تُنْصَرَ"))
        }
        #expect(standardError(result).contains("pick(_:) after the question on screen was checked"))
    }

    @Test func typingOnceCheckedStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await checkedRun([try QuestionSamples.produce()]).enterText("يَنْصُرَ")
        }
        #expect(standardError(result).contains("enterText(_:) after the question on screen was checked"))
    }

    @Test func checkingTwiceStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await checkedRun([try QuestionSamples.produce()]).check()
        }
        #expect(standardError(result).contains("check() after the question on screen was checked"))
    }

    // MARK: Going on

    @Test func advancingBeforeACheckStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await givenRun([try QuestionSamples.parseCard(), try QuestionSamples.produce()]).advance()
        }
        #expect(standardError(result).contains("advance() before the question on screen was checked"))
    }

    @Test func advancingPastTheLastStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await checkedRun([try QuestionSamples.produce()]).advance()
        }
        #expect(standardError(result).contains("advance() with no next question"))
    }

    // MARK: After the session ended

    @Test func pickingAChipAfterTheEndStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.parseCard()]).pick(.form(.i), in: .form)
        }
        #expect(standardError(result).contains("pick(_:in:) after the session ended"))
    }

    @Test func pickingAnOptionAfterTheEndStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.fromMeaning()]).pick(.word("تُنْصَرَ"))
        }
        #expect(standardError(result).contains("pick(_:) after the session ended"))
    }

    @Test func typingAfterTheEndStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.produce()]).enterText("يَنْصُرَ")
        }
        #expect(standardError(result).contains("enterText(_:) after the session ended"))
    }

    @Test func checkingAfterTheEndStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.produce()]).check()
        }
        #expect(standardError(result).contains("check() after the session ended"))
    }

    @Test func advancingAfterTheEndStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.parseCard(), try QuestionSamples.produce()]).advance()
        }
        #expect(standardError(result).contains("advance() after the session ended"))
    }

    @Test func endingTwiceStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            try await endedRun([try QuestionSamples.produce()]).end(.finished)
        }
        #expect(standardError(result).contains("end(_:) after the session ended"))
    }

    // MARK: Dispatch

    /// Relevance never lists a parse kind; a session of kinds holding one is a mistake in the table.
    @Test func aParseKindStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            var random = SeededRandomSource(seed: 1)
            _ = QuestionDispatch.question(
                from: try QuizRunSamples.pool(QuizRunSamples.firstOpenPlan),
                asking: .questionKinds(live: [QuestionRule(category: .parse, liveRule: .always)], retired: []),
                using: &random)
        }
        #expect(standardError(result).contains("a parse card has parse rows, not a question rule"))
    }
}

/// A run given these questions whose first is answered right and checked.
///
/// Used by: the stop tests after a check.
@MainActor
private func checkedRun(_ questions: [Question]) throws -> QuizRun {
    let run = try givenRun(questions)
    QuizRunSamples.answerRight(run)
    run.check()
    return run
}

/// A run given these questions whose first is answered right and checked, and whose session has ended.
///
/// Used by: the stop tests after the end.
@MainActor
private func endedRun(_ questions: [Question]) throws -> QuizRun {
    let run = try checkedRun(questions)
    run.end(.finished)
    return run
}

#endif
