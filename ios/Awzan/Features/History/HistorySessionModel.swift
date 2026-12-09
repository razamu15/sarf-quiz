// What a session's screen shows: its header, every question in the order asked a page at a time, and Same setup again.

import Foundation
import Observation
import SarfCore
import SarfQuiz
import SwiftData

/// One saved session, as its screen shows it: the header read once it opens;
/// its questions in the order asked, read a page at a time so a long endless
/// session isn't decoded all at once; and Same setup again, whose words are
/// found off the main thread.
///
///     model.open()                      opening    read(4 of 5 · Sound verbs · Today · 21:30 · …)
///     model.questions                   تَنْصُرُ ✕ · كَتَبْنَا ✓ · An answer this version can't show
///     await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"])   // openQuiz(pool, .replay)
///
/// It decides nothing about an answer: every verdict was grade()'s, and saved.
///
/// Used by: HistorySessionScreen (draws it, opens it, asks for later pages);
/// AppModel.makeHistorySessionModel; HistorySessionModelTests.
@MainActor @Observable
final class HistorySessionModel {
    /// The saved session this screen shows.
    let sessionID: PersistentIdentifier

    private(set) var opening: Opening = .notReadYet
    private(set) var questions: [QuestionRow] = []
    private(set) var laterQuestions: LaterQuestions = .mayFollow
    private(set) var sameSetupAgain: SameSetupAgain = .findingWords

    /// The session as read when it opened; nil before, and when it can't be read.
    @ObservationIgnored private var outline: SessionOutline?
    /// The restored plan's words, once found; nil while they are found, and when
    /// the plan can't be read or has none.
    @ObservationIgnored private var replayPool: WordPool?
    /// The finding of the plan's words, which a tap waits for.
    @ObservationIgnored private var findingWords: Task<Void, Never>?
    /// Whether a tap is waiting for its words, so a second does nothing.
    @ObservationIgnored private var isStarting = false

    // CHOICE: every read and the quiz's start are handed in as functions, as the
    // app's history browser and app model give them, so a test can make one fail.
    @ObservationIgnored private let readOutline: @MainActor () throws -> SessionOutline?
    @ObservationIgnored private let readAnswers: @MainActor (_ offset: Int, _ limit: Int) throws -> [SavedAnswerReading]
    @ObservationIgnored private let walk: @Sendable (QuizPlan) async -> WordPool
    @ObservationIgnored private let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening
    @ObservationIgnored let fullTables: HistoryFullTables
    @ObservationIgnored private let doerRowName: DoerRowName
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let now: () -> Date

    /// How many questions one read brings.
    ///
    /// Used by: readLaterQuestions(); HistorySessionModelTests.
    static let pageSize = 30

    /// - Parameters:
    ///   - readOutline: the session's summary and its plan read back, without its answers.
    ///   - readAnswers: a page of its answers, in the order given.
    ///   - walk: every word a plan admits, found off the main thread.
    ///   - openQuiz: puts a quiz drawn from a pool up over the tabs, as the setting asks the doer now.
    ///   - fullTables: the lexicon and engines a question's Full table is drawn from.
    ///   - doerRowName: the word on the doer's row, as the setting says when the session opens.
    ///   - calendar, now: the day and time the header is read in.
    init(sessionID: PersistentIdentifier,
         readOutline: @escaping @MainActor () throws -> SessionOutline?,
         readAnswers: @escaping @MainActor (_ offset: Int, _ limit: Int) throws -> [SavedAnswerReading],
         walk: @escaping @Sendable (QuizPlan) async -> WordPool,
         openQuiz: @escaping @MainActor (WordPool, SessionKind) -> QuizOpening,
         fullTables: HistoryFullTables, doerRowName: DoerRowName, calendar: Calendar, now: @escaping () -> Date) {
        self.sessionID = sessionID
        self.readOutline = readOutline
        self.readAnswers = readAnswers
        self.walk = walk
        self.openQuiz = openQuiz
        self.fullTables = fullTables
        self.doerRowName = doerRowName
        self.calendar = calendar
        self.now = now
    }

    /// Reads the session once: its header, its first page of questions, and starts
    /// finding its setup's words. A session no longer saved, or one that can't be
    /// read, says so; neither shows as an empty session.
    ///
    /// Used by: HistorySessionScreen, as it first appears.
    func open() {
        guard case .notReadYet = opening else { return }
        let read: SessionOutline?
        do {
            read = try readOutline()
        } catch {
            opening = .unreadable
            return
        }
        guard let read else {
            opening = .gone
            return
        }
        outline = read
        opening = .read(header(of: read))
        laterQuestions = read.summary.score.answered > 0 ? .mayFollow : .endOfSession
        readLaterQuestions()
        switch read.restoredPlan {
        case .success(let restored): findWords(of: restored.plan)
        case .failure:               sameSetupAgain = .cannotStart(.setupUnreadable)
        }
    }

