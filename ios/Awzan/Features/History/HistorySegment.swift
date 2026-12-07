// The History segment: saved sessions under their days, newest first, each opening its session.

import SwiftData
import SwiftUI

// CHOICE: content, not a screen: the Stats | History screen gives the scroll view,
// the title and the navigation stack. A row pushes its session through
// navigationDestination(item:), declared here, so the screen registers nothing.
/// Every saved session, newest first, under a heading per local day; a row
/// opens its session. Older sessions are read a page at a time as the end of
/// the list comes into view. With nothing saved it is one worded card. Read
/// again each time it appears, as when coming back from a quiz.
///
///     Today
///     [ Sound verbs   21:30 · Break down the word   4 of 5 › ]
///     Yesterday
///     [ Custom setup  18:02 · Write the word   7 of 10 › ]
///
/// It must sit in a vertical ScrollView inside a NavigationStack, and not inside
/// a List or a lazy stack, where its destination would be ignored.
///
/// Used by: the Stats | History screen, as its History segment; the previews.
struct HistorySegment: View {
    let model: HistoryListModel
    /// The session a row opened, while its screen is pushed; nil otherwise.
    @State private var openedSession: PersistentIdentifier?

    var body: some View {
        // The lazy stack reads older pages only as its end comes into view.
        LazyVStack(alignment: .leading, spacing: Midad.space4) {
            switch model.content {
            case .notReadYet:
                EmptyView()
            case .noHistory:
                HistoryEmptyCard()
            case .unreadable:
                Hint(HistoryCopy.listUnreadable)
            case .sessions(let days, let olderSessions):
                ForEach(days) { day in
                    HistoryDaySection(day: day) { openedSession = $0 }
                }
                olderSessionsFooter(olderSessions)
            }
        }
        .onAppear { model.reload() }
        .navigationDestination(item: $openedSession) { sessionID in
            HistorySessionScreen(model: model.makeSessionModel(sessionID))
        }
    }

    /// What follows the last day: a marker that reads the next page as it comes
    /// into view, or the line saying it couldn't be read.
    ///
    /// Used by: the body, after the days.
    @ViewBuilder
    private func olderSessionsFooter(_ olderSessions: HistoryListModel.OlderSessions) -> some View {
        switch olderSessions {
        case .endOfHistory:
            EmptyView()
        case .mayFollow:
            ProgressView()
                .frame(maxWidth: .infinity)
                .onAppear { model.readOlder() }
        case .unreadable:
            Hint(HistoryCopy.olderUnreadable)
        }
    }
}

#if DEBUG
/// The segment over a history kept in memory, with nothing saved.
///
/// Used by: the previews below.
@MainActor private func previewSegment() -> some View {
    let app = try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    return NavigationStack {
        ScrollView {
            HistorySegment(model: app.makeHistoryListModel())
                .padding(Midad.space4)
        }
        .background(Midad.ground)
    }
}

#Preview("HistorySegment · no history") { previewSegment() }

#Preview("HistorySegment · no history, Night") { previewSegment().preferredColorScheme(.dark) }
#endif
