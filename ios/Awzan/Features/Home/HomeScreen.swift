// The Home tab.

import SarfQuiz
import SwiftData
import SwiftUI

/// The wordmark, one sentence, the Quick practice card, the rows that lead to
/// Practice, Tables and Stats, and a quotation. The sections do the drawing and
/// the model does the reading; this only puts them in order, and refreshes the
/// model each time Home appears and when a quiz cover over it closes. The sheet of what is
/// not covered yet opens over it.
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
    /// The topic the sheet of what is not covered yet is open on; nil when it is down.
    @State private var notCoveredYetTopic: NotCoveredYetTopic?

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
                    quickPractice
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
            // The list or the sheet has changed what is covered, over Home.
            .onChange(of: app.coverage.coverage) { model.findWords() }
            .sheet(item: $notCoveredYetTopic) { topic in
                NotCoveredYetSheet(topic: topic, coverage: app.coverage, examples: app.coverageExamples,
                                   playableTypes: app.playableTypes,
                                   seeWholeList: {
                                       notCoveredYetTopic = nil
                                       app.openCoverageList()
                                   },
                                   close: { notCoveredYetTopic = nil })
            }
        }
    }

    @ViewBuilder private var quickPractice: some View {
        switch model.quickPracticeCard {
        case .threeDrills:                              threeDrills(openCoverageList: nil)
        case .threeDrillsCoveringEverything:            threeDrills(openCoverageList: app.openCoverageList)
        case .oneTable(let table, let coverage):        covered([table], of: coverage)
        case .severalTables(let tables, let coverage):  covered(tables, of: coverage)
        case .noTableToAsk(let coverage):               covered([], of: coverage)
        }
    }

    @ViewBuilder private func threeDrills(openCoverageList: (() -> Void)?) -> some View {
        if let drill = model.quickPracticeDrill {
            HomeQuickPracticeSection(drill: Binding(get: { drill }, set: { model.quickPracticeDrill = $0 }),
                                     cannotStart: model.cannotStart[.drill(drill)],
                                     openCoverageList: openCoverageList) { start(.drill(drill)) }
        }
    }

    private func covered(_ askedTables: [CoveredTable], of coverage: Coverage) -> some View {
        HomeCoveredPracticeSection(askedTables: askedTables, coverage: coverage, examples: app.coverageExamples,
                                   playableTypes: app.playableTypes, cannotStart: model.cannotStart[.coveredMix],
                                   start: { start(.coveredMix) }, add: { notCoveredYetTopic = $0 })
    }

    private func start(_ quiz: HomeQuickQuiz) {
        Task { await model.start(quiz) }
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
