// The History list's model and a session's, as the app makes them from its saved history, its verbs and its quiz cover.

import Foundation
import SarfCore
import SarfQuiz
import SwiftData

extension AppModel {
    // CHOICE: made, not kept here: the Stats | History screen keeps the list's model in
    // its state, as the Home screen keeps Home's, so the app model gains no property.
    /// A new History list model, reading the app's saved sessions in the phone's
    /// calendar. Each row's tap makes a session model with makeHistorySessionModel.
    ///
    /// Used by: the Stats | History screen, once, in its state; the previews.
    func makeHistoryListModel() -> HistoryListModel {
        let browser = HistoryBrowser(context: historyContainer.mainContext)
        return HistoryListModel(readSummaries: { try browser.sessionSummaries(offset: $0, limit: $1) },
                                makeSessionModel: { self.makeHistorySessionModel($0) },
                                calendar: .autoupdatingCurrent, now: Date.init)
    }

    // CHOICE: Same setup again goes through openQuiz, the door every Start uses, as a
    // .replay, so it asks the doer as the setting says now: the style is not saved
    // with a session.
    /// A new model of one saved session's screen: its plan read back against the
    /// verb types playable now, its answers a page at a time, and Same setup again
    /// through `openQuiz`.
    ///
    /// Used by: the History list's rows (through HistoryListModel.makeSessionModel);
    /// any screen that opens a session by its id.
    func makeHistorySessionModel(_ sessionID: PersistentIdentifier) -> HistorySessionModel {
        let browser = HistoryBrowser(context: historyContainer.mainContext)
        let lexicon = lexicon
        let conjugation = conjugation
        return HistorySessionModel(
            sessionID: sessionID,
            readOutline: { try browser.sessionOutline(sessionID, playableTypes: self.playableTypes) },
            readAnswers: { try browser.sessionAnswers(sessionID, offset: $0, limit: $1) },
            walk: { plan in await Self.walkForReplay(plan, lexicon: lexicon, conjugation: conjugation) },
            openQuiz: { self.openQuiz(drawingFrom: $0, as: $1) },
            fullTables: HistoryFullTables(lexicon: lexicon, conjugation: conjugation,
                                          labelling: settings.fullTableLabelling),
            doerRowName: settings[.doerRowName],
            calendar: .autoupdatingCurrent, now: Date.init)
    }

    /// Every word a restored plan admits, found off the main actor.
    ///
    /// Used by: makeHistorySessionModel(_:), for Same setup again.
    @concurrent
    private nonisolated static func walkForReplay(_ plan: QuizPlan, lexicon: LexiconService,
                                                  conjugation: ConjugationService) async -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }
}
