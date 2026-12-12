// The stats segment's model over hand-built history: the tiles, the map, the pronoun chart, the weak spots and their reset.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("Stats model")
struct StatsModelTests {
    private let now = StatsRig.now

    /// `count` parse cards of تَنْصُرُ, the doer row wrong on the first `wrong` of them.
    ///
    /// Used by: the tests below.
    private func cards(_ count: Int, wrong: Int, at time: Date) -> [HandBuiltAnswer] {
        (0..<count).map { HandBuiltAnswer.parseCard(at: time, wrong: $0 < wrong ? [.doer] : []) }
    }

    // MARK: The whole segment

    @Test func noHistoryIsOneWordedCardAndNoDrill() async throws {
        let history = try HandBuiltHistory()
        let rig = try StatsRig(container: history.container)
        #expect(rig.model.load == .loading)
        await rig.model.reload()
        #expect(rig.model.load == .noHistory)
        #expect(rig.model.worstSpotDrill == nil)
        #expect(rig.model.drillLine == nil)
    }

    @Test func aFailedReadSaysSo() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: cards(1, wrong: 0, at: now))
        let rig = try StatsRig(container: history.container, failingRead: true)
        await rig.model.reload()
        #expect(rig.model.load == .failed)
    }

    // MARK: The overview

    /// Two sessions on two days: three cards, so 3 questions, over fifteen rows, fourteen right.
    @Test func theTilesWordTheOverview() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now - 86_400, answers: cards(1, wrong: 0, at: now - 86_400))
        try history.saveSession(.preset(.salim), startedAt: now, answers: cards(2, wrong: 1, at: now))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().overviewTiles == [
            StatTile("2", caption: "quizzes"),
            StatTile("3", caption: "questions"),
            StatTile("93%", caption: "accuracy"),
        ])
    }

    /// With no answer there is no accuracy: the tile says so in faint ink, never 0%.
    @Test func noAnswerIsAnAbsentAccuracyNeverZero() throws {
        let empty = StatsSnapshot(verdictRows: [], questionCount: 0, sessionStarts: [],
                                  latestMistakeReadings: [], calendar: try LocalClock.calendar(LocalClock.utc))
        let figures = StatsModel.Figures(snapshot: empty, countedFrom: nil)
        #expect(figures.overallAccuracy == nil)
        #expect(figures.overviewTiles == [
            StatTile("0", caption: "quizzes"),
            StatTile("0", caption: "questions"),
            .absent("—", caption: "accuracy"),
        ])
    }

    @Test func oneOfEachIsWordedInTheSingular() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: [.one(.produce, true, at: now)])
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().overviewTiles == [
            StatTile("1", caption: "quiz"),
            StatTile("1", caption: "question"),
            StatTile("100%", caption: "accuracy"),
        ])
    }

    // MARK: The map

    /// Voice on Form II 2 of 10 and tense on Form II 1 of 3: one column, a row each in
    /// the glossary's order, tense too few to weigh and voice at 20.
    @Test func theMapHasARowPerKindAndAColumnPerForm() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .voice, correct: 2, of: 10, at: now)
                             + HandBuiltRow.tally(wrote, .identify, .tense, correct: 1, of: 3, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.mapColumns == ["II"])
        #expect(figures.mapRows(doerRowName: .pronoun) == [
            AccuracyMap.Row(label: "Tense", cells: [.tooFew(spoken: "Tense in Form II: only 3 answers")]),
            AccuracyMap.Row(label: "Voice", cells: [.measured(fraction: 0.2, percentText: "20",
                                                              spoken: "Voice in Form II: 20%, 2 of 10 right")]),
        ])
    }

    /// A form with no answer for one kind of question is a blank square in that row.
    @Test func aKindWithNoAnswerInAFormIsBlank() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .voice, correct: 5, of: 10, at: now)
                             + HandBuiltRow.tally(try SampleWords.wrote(.i), .identify, .tense, correct: 9, of: 10, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.mapColumns == ["I", "II"])
        #expect(figures.mapRows(doerRowName: .pronoun).map(\.label) == ["Tense", "Voice"])
        #expect(figures.mapRows(doerRowName: .pronoun)[0].cells[1] == .unanswered)
        #expect(figures.mapRows(doerRowName: .pronoun)[1].cells[0] == .unanswered)
    }

    /// A row saved under a form this version doesn't know is a line under the map, never a square.
    @Test func anAnswerFromAnOlderVersionIsALineNeverASquare() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .tense, correct: 1, of: 3, at: now),
                             startedAt: now)
        let olderRow = try #require(try history.context.fetch(FetchDescriptor<SavedVerdict>()).first { !$0.isCorrect })
        olderRow.form = "XI"
        try history.context.save()
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().weakSpotsUnknownLine == "1 answer from an older version isn't shown.")
        #expect(try rig.figures().mapColumns == ["II"])
    }

    // MARK: The pronoun chart

    /// Ten cards of تَنْصُرُ, three with the doer wrong: she is 70%, every other pronoun
    /// blank, and the 1st person has no dual.
    @Test func thePronounChartCountsTheDoerRowsByPronoun() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: cards(10, wrong: 3, at: now))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let rows = try rig.figures().pronounRows
        #expect(rows.map(\.label) == ["3rd m", "3rd f", "2nd m", "2nd f", "1st"])
        let she = try #require(rows[1].squares[0])
        #expect(she.arabic == "هِيَ")
        #expect(she.cell == .measured(fraction: 0.7, percentText: "70%", spoken: "she: 70%, 7 of 10 right"))
        #expect(rows[0].squares.allSatisfy { $0?.cell == .unanswered })
        #expect(rows[4].squares[1] == nil)
        #expect(try rig.figures().pronounChartEmptyLine == nil)
    }

    /// With no doer row answered the chart is a line of words.
    @Test func noDoerRowIsALine() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: [.one(.produce, true, at: now)])
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().pronounChartEmptyLine == "Break down the word's doer row fills this in.")
    }

    // MARK: Weak spots

    /// Voice on Form II with nine answers is no weak spot; the tenth makes it one.
    @Test func aWeakSpotNeedsTenAnswers() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .voice, correct: 2, of: 9, at: now), startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().weakSpots.rows.isEmpty)
        #expect(try rig.figures().weakSpotsEmptyLine
                == "A square fills in once one kind of question has 10 answers in one form.")
        #expect(rig.model.worstSpotDrill == nil)

        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .voice, correct: 0, of: 1, at: now), startedAt: now)
        await rig.model.reload()
        let spots = try rig.figures().weakSpots.rows
        #expect(spots.map(\.judgementCategoryInForm) == [JudgementCategoryInForm(judgementCategory: .voice, form: .ii)])
        #expect(spots.map(\.accuracy) == [Accuracy(correct: 2, answered: 10)])
        #expect(try rig.figures().weakSpotsEmptyLine == nil)
        #expect(rig.model.worstSpotDrill == .canStart)
        #expect(rig.model.drillLine == "Drills Voice · Form II, the weakest.")
    }

    /// Twelve wrong answers before a reset count for nothing; ten after it do.
    @Test func weakSpotsCountOnlyAnswersSinceTheReset() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .tense, correct: 0, of: 12, at: now - 7_200),
                             startedAt: now - 7_200)
        let rig = try StatsRig(container: history.container)
        rig.reset.reset(at: now - 3_600)
        await rig.model.reload()
        #expect(try rig.figures().weakSpots.rows.isEmpty)
        #expect(try rig.figures().mapRows(doerRowName: .pronoun).isEmpty)
        #expect(try rig.figures().countingLine == "Counting answers since 4 Nov at 20:31.")

        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .tense, correct: 3, of: 10, at: now - 60),
                             startedAt: now - 60)
        await rig.model.reload()
        #expect(try rig.figures().weakSpots.rows.map(\.accuracy) == [Accuracy(correct: 3, answered: 10)])
    }

    /// Reset stores now and counts the weak spots and mistakes again from the read
    /// already made; the totals do not change.
    @Test func resetStoresNowAndChangesNoTotal() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .voice, correct: 1, of: 10,
                                                at: now - 60),
                             startedAt: now - 60)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let before = try rig.figures()
        #expect(before.weakSpots.rows.count == 1)

        rig.model.askToResetWeakSpots()
        #expect(rig.model.isAskingToResetWeakSpots)
        rig.model.confirmResetWeakSpots()
        #expect(!rig.model.isAskingToResetWeakSpots)
        #expect(rig.reset.countFrom == now)
        let after = try rig.figures()
        #expect(after.weakSpots.rows.isEmpty)
        #expect(after.map.cells.isEmpty && after.doerBySlot.cells.isEmpty)
        #expect(after.countedFrom == now)
        #expect(after.overviewTiles == before.overviewTiles)
        // Before the reset the nine unreadable answers with a mistake were counted; after it none is.
        #expect(before.mistakes.unreadableQuestionCount == 9)
        #expect(after.mistakes == ConfusionPairs(pairCounts: [], unreadableQuestionCount: 0))
        #expect(after.mistakeQuestionsRead == 0)
        #expect(rig.model.worstSpotDrill == nil)
        #expect(rig.log.reads == 1)
    }

    @Test func cancellingAResetKeepsEverything() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .voice, correct: 1, of: 10, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        rig.model.askToResetWeakSpots()
        rig.model.cancelResetWeakSpots()
        #expect(!rig.model.isAskingToResetWeakSpots)
        #expect(rig.reset.countFrom == nil)
        #expect(try rig.figures().weakSpots.rows.count == 1)
    }

    // MARK: Reading again

    /// A reload shows no earlier number while it runs, and reads history once more.
    @Test func aReloadReadsAgain() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: cards(1, wrong: 0, at: now))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        try history.saveSession(.custom, startedAt: now, answers: cards(1, wrong: 1, at: now))
        await rig.model.reload()
        #expect(rig.log.reads == 2)
        #expect(try rig.figures().questionCount == 2)
        #expect(try rig.figures().overallAccuracy?.answered == 10)
    }

    /// The segment reads history again when a quiz over it closes, so it asks whether one is up.
    @Test func theModelSaysWhetherAQuizIsUp() throws {
        let history = try HandBuiltHistory()
        let rig = try StatsRig(container: history.container)
        #expect(!rig.model.isQuizShowing)
        rig.log.quizIsShowing = true
        #expect(rig.model.isQuizShowing)
    }
}
