// What the History segment's list shows: saved sessions newest first, a page at a time, under their local days.

import Foundation
import Observation
import SarfQuiz
import SwiftData

/// The saved sessions, newest first, read a page at a time as the list scrolls,
/// and grouped under the local day each started on. Read again each time the
/// segment appears, since a session may have been played since.
///
///     model.reload()        content   sessions([Today: Sound verbs 4 of 5], .endOfHistory)
///     model.readOlder()     appends the next page, when the end of the list shows
///
/// It deletes nothing: Delete my history stays on More.
///
/// Used by: HistorySegment (draws it, reloads it, asks for older pages);
/// AppModel.makeHistoryListModel; HistoryListModelTests.
@MainActor @Observable
final class HistoryListModel {
    /// Every session read so far, newest first.
    private var summaries: [SessionSummary] = []
    /// Whether the last read worked, and whether older sessions follow.
    private var readState: ReadState = .notReadYet

    /// Where the last read left the list.
    private enum ReadState {
        case notReadYet
        case read(OlderSessions)
        case failed
    }

    // CHOICE: the reads are handed in as functions, as the app's history browser
    // gives them, so a test can make one fail.
    @ObservationIgnored private let readSummaries: @MainActor (_ offset: Int, _ limit: Int) throws -> [SessionSummary]
    @ObservationIgnored private let calendar: Calendar
    @ObservationIgnored private let now: () -> Date

    /// Makes the model of one session's screen, for a row's tap.
    @ObservationIgnored let makeSessionModel: @MainActor (PersistentIdentifier) -> HistorySessionModel

    /// How many sessions one read brings.
    ///
    /// Used by: reload(), readOlder(); HistoryListModelTests.
    static let pageSize = 30

    /// - Parameters:
    ///   - readSummaries: a page of saved sessions, newest first.
    ///   - makeSessionModel: the model of one session's screen.
    ///   - calendar: the calendar days and times are read in: the phone's.
    ///   - now: the clock Today and Yesterday are read by.
    init(readSummaries: @escaping @MainActor (_ offset: Int, _ limit: Int) throws -> [SessionSummary],
         makeSessionModel: @escaping @MainActor (PersistentIdentifier) -> HistorySessionModel,
         calendar: Calendar, now: @escaping () -> Date) {
        self.readSummaries = readSummaries
        self.makeSessionModel = makeSessionModel
        self.calendar = calendar
        self.now = now
    }

    // CHOICE: a reload reads as many sessions as are already shown, at least a page,
    // so coming back from a session leaves the list where it was.
    /// Reads the sessions again from the newest. A read that fails says so in
    /// place of the list; it never shows as no sessions.
    ///
    /// Used by: HistorySegment, each time it appears.
    func reload() {
        let limit = max(Self.pageSize, summaries.count)
        do {
            let page = try readSummaries(0, limit)
            summaries = page
            readState = .read(page.count < limit ? .endOfHistory : .mayFollow)
        } catch {
            summaries = []
            readState = .failed
        }
    }

    /// Reads the next page of older sessions, when the last read said one may
    /// follow. A page that fails leaves what is shown and says so at the end.
    ///
    /// Used by: HistorySegment, when the end of the list comes into view.
    func readOlder() {
        guard case .read(.mayFollow) = readState else { return }
        do {
            let page = try readSummaries(summaries.count, Self.pageSize)
            summaries += page
            readState = .read(page.count < Self.pageSize ? .endOfHistory : .mayFollow)
        } catch {
            readState = .read(.unreadable)
        }
    }

    /// What the list shows now, each row worded, under its local day.
    ///
    /// Used by: HistorySegment.
    var content: Content {
        switch readState {
        case .notReadYet:
            return .notReadYet
        case .failed:
            return .unreadable
        case .read(let olderSessions):
            if summaries.isEmpty { return .noHistory }
            return .sessions(days: days(at: now()), olderSessions: olderSessions)
        }
    }

    /// The sessions read so far under their local days, newest first. Sessions
    /// come newest first, so each day's are together.
    ///
    ///     21:30 and 09:05 today, 23:40 yesterday   →   Today [21:30, 09:05] · Yesterday [23:40]
    ///
    /// Used by: content.
    private func days(at now: Date) -> [Day] {
        var days: [Day] = []
        var rows: [Row] = []
        var currentDay: Date?
        for summary in summaries {
            let day = calendar.startOfDay(for: summary.startedAt)
            if let currentDay, currentDay != day {
                days.append(Day(startOfDay: currentDay,
                                heading: HistoryWording.dayHeading(currentDay, now: now, calendar: calendar), rows: rows))
                rows = []
            }
            currentDay = day
            rows.append(Row(sessionID: summary.sessionID, title: HistoryWording.title(of: summary.sessionKind),
                            subtitle: HistoryWording.rowSubtitle(summary, calendar: calendar),
                            score: HistoryWording.score(summary.score)))
        }
        if let currentDay {
            days.append(Day(startOfDay: currentDay,
                            heading: HistoryWording.dayHeading(currentDay, now: now, calendar: calendar), rows: rows))
        }
        return days
    }
}
