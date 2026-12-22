// The main screen: four tabs.

import SwiftUI

/// The tab bar and what each tab shows, swiped between or picked from the bar,
/// the welcome screen or the coverage questions over them while either is up, the
/// Practice tour over them on the first visit to Practice, and the quiz cover over them
/// when one is up. Also applies the appearance setting, so every screen below follows it.
///
/// Used by: AppRoot.
struct RootView: View {
    let model: AppModel

    /// Where the Practice tour's targets are on screen, reported by the Practice tab.
    @State private var practiceGuideFrames = PracticeGuideFrames()

    var body: some View {
        @Bindable var model = model
        TabPager(selectedTab: model.selectedTab,
                 tabsAtRoot: model.tabStacks.tabsAtRoot,
                 layoutSettings: TabLayoutSettings(showsWhatASetupAsks: model.settings[.showWhatASetupAsks],
                                                  doerRowName: model.settings[.doerRowName]),
                 select: { model.selectedTab = $0 },
                 popToRoot: { model.tabStacks.popToRoot($0) },
                 startOver: { model.startOver($0) }) { tab in
            screen(for: tab)
                .tint(Midad.ink)
        }
        // The pager places the tab bar itself, and gives each screen the safe area above it.
        .ignoresSafeArea()
        // Under a screen that covers them, the tabs are out of VoiceOver's reach.
        .accessibilityHidden(tabsAreCovered)
        // Over the Practice page only; on another tab the tour waits for Practice to come back.
        .overlay {
            if let guide = model.practiceGuide, model.selectedTab == .practice {
                PracticeGuideLayer(guide: guide, frames: practiceGuideFrames)
            }
        }
        .overlay {
            if model.welcome != nil {
                WelcomeScreen(app: model)
            } else if let visit = model.coverageVisit {
                StartingPointScreen(app: model, visit: visit)
            }
        }
        // The tour waits for Practice on screen with nothing over it.
        .onChange(of: model.selectedTab == .practice && !tabsAreCovered, initial: true) { _, isPracticeInView in
            if isPracticeInView { model.startPracticeGuide() }
        }
        // The one quiz cover, over every tab and with no tab bar. The cover takes itself down.
        .fullScreenCover(item: $model.quizCover) { cover in
            QuizCoverScreen(cover: cover, lexicon: model.lexicon, conjugation: model.conjugation, stats: model.stats,
                            fullTableLabelling: model.settings.fullTableLabelling,
                            doerRowName: model.settings[.doerRowName],
                            showsWhyButtons: model.settings[.whyButtons],
                            showsWholeWord: model.settings[.wholeWordOnAnswerCard], startGuide: model.startQuizGuide(for:))
        }
        .preferredColorScheme(model.settings[.appearance].colorScheme)
    }

    /// Whether the welcome screen or the coverage questions are over the tabs.
    private var tabsAreCovered: Bool { model.welcome != nil || model.coverageVisit != nil }

    /// Each tab's screen.
    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .home: HomeScreen(app: model)
        case .practice:
            PracticeScreen(model: model.practice,
                           showsWhatASetupAsks: { model.settings[.showWhatASetupAsks] },
                           doerRowName: { model.settings[.doerRowName] },
                           openQuiz: model.openQuiz,
                           guide: { model.practiceGuide },
                           guideFrames: practiceGuideFrames,
                           coverageStore: model.coverage,
                           coverageExamples: model.coverageExamples,
                           openCoverageList: model.openCoverageList)
        case .tables: TablesScreen(model: model.tables)
        case .more: MoreScreen(app: model, model: model.more, history: model.moreHistory)
        }
    }
}

#Preview("Paper") {
    RootView(model: try! AppModel.load())
}

#Preview("Night") {
    RootView(model: try! AppModel.load())
        .preferredColorScheme(.dark)
}
