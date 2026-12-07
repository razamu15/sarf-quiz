// The History list: saved sessions newest first under their local days, a page at a time, each titled by what started it and scored in questions.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("The History list")
struct HistoryListModelTests {
    private let newYork = LocalClock.newYork

    /// One session of `answers`, played through the writer.
    @discardableResult
    private func play(_ history: RecordedHistory, _ sessionKind: SessionKind, at startedAt: Date,
                      answers: [Answer]? = nil) throws -> SavedSession {
        let given = try answers ?? [SampleAnswers.parseAnswer(wrong: [], at: startedAt + 10)]
        return try history.play(sessionKind, plan: HistoryContainer.soundVerbsPlan(), startedAt: startedAt,
                                answers: given, endedAt: startedAt + 60)
    }

    private func days(of model: HistoryListModel) -> [HistoryListModel.Day] {
        guard case .sessions(let days, _) = model.content else { return [] }
        return days
    }

    @Test func nothingSavedIsOneWordedCard() throws {
        let history = try RecordedHistory()
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(newYork),
                                   now: HistoryContainer.answeredAt).listModel()
        #expect(model.content == .notReadYet)
        model.reload()
        #expect(model.content == .noHistory)
    }

    /// Sessions fall under the local day they started on: 23:30 and 00:30 in New
    /// York are two days, though both are the 4th in UTC.
    @Test func sessionsAreGroupedByTheLocalDay() throws {
        let history = try RecordedHistory()
        let lateOnThe3rd = try LocalClock.time(newYork, 11, 3, 23, 30)
        let earlyOnThe4th = try LocalClock.time(newYork, 11, 4, 0, 30)
        let laterOnThe4th = try LocalClock.time(newYork, 11, 4, 9, 5)
        try play(history, .custom, at: lateOnThe3rd)
        try play(history, .preset(.salim), at: earlyOnThe4th)
        try play(history, .endless, at: laterOnThe4th)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(newYork),
                                   now: try LocalClock.time(newYork, 11, 4, 12, 0)).listModel()
        model.reload()

        let days = days(of: model)
        #expect(days.map(\.heading) == ["Today", "Yesterday"])
        #expect(days.map { $0.rows.map(\.title) } == [["Endless", "Sound verbs"], ["Custom setup"]])
        #expect(days.map { $0.rows.map(\.subtitle) }
                == [["09:05 · Break down the word", "00:30 · Break down the word"], ["23:30 · Break down the word"]])
        guard case .sessions(_, let olderSessions) = model.content else { return }
        #expect(olderSessions == .endOfHistory)
    }

    /// Each kind is titled by what started it; a kind this version doesn't know
    /// is shown as unknown, not dropped.
    @Test func eachSessionKindIsTitled() throws {
        let history = try RecordedHistory()
        let kinds: [SessionKind] = [.preset(.salim), .custom, .endless, .replay, .drillTheMisses, .drillTheWeakSpot]
        for (index, kind) in kinds.enumerated() {
            try play(history, kind, at: HistoryContainer.answeredAt + Double(index) * 600)
        }
        let unknown = try play(history, .custom, at: HistoryContainer.answeredAt + 6 * 600)
        unknown.sessionKind = "classic"
        try history.context.save()
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc),
                                   now: HistoryContainer.answeredAt).listModel()
        model.reload()
        #expect(days(of: model).flatMap(\.rows).map(\.title) == [
            HistoryCopy.unknownSessionKind, "Weak spot drill", "Your misses again", "Same setup again",
            "Endless", "Custom setup", "Sound verbs",
        ])
    }

    /// A session's score counts questions: four parse cards, two right, is 2 of 4,
    /// though its rows are twenty.
    @Test func aParseSessionIsScoredInQuestions() throws {
        let history = try RecordedHistory()
        let at = HistoryContainer.answeredAt
        try play(history, .custom, at: at, answers: [
            try SampleAnswers.parseAnswer(wrong: [.doer], at: at + 10),
            try SampleAnswers.parseAnswer(wrong: [], at: at + 20),
            try SampleAnswers.parseAnswer(wrong: [.tense, .voice], at: at + 30),
            try SampleAnswers.parseAnswer(wrong: [], at: at + 40),
        ])
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at).listModel()
        model.reload()
        #expect(days(of: model).flatMap(\.rows).map(\.score) == ["2 of 4"])
    }

    /// Older sessions come a page at a time, and a reload keeps every row shown.
    @Test func olderSessionsComeAPageAtATime() throws {
        let history = try RecordedHistory()
        let pageSize = HistoryListModel.pageSize
        let count = pageSize * 2 + 5
        for index in 0..<count {
            try play(history, .custom, at: HistoryContainer.answeredAt - Double(index) * 3600)
        }
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc),
                                   now: HistoryContainer.answeredAt).listModel()
        model.reload()
        #expect(days(of: model).flatMap(\.rows).count == pageSize)
        guard case .sessions(_, .mayFollow) = model.content else {
            Issue.record("a full first page says older sessions may follow")
            return
        }
        model.readOlder()
        #expect(days(of: model).flatMap(\.rows).count == pageSize * 2)
        model.readOlder()
        let rows = days(of: model).flatMap(\.rows)
        #expect(rows.count == count)
        #expect(Set(rows.map(\.sessionID)).count == count)
        guard case .sessions(_, .endOfHistory) = model.content else {
            Issue.record("a short page is the last")
            return
        }
        model.reload()
        #expect(days(of: model).flatMap(\.rows).count == count)
    }

    /// A first read that fails says so; it is never "no sessions".
    @Test func aFailedReadIsNotAnEmptyHistory() throws {
        let history = try RecordedHistory()
        try play(history, .custom, at: HistoryContainer.answeredAt)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc),
                                 now: HistoryContainer.answeredAt)
        let model = rig.listModel(readSummaries: { _, _ in throw HistoryReadFailed() })
        model.reload()
        #expect(model.content == .unreadable)
    }

    /// An older page that fails keeps what is shown and says so at the end.
    @Test func aFailedOlderPageKeepsWhatIsShown() throws {
        let history = try RecordedHistory()
        for index in 0..<(HistoryListModel.pageSize + 1) {
            try play(history, .custom, at: HistoryContainer.answeredAt - Double(index) * 3600)
        }
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc),
                                 now: HistoryContainer.answeredAt)
        let browser = history.browser
        let model = rig.listModel(readSummaries: { offset, limit in
            if offset > 0 { throw HistoryReadFailed() }
            return try browser.sessionSummaries(offset: offset, limit: limit)
        })
        model.reload()
        model.readOlder()
        guard case .sessions(let days, .unreadable) = model.content else {
            Issue.record("a failed older page says so")
            return
        }
        #expect(days.flatMap(\.rows).count == HistoryListModel.pageSize)
    }
}
