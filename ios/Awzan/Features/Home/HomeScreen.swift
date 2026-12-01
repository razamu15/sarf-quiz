// The Home tab.

import SarfQuiz
import SwiftData
import SwiftUI

/// The title, the stat strip, the drill in front with its Start, the other two
/// drills, and a quotation. The sections do the drawing and the model does the
/// reading; this only puts them in order, and refreshes the model each time
/// Home appears and when a quiz cover over it closes.
///
/// Used by: RootView (the Home tab).
struct HomeScreen: View {
    let app: AppModel
    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156
    @State private var model: HomeModel

    init(app: AppModel) {
        self.app = app
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeHomeModel())
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                Image(.abwabWordmark)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: wordmarkWidth)
                    .accessibilityLabel(HomeWording.screenTitle)
                    .accessibilityAddTraits(.isHeader)
                if let historyStats = model.historyStats {
                    HomeStatsSection(historyStats: historyStats)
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
        .onAppear { model.refresh() }
        // A quiz over Home has closed: its answers change the numbers and the drill in front.
        .onChange(of: app.quizCover == nil) { _, isClosed in
            if isClosed { model.refresh() }
        }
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
