// The More tab.

import SwiftData
import SwiftUI

/// The student's settings, then their stored history, then About, and in a
/// debug build the way to the debug page. The sections do the drawing and the
/// models do the reading and saving; this only puts them in order.
///
/// It is a navigation stack so the Licences row and the Stats and history row
/// can open their pages; the stack's own bar is hidden here, where the title is
/// drawn like the other tabs'.
///
/// Used by: RootView (the More tab).
struct MoreScreen: View {
    let app: AppModel
    let model: MoreModel
    let history: MoreHistoryModel

    /// Whether the Stats | History page is pushed. Set by the Stats and history row's tap.
    @State private var showsStatsAndHistory = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Midad.space6) {
                    Text(MoreCopy.screenTitle)
                        .typeStyle(.screenTitle)
                        .foregroundStyle(Midad.ink)
                        .accessibilityAddTraits(.isHeader)
                    MoreStudySection(model: model, openStatsAndHistory: { showsStatsAndHistory = true })
                    MoreYourDataSection(history: history)
                    MoreAboutSection(model: model)
                    #if DEBUG
                    MoreDebugSection(model: model)
                    #endif
                }
                .padding(.horizontal, Midad.space4)
                .padding(.top, Midad.space6)
                .padding(.bottom, Midad.space10)
            }
            .background(Midad.ground)
            .groundBehindTheStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .statsAndHistoryDestination(isPresented: $showsStatsAndHistory, app: app)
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
