// The History screens' models over a recorded history in memory, with a calendar, a clock and a quiz door a test controls.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData
@testable import Awzan

/// Each quiz the session model asked the app to open: the pool's plan and what
/// started it.
///
/// Used by: HistoryRig, HistorySessionModelTests.
@MainActor
final class QuizDoor {
    private(set) var opened: [(plan: QuizPlan, sessionKind: SessionKind)] = []
    /// What every opening comes to.
    var opening: QuizOpening = .opened

    func open(_ pool: WordPool, _ sessionKind: SessionKind) -> QuizOpening {
        opened.append((pool.plan, sessionKind))
        return opening
    }
}

/// The History list and session models over a RecordedHistory, read in `calendar`
/// with the clock stopped at `now`. Keep the history in a local while the models
/// are read: the store goes with it, and a read after that stops the test process.
///
///     let history = try RecordedHistory()
///     let rig = try HistoryRig(history: history, calendar: newYork, now: t)
///     rig.listModel().reload()
///
/// Used by: HistoryListModelTests, HistorySessionModelTests, HistoryQuestionModelTests,
/// HistorySmokeTests.
@MainActor
struct HistoryRig {
    /// The bundled lexicon and service, loaded once.
    static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    let browser: HistoryBrowser
    let calendar: Calendar
    let now: Date
    let playableTypes: [VerbType]
    let door = QuizDoor()
    let fullTables: HistoryFullTables

    init(history: RecordedHistory, calendar: Calendar, now: Date, playableTypes: [VerbType] = VerbType.allCases) throws {
        self.init(browser: history.browser, calendar: calendar, now: now, playableTypes: playableTypes,
                  fullTables: try Self.fullTables())
    }

    init(browser: HistoryBrowser, calendar: Calendar, now: Date, playableTypes: [VerbType], fullTables: HistoryFullTables) {
        self.browser = browser
        self.calendar = calendar
        self.now = now
        self.playableTypes = playableTypes
        self.fullTables = fullTables
    }

    /// The Full tables of the bundled lexicon and service.
    static func fullTables() throws -> HistoryFullTables {
        let (lexicon, conjugation) = try bundled.get()
        return HistoryFullTables(lexicon: lexicon, conjugation: conjugation, labelling: ParadigmGridLabelling(personLabels: .right, language: .arabicOverEnglish, genderMark: .text))
    }

    /// A list model whose rows open sessionModel(_:).
    func listModel(readSummaries: (@MainActor (Int, Int) throws -> [SessionSummary])? = nil) -> HistoryListModel {
        let browser = browser
        let now = now
        return HistoryListModel(readSummaries: readSummaries ?? { try browser.sessionSummaries(offset: $0, limit: $1) },
                                makeSessionModel: { sessionModel($0) }, calendar: calendar, now: { now })
    }

    /// A session model over the browser, its quiz door the rig's.
    func sessionModel(_ sessionID: PersistentIdentifier,
                      doerRowName: DoerRowName = .pronoun,
                      readAnswers: (@MainActor (Int, Int) throws -> [SavedAnswerReading])? = nil) -> HistorySessionModel {
        let browser = browser
        let playableTypes = playableTypes
        let now = now
        let door = door
        let lexicon = fullTables.lexicon
        let conjugation = fullTables.conjugation
        return HistorySessionModel(
            sessionID: sessionID,
            readOutline: { try browser.sessionOutline(sessionID, playableTypes: playableTypes) },
            readAnswers: readAnswers ?? { try browser.sessionAnswers(sessionID, offset: $0, limit: $1) },
            walk: { plan in WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation) },
            openQuiz: { door.open($0, $1) },
            fullTables: fullTables, doerRowName: doerRowName, calendar: calendar, now: { now })
    }
}

/// A read that always fails, for the tests of what a screen says then.
///
/// Used by: HistoryListModelTests, HistorySessionModelTests.
struct HistoryReadFailed: Error {}
