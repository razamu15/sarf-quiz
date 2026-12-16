// The Home tab.

import SarfQuiz
import SwiftData
import SwiftUI

/// The wordmark, one sentence, the Quick practice card, the rows that lead to
/// Practice, Tables and Stats, and a quotation. The sections do the drawing and
/// the model does the reading; this only puts them in order, and refreshes the
/// model each time Home appears and when a quiz cover over it closes.
///
/// It is a navigation stack so the weak spots row can open the Stats | History
/// page, while the setting offers it; the stack's own bar is hidden here, where the
/// wordmark is drawn. Whether the page is pushed is the app's tab stacks', so the
/// tab bar and the pager know when Home is at its root.
///
/// Used by: RootView (the Home tab).
struct HomeScreen: View {
    let app: AppModel
    @State private var model: HomeModel

    init(app: AppModel) {
        self.app = app
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: app.makeHomeModel())
    }

    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156

    var body: some View {
        NavigationStack {
            ScrollView {
                // CHOICE: the wordmark and its sentence sit together at `space4`; the
                // sections below them are `space6` apart.
                VStack(alignment: .leading, spacing: Midad.space6) {
                    VStack(alignment: .leading, spacing: Midad.space4) {
                        Image(.abwabWordmark)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: wordmarkWidth)
                            .accessibilityLabel(AppWording.name)
                            .accessibilityAddTraits(.isHeader)
                        Text(AppWording.tagline)
                            // CHOICE: `reading` (19/26, the serif's italic); the design sets the
                            // sentence at 20/27 upright, which no type style holds.
                            .typeStyle(.reading)
                            .foregroundStyle(Midad.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if let drill = model.quickPracticeDrill {
                        HomeQuickPracticeSection(drill: Binding(get: { drill },
                                                                set: { model.quickPracticeDrill = $0 }),
                                                 cannotStart: model.cannotStart[drill]) { start(drill) }
                    }
                    HomeDestinationsSection(destinations: model.destinations, go: app.go(to:))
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
            .statsAndHistoryDestination(isPresented: app.tabStacks.homeShowsStatsAndHistory, app: app)
            .onAppear { model.refresh() }
            // A quiz over Home has closed: its answers change the last drill and the rows.
            .onChange(of: app.quizCover == nil) { _, isClosed in
                if isClosed { model.refresh() }
            }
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

#Preview("HomeScreen · largest text") {
    HomeScreen(app: try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true)))
        .environment(\.dynamicTypeSize, .accessibility5)
}
#endif
