// A saved session's screen: its header, every question in its place a page at a time, and Same setup again with why it can't start.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
import Testing
@testable import Awzan

@MainActor
@Suite("A History session")
struct HistorySessionModelTests {
    private let at = HistoryContainer.answeredAt

    private func header(of model: HistorySessionModel) throws -> HistorySessionModel.Header {
        guard case .read(let header) = model.opening else {
            Issue.record("the session was not read: \(model.opening)")
            throw HistoryReadFailed()
        }
        return header
    }

    /// A Sound verbs drill, closed after four minutes: its score in questions, kind,
    /// duration, day and time, and setup.
    @Test func theHeader() throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [.doer], at: at + 10),
                                                 try SampleAnswers.parseAnswer(wrong: [], at: at + 20)],
                                       endedAt: at + 260)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at + 300)
            .sessionModel(session.persistentModelID)
        model.open()
        #expect(try header(of: model) == HistorySessionModel.Header(
            score: "1 of 2", title: "Sound verbs", duration: "4 min", whenLine: "Today · 21:31",
            setupLine: "Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Sound, Doubled · 5 questions",
            leftOutLine: nil))
        #expect(try header(of: model).kindLine == "Sound verbs · 4 min")
    }

    /// A session the app was closed in has no end: no duration, never "0 min".
    @Test func noDurationWithoutAnEnd() throws {
        let history = try RecordedHistory()
        let session = try history.play(.endless, plan: HistoryContainer.practicePlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(session.persistentModelID)
        model.open()
        #expect(try header(of: model).duration == nil)
        #expect(try header(of: model).kindLine == "Endless")
    }

    /// A Derived nouns session's header names its forms and verb types, not the
    /// tenses its plan keeps but draws nothing by.
    @Test func aDerivedNounsHeaderShowsOnlyWhatApplies() throws {
        let history = try RecordedHistory()
        let plan = QuizPlan(quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
                            forms: [.x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let session = try history.play(.custom, plan: plan, startedAt: at,
                                       answers: [try SampleAnswers.whichNounAnswer(isCorrect: true, at: at + 10)],
                                       endedAt: nil)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(session.persistentModelID)
        model.open()
        #expect(try header(of: model).setupLine == "Derived nouns · Form X · Sound · 10 questions")
    }

    /// A verb type no longer playable is left out of the setup, and the header says so.
    @Test func whatTheSetupLostIsSaid() throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at,
                                   playableTypes: [.mudaaf]).sessionModel(session.persistentModelID)
        model.open()
        #expect(try header(of: model).setupLine
                == "Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Doubled · 5 questions")
        #expect(try header(of: model).leftOutLine == "Left out now: Sound verbs.")
    }

    /// A plan this version can't read: the setup says it can't be shown, nothing
    /// replays, and the questions are all still there.
    @Test func aSetupThatCantBeReadIsSaidSo() async throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        session.plan = Data("not a plan".utf8)
        try history.context.save()
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(try header(of: model).setupLine == HistoryCopy.setupUnreadable)
        #expect(try header(of: model).leftOutLine == nil)
        #expect(model.sameSetupAgain == .cannotStart(.setupUnreadable))
        #expect(!model.sameSetupAgain.isEnabled)
        #expect(model.sameSetupAgain.line == HistoryCopy.nothingToReplay)
        #expect(model.questions.count == 1)
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"]) == .cannotStart)
        #expect(rig.door.opened.isEmpty)
    }

    /// A missed doer row's sentence names the row with the word the session was opened with.
    @Test func aMissedDoerRowSentenceTakesTheRowName() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: at, answers: [
            try SampleAnswers.parseAnswer(wrong: [.doer], at: at + 10),
        ], endedAt: nil)
        for (doerRowName, word) in [(DoerRowName.pronoun, "Pronoun"), (.subject, "Subject")] {
            let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
                .sessionModel(session.persistentModelID, doerRowName: doerRowName)
            model.open()
            guard case .readable(let row) = model.questions.first else {
                Issue.record("the miss was not read: \(model.questions)")
                return
            }
            guard case .plain(let start)? = row.saidSentences.first?.first else {
                Issue.record("no sentence: \(row.saidSentences)")
                return
            }
            #expect(start.hasPrefix("\(word) — you said "), "\(doerRowName)")
        }
    }

    /// An answer this version can't read keeps its place, with its time.
    @Test func anUnreadableAnswerKeepsItsPlace() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: at, answers: [
            try SampleAnswers.parseAnswer(wrong: [.doer], at: at + 10),
            try SampleAnswers.parseAnswer(wrong: [], at: at + 90),
        ], endedAt: nil)
        try history.addUnreadableAnswer(to: session, verdicts: [(.form, true)], at: at + 30)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(session.persistentModelID)
        model.open()
        #expect(model.questions.map(\.id) == [1, 2, 3])
        guard model.questions.count == 3,
              case .readable(let first) = model.questions[0],
              case .unreadable(let position, let answeredAt) = model.questions[1],
              case .readable(let third) = model.questions[2] else {
            Issue.record("the questions were not in the order asked: \(model.questions)")
            return
        }
        #expect(position == 2)
        #expect(answeredAt == "21:31")
        #expect(first.word == "تَنْصُرُ")
        #expect(first.verdict == .cross)
        #expect(first.saidSentences.count == 1)
        #expect(first.readingLine == nil)
        #expect(third.verdict == .tick)
        #expect(third.said == nil)
        #expect(third.readingLine == "“she helps / will help” · “you (m) help / will help”")
        #expect(model.laterQuestions == .endOfSession)
    }

    /// A long session's questions come a page at a time.
    @Test func questionsComeAPageAtATime() throws {
        let history = try RecordedHistory()
        let pageSize = HistorySessionModel.pageSize
        let count = pageSize * 2 + 5
        let answers = try (0..<count).map { try SampleAnswers.parseAnswer(wrong: [], at: at + Double($0)) }
        let session = try history.play(.endless, plan: HistoryContainer.practicePlan(), startedAt: at, answers: answers,
                                       endedAt: nil)
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(session.persistentModelID)
        model.open()
        #expect(model.questions.count == pageSize)
        #expect(model.laterQuestions == .mayFollow)
        model.readLaterQuestions()
        #expect(model.questions.count == pageSize * 2)
        model.readLaterQuestions()
        #expect(model.questions.map(\.id) == Array(1...count))
        #expect(model.laterQuestions == .endOfSession)
    }

    /// A later page that fails keeps what is shown and says so at the end.
    @Test func aFailedLaterPageKeepsWhatIsShown() throws {
        let history = try RecordedHistory()
        let answers = try (0..<(HistorySessionModel.pageSize + 1)).map {
            try SampleAnswers.parseAnswer(wrong: [], at: at + Double($0))
        }
        let session = try history.play(.endless, plan: HistoryContainer.practicePlan(), startedAt: at, answers: answers,
                                       endedAt: nil)
        let browser = history.browser
        let sessionID = session.persistentModelID
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(sessionID, readAnswers: { offset, limit in
                if offset > 0 { throw HistoryReadFailed() }
                return try browser.sessionAnswers(sessionID, offset: offset, limit: limit)
            })
        model.open()
        model.readLaterQuestions()
        #expect(model.questions.count == HistorySessionModel.pageSize)
        #expect(model.laterQuestions == .unreadable)
    }

    /// After Delete my history the session is gone, and says so.
    @Test func aSessionNoLongerSavedSaysSo() throws {
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: HistoryContainer.practicePlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let sessionID = session.persistentModelID
        try history.writer.deleteAllHistory()
        let model = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
            .sessionModel(sessionID)
        model.open()
        #expect(model.opening == .gone)
        #expect(model.questions.isEmpty)
    }

    // MARK: Same setup again

    /// Once the words are found it starts a replay of the restored plan, saved as a replay.
    @Test func sameSetupAgainStartsAReplayOfTheRestoredPlan() async throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(model.sameSetupAgain == .findingWords)
        #expect(!model.sameSetupAgain.isEnabled)
        #expect(model.sameSetupAgain.line == HistoryCopy.findingWords)
        await model.wordsFound()
        #expect(model.sameSetupAgain == .ready(lastTapGaveNoQuestion: false))
        #expect(model.sameSetupAgain.isEnabled)
        #expect(model.sameSetupAgain.line == nil)

        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["en-US"]) == .started)
        #expect(rig.door.opened.count == 1)
        #expect(rig.door.opened.first?.sessionKind == .replay)
        #expect(rig.door.opened.first?.plan == HistoryContainer.soundVerbsPlan())
    }

    /// A session saved when 10 and 20 were lengths to choose replays with its own
    /// length, though neither is a choice now.
    @Test(arguments: [10, 20])
    func aReplayKeepsTheSavedLength(_ questions: Int) async throws {
        let saved = HistoryContainer.soundVerbsPlan()
        let plan = QuizPlan(quizType: saved.quizType, tenses: saved.tenses, voices: saved.voices, moods: saved.moods,
                            forms: saved.forms, verbTypes: saved.verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(questions))
        let history = try RecordedHistory()
        let session = try history.play(.custom, plan: plan, startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"]) == .started)
        #expect(rig.door.opened.first?.plan.length == .fixed(questions))
    }

    /// A restored plan with a verb type left out replays what is left.
    @Test func aReplayDrawsFromWhatIsLeft() async throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at,
                                 playableTypes: [.mudaaf])
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"]) == .started)
        #expect(rig.door.opened.first?.plan.verbTypes == [.mudaaf])
    }

    /// A plan whose every verb type is left out has no words now, and says so.
    @Test func noWordsNowIsSaid() async throws {
        let history = try RecordedHistory()
        let plan = QuizPlan(quizType: .identify, tenses: [.madi], voices: [.malum], moods: [.raf], forms: [.i],
                            verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5))
        let session = try history.play(.custom, plan: plan, startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at,
                                 playableTypes: [.mudaaf])
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        await model.wordsFound()
        #expect(model.sameSetupAgain == .cannotStart(.noWordsNow))
        #expect(model.sameSetupAgain.line == HistoryCopy.noWordsNow)
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"]) == .cannotStart)
        #expect(rig.door.opened.isEmpty)
    }

    /// Words that give no question say so under the button, which stays on.
    @Test func aTapThatDrawsNothingSaysSo() async throws {
        let history = try RecordedHistory()
        let session = try history.play(.preset(.salim), plan: HistoryContainer.soundVerbsPlan(), startedAt: at,
                                       answers: [try SampleAnswers.parseAnswer(wrong: [], at: at + 10)], endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
        rig.door.opening = .gaveNoQuestion
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["ar"]) == .gaveNoQuestion)
        #expect(model.sameSetupAgain == .ready(lastTapGaveNoQuestion: true))
        #expect(model.sameSetupAgain.isEnabled)
        #expect(model.sameSetupAgain.line == HistoryCopy.gaveNoQuestion)
    }

    /// Write the word, with no Arabic keyboard: nothing starts, and the screen asks for it.
    @Test func writeTheWordWaitsForTheArabicKeyboard() async throws {
        let history = try RecordedHistory()
        let plan = QuizPlan(quizType: .produce, tenses: [.mudari], voices: [.malum], moods: [.nasb], forms: [.i],
                            verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5))
        let session = try history.play(.custom, plan: plan, startedAt: at,
                                       answers: [try SampleAnswers.produceAnswer(isCorrect: false, at: at + 10)],
                                       endedAt: nil)
        let rig = try HistoryRig(history: history, calendar: LocalClock.calendar(LocalClock.utc), now: at)
        let model = rig.sessionModel(session.persistentModelID)
        model.open()
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["en-US"]) == .needsArabicKeyboard)
        #expect(rig.door.opened.isEmpty)
        #expect(await model.startSameSetupAgain(installedKeyboardLanguages: ["en-US", "ar"]) == .started)
        #expect(rig.door.opened.first?.sessionKind == .replay)
    }
}