    /// Reads the next page of questions, when more may follow. A page that fails
    /// leaves what is shown and says so at the end.
    ///
    /// Used by: open(); HistorySessionScreen, when the end of the questions comes into view.
    func readLaterQuestions() {
        guard case .mayFollow = laterQuestions, let outline else { return }
        let offset = questions.count
        let page: [SavedAnswerReading]
        do {
            page = try readAnswers(offset, Self.pageSize)
        } catch {
            laterQuestions = .unreadable
            return
        }
        questions += page.enumerated().map { index, reading in row(of: reading, position: offset + index + 1) }
        // A short page is the last, even if the count said more: they were deleted since.
        let readAll = questions.count >= outline.summary.score.answered || page.count < Self.pageSize
        laterQuestions = readAll ? .endOfSession : .mayFollow
    }

    /// A row's question, as its screen shows it.
    ///
    /// Used by: HistorySessionScreen's destination for a question.
    func questionModel(for question: HistoryQuestion) -> HistoryQuestionModel {
        HistoryQuestionModel(question, fullTables: fullTables, doerRowName: doerRowName)
    }

    /// Starts a replay of the session's setup, as it was restored, once its words
    /// are found: a new draw, saved as `.replay`, asking the doer as the setting
    /// says now. Write the word on a phone with no Arabic keyboard starts nothing
    /// and asks for it, as Results' Same setup again does.
    ///
    ///     words found, Break down the word     openQuiz(pool, .replay)    started
    ///     Write the word, no Arabic keyboard   nothing opened             needsArabicKeyboard
    ///     a pool that draws no question        nothing opened             gaveNoQuestion
    ///
    /// Used by: the header's Same setup again.
    func startSameSetupAgain(installedKeyboardLanguages: [String]) async -> SameSetupAgainOutcome {
        guard !isStarting else { return .anotherStartUnderWay }
        guard let outline, case .success(let restored) = outline.restoredPlan else { return .cannotStart }
        if restored.plan.quizType.needsArabicKeyboard(installedKeyboardLanguages: installedKeyboardLanguages) {
            return .needsArabicKeyboard
        }
        isStarting = true
        defer { isStarting = false }
        await findingWords?.value
        // The finding has already said why.
        guard let replayPool else { return .cannotStart }
        switch openQuiz(replayPool, .replay) {
        case .opened:
            sameSetupAgain = .ready(lastTapGaveNoQuestion: false)
            return .started
        case .gaveNoQuestion:
            sameSetupAgain = .ready(lastTapGaveNoQuestion: true)
            return .gaveNoQuestion
        case .anotherQuizShowing:
            return .anotherQuizShowing
        }
    }

    /// Waits for the setup's words to be found.
    ///
    /// Used by: HistorySessionModelTests.
    func wordsFound() async {
        await findingWords?.value
    }

    /// Finds the restored plan's words off the main thread; Same setup again can
    /// start once there is one.
    ///
    /// Used by: open().
    private func findWords(of plan: QuizPlan) {
        sameSetupAgain = .findingWords
        let walk = walk
        findingWords = Task {
            let pool = await walk(plan)
            if pool.wordCount == 0 {
                sameSetupAgain = .cannotStart(.noWordsNow)
            } else {
                replayPool = pool
                sameSetupAgain = .ready(lastTapGaveNoQuestion: false)
            }
        }
    }

    /// The header, worded from the session as read.
    ///
    /// Used by: open().
    private func header(of outline: SessionOutline) -> Header {
        let summary = outline.summary
        let setupLine: String
        let leftOutLine: String?
        switch outline.restoredPlan {
        case .success(let restored):
            setupLine = HistoryWording.setupLine(of: restored.plan)
            leftOutLine = HistoryWording.leftOutLine(restored.dropped)
        case .failure:
            setupLine = HistoryCopy.setupUnreadable
            leftOutLine = nil
        }
        return Header(score: HistoryWording.score(summary.score), title: HistoryWording.title(of: summary.sessionKind),
                      duration: HistoryWording.duration(from: summary.startedAt, to: summary.endedAt),
                      whenLine: HistoryWording.whenLine(summary.startedAt, now: now(), calendar: calendar),
                      setupLine: setupLine, leftOutLine: leftOutLine)
    }

    /// One answer's row: the word and its verdict, with what a miss said or a right
    /// answer's readings; or, for one this version can't read, its time.
    ///
    /// Used by: readLaterQuestions().
    private func row(of reading: SavedAnswerReading, position: Int) -> QuestionRow {
        switch reading {
        case .unreadable(let answeredAt):
            return .unreadable(position: position, answeredAt: HistoryWording.time(answeredAt, calendar: calendar))
        case .readable(let answer):
            let readings = answer.question.feedback.readings.map(QuizCopy.quotedReading)
            let said = answer.isCorrect ? nil : WhatWasSaid(missed: answer)
            return .readable(ReadableQuestionRow(
                question: HistoryQuestion(position: position, answer: answer),
                word: answer.question.writtenWord,
                verdict: answer.isCorrect ? .tick : .cross,
                said: said,
                saidSentences: said?.sentences(doerRowName: doerRowName) ?? [],
                readingLine: answer.isCorrect ? AnswerSheet.readingLine(readings) : nil))
        }
    }
}
