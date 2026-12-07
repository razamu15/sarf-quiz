// The Stats | History page: one segment control over the figures and the saved sessions.

import SarfQuiz
import SwiftData
import SwiftUI

// CHOICE: the title is the app's own serif title, with a back chevron beside it,
// as the reviewed mockup draws it, and the system bar is hidden. The chevron goes
// back to wherever the page was pushed from, Home or More, as the edge swipe does;
// SwipeBackWithoutBar keeps that swipe with the bar hidden.
// CHOICE: both segments are kept in the page, each in its own scroll view, and the
// one not chosen is only hidden. Switching back finds each segment where it was left,
// scroll position and all, and neither model is made again.
/// The page the ways in open: a back chevron and the title, a Stats | History
/// control, and one segment under it at a time. Stats is showing first. With Show
/// history off the control and the History segment are gone, and the page is Stats
/// alone. Each segment reads its own data when it appears, as when coming back from
/// a session or a quiz.
///
///     ‹ Stats
///     [ Stats | History ]        only while Show history is on
///     …the chosen segment, in its own scroll
///
/// It sits in a navigation stack, pushed by Home's weak spots row or More's row. The
/// quiz that Drill these now and Same setup again open is the app's cover over the
/// tabs, so closing it lands back here.
///
/// Used by: statsAndHistoryDestination, for the Home and More tabs.
struct StatsAndHistoryScreen: View {
    @State private var model: StatsAndHistoryModel
    @Environment(\.dismiss) private var dismiss

    init(app: AppModel) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeStatsAndHistoryModel())
    }

    var body: some View {
        @Bindable var model = model
        VStack(spacing: Midad.space4) {
            VStack(spacing: Midad.space4) {
                HStack(alignment: .center, spacing: Midad.space1) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "chevron.backward")
                            .font(.system(size: 22, weight: .semibold))
                            .foregroundStyle(Midad.selectLine)
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityLabel(StatsAndHistoryCopy.back)
                    // The chevron's glyph lines up with the page margin, its tap area reaching past it.
                    .padding(.leading, -Midad.space3)
                    ScreenTitle(StatsAndHistoryCopy.title)
                }
                if model.showsHistory {
                    SegmentedRow(StatsAndHistorySegment.segments, selection: $model.segment)
                }
            }
            .padding(.horizontal, Midad.space4)
            ZStack {
                scroll { StatsSegment(model: model.stats) }
                    .showing(model.shownSegment == .stats)
                if model.showsHistory {
                    scroll { HistorySegment(model: model.history) }
                        .showing(model.shownSegment == .history)
                }
            }
        }
        .padding(.top, Midad.space2)
        .background(Midad.ground.ignoresSafeArea())
        // The title names the page on the back button of a session pushed over it.
        .navigationTitle(StatsAndHistoryCopy.title)
        .toolbar(.hidden, for: .navigationBar)
    }

    /// A segment's content in its own scroll, with the page's side margins.
    ///
    /// Used by: body, once per segment.
    private func scroll(@ViewBuilder content: () -> some View) -> some View {
        ScrollView {
            content()
                .padding(.horizontal, Midad.space4)
                .padding(.bottom, Midad.space10)
        }
    }

    /// Whether the page is pushed: asked for, and offered by the settings.
    ///
    /// Used by: statsAndHistoryDestination; StatsAndHistoryScreenTests.
    static func isPushed(_ isAsked: Binding<Bool>, in settings: Settings) -> Binding<Bool> {
        Binding(get: { isAsked.wrappedValue && settings.showsStatsAndHistory },
                set: { isAsked.wrappedValue = $0 })
    }
}

private extension View {
    /// Shown or not, but kept alive and in place either way: a hidden one can't
    /// be tapped or read out.
    ///
    /// Used by: the Stats | History screen, for the segment not chosen.
    func showing(_ isShown: Bool) -> some View {
        opacity(isShown ? 1 : 0)
            .allowsHitTesting(isShown)
            .accessibilityHidden(!isShown)
    }
}

#if DEBUG
/// The page over an app model whose history is kept in memory.
///
/// Used by: the previews below.
@MainActor private func previewPage() -> some View {
    let app = try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    return NavigationStack { StatsAndHistoryScreen(app: app) }
}

#Preview("StatsAndHistoryScreen · no history") { previewPage() }

#Preview("StatsAndHistoryScreen · no history, Night") { previewPage().preferredColorScheme(.dark) }
#endif
