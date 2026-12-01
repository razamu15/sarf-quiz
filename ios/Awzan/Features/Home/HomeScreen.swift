// The Home tab.

import SarfQuiz
import SwiftData
import SwiftUI

/// The title, the stat strip, the drill in front with its Start, the other two
/// drills, and a quotation. The sections do the drawing and the model does the
/// reading; this only puts them in order, and refreshes the model each time
/// Home appears and when a quiz cover over it closes.
///
/// It is a navigation stack so the stat strip can open the Stats | History page,
/// while the setting offers it; the stack's own bar is hidden here, where the title
/// is drawn like the other tabs'.
///
/// Used by: RootView (the Home tab).
struct HomeScreen: View {
    let app: AppModel
    @State private var model: HomeModel
    /// Whether the Stats | History page is pushed. Set by the stat strip's tap.
    @State private var showsStatsAndHistory = false

    init(app: AppModel) {
        self.app = app
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeHomeModel())
    }

    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Midad.space4) {
                    Image(.abwabWordmark)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: wordmarkWidth)
                        .accessibilityLabel(HomeWording.screenTitle)
                        .accessibilityAddTraits(.isHeader)
                    if let historyStats = model.historyStats {
                        HomeStatsSection(historyStats: historyStats, opensStatsAndHistory: opensStatsAndHistory)
                    }
                    if let heroDrill = model.heroDrill {
                        let drill = heroDrill.drillPreset
                        HomeHeroSection(heroDrill: heroDrill, plan: model.plan(of: drill),
                                        cannotStart: model.cannotStart[drill]) { start(drill) }
                        HomeDrillListSection(drills: model.otherDrills, cannotStart: model.cannotStart, start: start)
                    }
                    if let quote = model.quote {
                        HomeQuoteSection(quote: quote)
                    }
                }
                .padding(.horizontal, Midad.space4)
                .padding(.top, Midad.space6)
                .padding(.bottom, Midad.space10)
            }
            .background(Midad.ground)
            .groundBehindTheStatusBar()
            .toolbar(.hidden, for: .navigationBar)
            .statsAndHistoryDestination(isPresented: $showsStatsAndHistory, app: app)
            .onAppear { model.refresh() }
            // A quiz over Home has closed: its answers change the numbers and the drill in front.
            .onChange(of: app.quizCover == nil) { _, isClosed in
                if isClosed { model.refresh() }
            }
        }
    }

    /// What a tap on the stat strip does: open the page while the setting offers
    /// it, nothing (the strip is not a button) otherwise.
    ///
    /// Used by: the body, for the stat strip.
    private var opensStatsAndHistory: (() -> Void)? {
        app.settings.showsStatsAndHistory ? { showsStatsAndHistory = true } : nil
    }

    private func start(_ drill: DrillPreset) {
        Task { await model.start(drill) }
    }
}

#if DEBUG
#Preview("HomeScreen · Paper") {
    HomeScreen(app: try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true)))
}

#Preview("HomeScreen · Night") {
    HomeScreen(app: try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true)))
        .preferredColorScheme(.dark)
}
#endif
