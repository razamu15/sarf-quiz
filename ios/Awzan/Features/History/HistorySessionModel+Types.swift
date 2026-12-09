// The values a session's model hands its screen: the header, Same setup again, each question's row, and the question a row opens.

import Foundation
import SarfQuiz

extension HistorySessionModel {
    /// Where the screen stands once it has read its session.
    ///
    /// Used by: HistorySessionModel.opening, HistorySessionScreen.
    enum Opening: Equatable {
        /// Not read yet: the screen hasn't appeared.
        case notReadYet
        case read(Header)
        /// No saved session has this id any more, as after Delete my history.
        case gone
        /// The session couldn't be read.
        case unreadable
    }

    /// The header card, ready to draw.
    ///
    ///     4 of 5
    ///     Sound verbs · 4 min
    ///     Today · 21:30
    ///     Break down the word · māḍī, muḍāriʿ · maʿrūf · marfūʿ · Form I · Sound, Doubled · 5 questions
    ///     Left out now: Hamzated verbs.
    ///
    /// Used by: Opening.read, HistorySessionHeaderSection.
    struct Header: Equatable {
        /// Questions right of questions answered: `4 of 5`.
        let score: String
        /// What started it: `Sound verbs`.
        let title: String
        /// How long it ran: `4 min`. Nil when it has no end, as when the app was
        /// closed in it; never "0 min".
        let duration: String?
        /// Its day and start time: `Today · 21:30`.
        let whenLine: String
        /// The setup it drew from, or that it can't be shown.
        let setupLine: String
        /// What the setup lost on its way back; nil when nothing was lost.
        let leftOutLine: String?
    }

    /// Whether Same setup again can start, and why not.
    ///
    ///     the plan's words still being found   findingWords
    ///     words found                          ready(lastTapGaveNoQuestion: false)
    ///     the plan can't be read               cannotStart(.setupUnreadable)
    ///
    /// Used by: HistorySessionModel.sameSetupAgain, HistorySessionHeaderSection.
    enum SameSetupAgain: Equatable {
        /// The plan's words are being found, off the main thread.
        case findingWords
        /// It can start. After a tap that drew no question it says so, and can be
        /// tapped again.
        case ready(lastTapGaveNoQuestion: Bool)
        case cannotStart(CannotReplayReason)
    }

    /// Why a session's setup can't be played again.
    ///
    /// Used by: SameSetupAgain.cannotStart.
    enum CannotReplayReason: Equatable {
        /// The saved plan can't be read back in this version.
        case setupUnreadable
        /// The plan came back, but none of its words can be drawn now.
        case noWordsNow
    }

    /// What a tap on Same setup again came to. Only the keyboard needs the screen
    /// to act: the cover going up, and the line under the button, show themselves.
    ///
    /// Used by: HistorySessionModel.startSameSetupAgain, HistorySessionScreen.
    enum SameSetupAgainOutcome: Equatable {
        /// The quiz cover is up on a replay.
        case started
        /// Write the word, with no Arabic keyboard added: nothing starts.
        case needsArabicKeyboard
        /// The words gave no question: nothing starts, and the line says so.
        case gaveNoQuestion
        /// The setup can't be read, or has no words now: nothing starts.
        case cannotStart
        /// A tap was still waiting for its words: this one does nothing.
        case anotherStartUnderWay
        /// Another quiz went up while this tap waited: it does nothing.
        case anotherQuizShowing
    }

    /// Whether more of the session's questions follow the ones read so far.
    ///
    /// Used by: HistorySessionModel.laterQuestions, HistoryQuestionListSection.
    enum LaterQuestions: Equatable {
        /// Every question is read.
        case endOfSession
        /// Some are still to read, a page at a time.
        case mayFollow
        /// The next page couldn't be read; what was read stays shown.
        case unreadable
    }

    /// One question of the session, in the order asked: one this version reads,
    /// or one it can't, which keeps its place.
    ///
    ///     readable    تَنْصُرُ ✕  Pronoun — you said she; it is she and you (m).
    ///     unreadable  An answer this version can't show · 21:31
    ///
    /// Used by: HistorySessionModel.questions, HistoryQuestionListSection.
    enum QuestionRow: Equatable, Identifiable {
        case readable(ReadableQuestionRow)
        /// When it was answered, as the row prints it: `21:31`.
        case unreadable(position: Int, answeredAt: String)

        /// Its place in the session, from 1.
        var id: Int {
            switch self {
            case .readable(let row):                 return row.question.position
            case .unreadable(let position, _):       return position
            }
        }
    }

    /// One question this version reads, as its row shows it.
    ///
    ///     تَنْصُرُ   ✕   said: doer, picked [she], right [she, you (m)]
    ///     كَتَبْنَا   ✓   reading “we wrote”
    ///
    /// Used by: QuestionRow.readable, HistoryQuestionRow.
    struct ReadableQuestionRow: Equatable {
        /// What the row opens: the answer, with its place.
        let question: HistoryQuestion
        /// The word, as Results writes it: `لَمْ يُعَلِّمَا` for a meaning question.
        let word: String
        /// ✓ for a right answer, ✕ for a wrong one, as grade() judged it.
        let verdict: VerdictMark
        /// What a wrong answer gave beside what was right; nil for a right one.
        let said: WhatWasSaid?
        /// The sentences saying it, worded with the word on the doer's row as the setting said
        /// when the session opened; empty for a right answer and a typed miss.
        let saidSentences: [[SaidPhrase]]
        /// A right answer's readings, quoted; nil for a miss, and for a word with none.
        let readingLine: String?
    }
}

/// One saved answer and its place in its session: what a question row opens.
///
///     position 3 · the answer for تَنْصُرُ
///
/// Used by: the session's question rows (what a tap opens), the session screen's
/// destination, HistoryQuestionModel.
struct HistoryQuestion: Hashable {
    /// Its place in the session, from 1.
    let position: Int
    let answer: Answer
}
