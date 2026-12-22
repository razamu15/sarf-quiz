// The More tab.

import SwiftData
import SwiftUI

/// The student's Study settings, the Full table settings, then their stored history, then About (with How
/// it works, which opens the welcome screen again), and in a
/// debug build the way to the debug page. The sections do the drawing and the
/// models do the reading and saving; this only puts them in order.
///
/// It is a navigation stack so the Licences row and the Stats and history row
/// can open their pages; the stack's own bar is hidden here, where the title is
/// drawn like the other tabs'. Which page is pushed is the app's tab stacks', so
/// the tab bar and the pager know when More is at its root.
///
/// Used by: RootView (the More tab).
struct MoreScreen: View {
    let app: AppModel
    let model: MoreModel
    let history: MoreHistoryModel

    var body: some View {
        let stacks = app.tabStacks
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Midad.space6) {
                    Text(MoreCopy.screenTitle)
                        .typeStyle(.screenTitle)
                        .foregroundStyle(Midad.ink)
                        .accessibilityAddTraits(.isHeader)
                    MoreStudySection(model: model, openCoverageList: app.openCoverageList,
                                     openStatsAndHistory: { stacks.more = .statsAndHistory })
                    MoreFullTableSection(model: model)
                    MoreYourDataSection(history: history)
                    MoreAboutSection(model: model, showsLicences: stacks.moreShows(.licences), openWelcome: app.openWelcome)
                    #if DEBUG
                    MoreDebugSection(model: model, showsDebugPage: stacks.moreShows(.debug))
                    #endif
                }
                .padding(.horizontal, Midad.space4)
                .padding(.top, Midad.space6)
                .padding(.bottom, Midad.space10)
            }
            .background(Midad.ground)
            .groundBehindTheStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .statsAndHistoryDestination(isPresented: stacks.moreShows(.statsAndHistory), app: app)
        }
    }
}

#if DEBUG
@MainActor private func previewScreen() -> some View {
    MoreScreen(app: try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true)),
               model: MoreModel(settings: Settings(), bundle: .main),
               history: MoreHistoryModel(countStoredQuestions: { 2341 }, deleteAllHistory: {}))
}

#Preview("MoreScreen · Paper") { previewScreen() }

#Preview("MoreScreen · Night") { previewScreen().preferredColorScheme(.dark) }
#endif
