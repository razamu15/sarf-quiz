// The main screen: four tabs.

import SwiftUI

/// The tab bar and what each tab shows, and the quiz cover over them when one is
/// up. Also applies the appearance setting, so every screen below follows it.
///
/// Used by: AppRoot.
struct RootView: View {
    let model: AppModel

    var body: some View {
        @Bindable var model = model
        TabView(selection: $model.selectedTab) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    screen(for: tab)
                        .toolbarBackground(Midad.raised, for: .tabBar)
                        .toolbarBackgroundVisibility(.visible, for: .tabBar)
                }
            }
        }
        .tint(Midad.ink)
        // The one quiz cover, over every tab and with no tab bar. The cover takes itself down.
        .fullScreenCover(item: $model.quizCover) { cover in
            QuizCoverScreen(cover: cover, lexicon: model.lexicon, conjugation: model.conjugation, stats: model.stats)
        }
        .preferredColorScheme(model.settings[.appearance].colorScheme)
    }

    /// Each tab's screen. A tab with no screen yet shows its name.
    @ViewBuilder
    private func screen(for tab: AppTab) -> some View {
        switch tab {
        case .practice: PracticeScreen(model: model.practice, openQuiz: model.openQuiz)
        case .tables: TablesScreen(model: model.tables)
        case .more: MoreScreen(model: model.more, history: model.moreHistory)
        case .home: EmptyTab(title: tab.title)
        }
    }
}

/// Stands in for a tab's screen until it is built.
private struct EmptyTab: View {
    let title: String

    var body: some View {
        VStack(spacing: Midad.space2) {
            Text(title)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
            Text("Not built yet")
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkFaint)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Midad.ground)
    }
}

#Preview("Paper") {
    RootView(model: try! AppModel.load())
}

#Preview("Night") {
    RootView(model: try! AppModel.load())
        .preferredColorScheme(.dark)
}
