// Whether the Stats | History page is offered, and how a screen is let push it.

import SwiftUI

extension Settings {
    // CHOICE: one gate, read by every way in and by the destination itself, so a
    // way in that forgot to check cannot open the page.
    /// Whether the Stats | History page can be reached. It is the `detailedStats`
    /// lever, on in every build; only a debug build lets anyone turn it off.
    ///
    /// Used by: Home's weak spots row (HomeModel), More's Study section, and
    /// statsAndHistoryDestination.
    var showsStatsAndHistory: Bool { self[.detailedStats] }

    /// Whether the Stats page has its History segment. Read only while the page is offered.
    ///
    /// Used by: the Stats page, More's Study section and its row for the page.
    var showsHistory: Bool { self[.showHistory] }
}

extension View {
    /// Pushes the Stats | History page when `isPresented` is set, in the
    /// navigation stack around this view, while the setting offers it. It stays
    /// unpushed with the setting off, whatever `isPresented` says, and is taken
    /// down if the setting is turned off while it is up.
    ///
    ///     ScrollView { … }.statsAndHistoryDestination(isPresented: $showsStatsAndHistory, app: app)
    ///
    /// Used by: the Home screen and the More screen, each in its own navigation stack.
    func statsAndHistoryDestination(isPresented: Binding<Bool>, app: AppModel) -> some View {
        navigationDestination(isPresented: StatsAndHistoryScreen.isPushed(isPresented, in: app.settings)) {
            StatsAndHistoryScreen(app: app)
        }
    }
}
