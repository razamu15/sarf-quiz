// The stats segment's model over hand-built history: the tiles, the trend, the scope of the bars, the weak spots and their reset.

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
            StatTile("2 days", caption: "streak", detail: "best 2"),
        ])
    }

    /// With no answer there is no accuracy: the tile says so in faint ink, never 0%.
    @Test func noAnswerIsAnAbsentAccuracyNeverZero() throws {
        let empty = StatsSnapshot(verdictRows: [], questionCount: 0, sessionStarts: [],
                                  latestMistakes: ConfusionPairs(pairCounts: [], unreadableQuestionCount: 0),
                                  mistakeQuestionsRead: 0, calendar: try LocalClock.calendar(LocalClock.utc), readAt: now)
        let figures = StatsModel.Figures(snapshot: empty, weakSpotsCountFrom: nil, lexicon: try LexiconService.load())
        #expect(figures.overallAccuracy == nil)
        #expect(figures.overviewTiles == [
            StatTile("0", caption: "quizzes"),
            StatTile("0", caption: "questions"),
            .absent("—", caption: "accuracy"),
            StatTile("0 days", caption: "streak", detail: "best 0"),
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
            StatTile("1 day", caption: "streak", detail: "best 1"),
        ])
    }

    // MARK: The trend

    /// Answers today and two days ago: yesterday is a gap, never 0%.
    @Test func aDayWithNoAnswersIsAGapInTheTrend() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now - 2 * 86_400, answers: cards(1, wrong: 1, at: now - 2 * 86_400))
        try history.saveSession(.custom, startedAt: now, answers: cards(1, wrong: 0, at: now))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        guard case .chart(let days, let summary) = try rig.figures().trendPanel else {
            Issue.record("no trend line")
            return
        }
        #expect(days.count == 30)
        #expect(days.suffix(3).map(\.fraction) == [0.8, nil, 1.0])
        #expect(days.dropLast(3).allSatisfy { $0.fraction == nil })
        #expect(summary == "Accuracy on 2 of the last 30 days, from 80% to 100%.")
    }

    /// No answer in the last 30 days is a line of words, not an empty chart; the
    /// session six weeks ago is still a bar.
    @Test func noAnswerInThirtyDaysIsWordsNotAChart() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now - 40 * 86_400, answers: cards(1, wrong: 0, at: now - 40 * 86_400))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.trendPanel == .empty("No answers in the last 30 days."))
        guard case .bars(let weeks, _) = figures.weekPanel else {
            Issue.record("no week bars")
            return
        }
        #expect(weeks.count == 8)
        #expect(weeks.map(\.count).reduce(0, +) == 1)
    }

    // MARK: The scope of the bars

    /// Three answers of Parse the word and five of Write the word: the bars open on
    /// Write the word. Picking Parse the word reads nothing again.
    @Test func theScopeOpensOnTheMostAnsweredQuizTypeAndSwitchesWithoutARead() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .form, correct: 2, of: 3, at: now)
                             + HandBuiltRow.tally(wrote, .produce, .produce, correct: 1, of: 5, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(rig.model.scope(of: figures) == .produce)
        #expect(figures.barGroups(in: .produce).first?.bars.map(\.label) == ["Write"])

        rig.model.choose(.identify)
        #expect(rig.model.scope(of: try rig.figures()) == .identify)
        #expect(try rig.figures().barGroups(in: .identify).first?.bars.map(\.percentText) == ["67%"])
        #expect(rig.log.reads == 1)
    }

    /// A tie, or no answers at all, opens on the first quiz type.
    @Test func aTieOpensOnTheFirstQuizType() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .produce, .produce, correct: 1, of: 2, at: now)
                             + HandBuiltRow.tally(wrote, .identify, .form, correct: 1, of: 2, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().defaultScope == .identify)
    }

    /// A quiz type with no answers says so, and draws no bar.
    @Test func aQuizTypeWithNoAnswersSaysSo() async throws {
        let history = try HandBuiltHistory()
        try history.saveSession(.custom, startedAt: now, answers: cards(1, wrong: 0, at: now))
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let figures = try rig.figures()
        #expect(figures.breakdownEmptyLine(in: .fromMeaning) == "No answers in Match the meaning yet.")
        #expect(figures.barGroups(in: .fromMeaning).isEmpty)
        #expect(figures.breakdownEmptyLine(in: .identify) == nil)
    }

    // MARK: The bars

    /// قَالَ (hollow with wāw) 1 of 2 and سَارَ (hollow with yāʾ) 2 of 2 are one Hollow
    /// bar, 3 of 4.
    @Test func verbTypesFoldToTheGroupAStudentKnows() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .tense, correct: 1, of: 2, at: now)
                             + HandBuiltRow.tally(try SampleWords.walked(), .identify, .tense, correct: 2, of: 2, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let verbTypes = try #require(try rig.figures().barGroups(in: .identify).first { $0.id == .verbType })
        #expect(verbTypes.heading == "By verb type")
        #expect(verbTypes.bars.map(\.label) == ["Hollow"])
        #expect(verbTypes.bars.map(\.percentText) == ["75%"])
        #expect(verbTypes.unknownValueLine == nil)
    }

    /// A row saved under a verb type this version doesn't know is a line under the
    /// bars, never a bar.
    @Test func anAnswerFromAnOlderVersionIsALineNeverABar() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .tense, correct: 1, of: 3, at: now),
                             startedAt: now)
        let olderRow = try #require(try history.context.fetch(FetchDescriptor<SavedVerdict>()).first { !$0.isCorrect })
        olderRow.verbType = "naqis_mixed"
        try history.context.save()
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let verbTypes = try #require(try rig.figures().barGroups(in: .identify).first { $0.id == .verbType })
        #expect(verbTypes.bars.map(\.percentText) == ["50%"])
        #expect(verbTypes.unknownValueLine == "1 answer from an older version isn't shown.")
    }

    /// A derived noun has no voice, tense, iʿrāb, pronoun or bāb: those groups are
    /// not drawn. One verb under five answers is a line, not a bar.
    @Test func aGroupWithNothingInTheScopeIsNotDrawn() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try HistoryContainer.passiveParticipleX(), .derived, .derivedKind,
                                                correct: 1, of: 2, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let groups = try rig.figures().barGroups(in: .derived)
        #expect(groups.map(\.id) == [.judgementCategory, .form, .verbType, .root])
        #expect(groups.map(\.heading) == ["By question", "By form", "By verb type", "Weakest verbs"])
        let verbs = try #require(groups.last)
        #expect(verbs.bars.isEmpty)
        #expect(verbs.emptyLine == "A verb shows here once it has 5 answers in this quiz type.")
    }

    /// The weakest verbs, each named by what it means beside its root.
    @Test func theWeakestVerbsAreNamedByTheirMeaning() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.said(), .identify, .tense, correct: 1, of: 5, at: now)
                             + HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .tense, correct: 4, of: 5, at: now),
                             startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let verbs = try #require(try rig.figures().barGroups(in: .identify).first { $0.id == .root })
        #expect(verbs.bars.map(\.arabic) == ["قول", "كتب"])
        #expect(verbs.bars.map(\.label) == ["to say", "to write"])
        #expect(verbs.bars.map(\.percentText) == ["20%", "80%"])
    }

    // MARK: Weak spots

    /// Voice on Form II with nine answers is no weak spot; the tenth makes it one.
    @Test func aWeakSpotNeedsTenAnswers() async throws {
        let history = try HandBuiltHistory()
        let wrote = try SampleWords.wrote(.ii)
        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .voice, correct: 2, of: 9, at: now), startedAt: now)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        #expect(try rig.figures().weakSpotBars.isEmpty)
        #expect(try rig.figures().weakSpotsEmptyLine
                == "A weak spot shows here once one kind of question has 10 answers in one form.")
        #expect(rig.model.worstSpotDrill == nil)

        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .voice, correct: 0, of: 1, at: now), startedAt: now)
        await rig.model.reload()
        let bars = try rig.figures().weakSpotBars
        #expect(bars.map(\.label) == ["Voice · Form II"])
        #expect(bars.map(\.detail) == ["2 of 10 right"])
        #expect(bars.map(\.percentText) == ["20%"])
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
        #expect(try rig.figures().weakSpotBars.isEmpty)
        #expect(try rig.figures().weakSpotsCountingLine == "Counting answers since 4 Nov at 20:31.")

        try history.saveRows(HandBuiltRow.tally(wrote, .identify, .tense, correct: 3, of: 10, at: now - 60),
                             startedAt: now - 60)
        await rig.model.reload()
        #expect(try rig.figures().weakSpotBars.map(\.detail) == ["3 of 10 right"])
    }

    /// Reset stores now and counts the weak spots again from the read already made;
    /// no other number changes.
    @Test func resetStoresNowAndChangesNoOtherNumber() async throws {
        let history = try HandBuiltHistory()
        try history.saveRows(HandBuiltRow.tally(try SampleWords.wrote(.ii), .identify, .voice, correct: 1, of: 10,
                                                at: now - 60),
                             startedAt: now - 60)
        let rig = try StatsRig(container: history.container)
        await rig.model.reload()
        let before = try rig.figures()
        #expect(before.weakSpotBars.count == 1)

        rig.model.askToResetWeakSpots()
        #expect(rig.model.isAskingToResetWeakSpots)
        rig.model.confirmResetWeakSpots()
        #expect(!rig.model.isAskingToResetWeakSpots)
        #expect(rig.reset.countFrom == now)
        let after = try rig.figures()
        #expect(after.weakSpotBars.isEmpty)
        #expect(after.weakSpotsCountFrom == now)
        #expect(after.overviewTiles == before.overviewTiles)
        #expect(after.breakdowns == before.breakdowns)
        #expect(after.mistakes == before.mistakes)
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
        #expect(try rig.figures().weakSpotBars.count == 1)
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
