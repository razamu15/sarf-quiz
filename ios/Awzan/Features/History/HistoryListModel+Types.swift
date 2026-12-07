// The values the History list hands its segment: what the list shows, a day of sessions, one row, and whether older sessions follow.

import Foundation
import SwiftData

extension HistoryListModel {
    /// What the list shows, as last read.
    ///
    ///     no session saved            noHistory              one worded card
    ///     three sessions, two days    sessions([Today, Yesterday], .endOfHistory)
    ///     the first read failed       unreadable             one worded line, never "no sessions"
    ///
    /// Used by: HistoryListModel.content, HistorySegment.
    enum Content: Equatable {
        /// Not read yet: the segment hasn't appeared.
        case notReadYet
        /// No session is saved.
        case noHistory
        /// The sessions read so far, newest first, under their local days.
        case sessions(days: [Day], olderSessions: OlderSessions)
        /// The first page couldn't be read, so nothing is known.
        case unreadable
    }

    /// Whether older sessions follow the ones read so far.
    ///
    /// Used by: Content.sessions; HistorySegment, which reads the next page when the
    /// end of the list comes into view.
    enum OlderSessions: Equatable {
        /// The last page read was short: every session is shown.
        case endOfHistory
        /// The last page read was full, so another may follow.
        case mayFollow
        /// The next page couldn't be read; what was read stays shown.
        case unreadable
    }

    /// One local day of sessions, newest first.
    ///
    ///     Yesterday   Custom setup 7 of 10 · Sound verbs 4 of 5
    ///
    /// Used by: Content.sessions, HistoryDaySection.
    struct Day: Equatable, Identifiable {
        /// The day's first instant in the list's calendar.
        let startOfDay: Date
        /// `Today`, `Yesterday`, `Monday 30 November`.
        let heading: String
        let rows: [Row]

        var id: Date { startOfDay }
    }

    /// One session, as its row shows it, ready to draw.
    ///
    ///     Sound verbs   21:30 · Break down the word   4 of 5
    ///
    /// Used by: Day.rows, HistoryDaySection.
    struct Row: Equatable, Identifiable {
        /// The saved session the row opens.
        let sessionID: PersistentIdentifier
        /// What started it: `Sound verbs`.
        let title: String
        /// When, and its quiz type: `21:30 · Break down the word`.
        let subtitle: String
        /// Questions right of questions answered: `4 of 5`.
        let score: String

        var id: PersistentIdentifier { sessionID }
    }
}
