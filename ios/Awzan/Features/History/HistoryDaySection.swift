// One local day of the History list: its heading, and a row per session, newest first.

import SwiftData
import SwiftUI

/// One day's sessions: the day's heading, then its sessions in one group, newest
/// first, each with its score in questions. A tap opens the session.
///
///     Today
///     [ Sound verbs    21:30 · Break down the word   4 of 5 › ]
///     [ Endless        09:05 · Break down the word   23 of 31 › ]
///
/// Used by: HistorySegment, for each day.
struct HistoryDaySection: View {
    let day: HistoryListModel.Day
    /// What a row's tap does: open its session.
    let open: (PersistentIdentifier) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(day.heading)
            ListGroup {
                ForEach(day.rows) { row in
                    SessionRow(row.title, subtitle: row.subtitle, score: row.score) { open(row.sessionID) }
                }
            }
        }
    }
}
