// The sideways tab pager and its tab bar, as a SwiftUI view.

import SwiftUI
import UIKit

/// The four tabs' screens side by side under the system tab bar, swiped
/// between or picked from the bar. Each screen is made once, so it keeps its state
/// for as long as the app is open. The app's selected tab is the one owner of
/// which tab is on screen: the pager follows it, and tells it each swipe and tap.
///
///     TabPager(selectedTab: model.selectedTab, tabsAtRoot: …, layoutSettings: …, select: …, popToRoot: …,
///              startOver: …) { tab in
///         screen(for: tab)
///     }
///
/// It fills the screen, bars included: it places the tab bar itself and gives
/// each screen the safe area above it.
///
/// Used by: RootView.
struct TabPager<Page: View>: UIViewControllerRepresentable {
    let selectedTab: AppTab
    /// The tabs showing their own screen, nothing pushed over it.
    let tabsAtRoot: Set<AppTab>
    /// The settings that change how a tab is laid out; a change drops every still.
    let layoutSettings: TabLayoutSettings
    /// Sets the app's selected tab, after a swipe or a tap on the bar.
    let select: @MainActor (AppTab) -> Void
    /// Pops a tab back to its own screen, after a second tap on its tab.
    let popToRoot: @MainActor (AppTab) -> Void
    /// Puts a tab back as it is when first opened, after a second tap on its tab
    /// at its own screen.
    let startOver: @MainActor (AppTab) -> Void
    /// Each tab's screen, asked for once per tab.
    @ViewBuilder let page: (AppTab) -> Page

    func makeUIViewController(context: Context) -> TabPagerController {
        var pages: [AppTab: UIViewController] = [:]
        for tab in AppTab.allCases {
            pages[tab] = UIHostingController(rootView: page(tab))
        }
        return TabPagerController(pages: pages, currentTab: selectedTab, tabsAtRoot: tabsAtRoot,
                                  layoutSettings: layoutSettings, select: select, popToRoot: popToRoot,
                                  startOver: startOver)
    }

    func updateUIViewController(_ controller: TabPagerController, context: Context) {
        controller.tabsAtRoot = tabsAtRoot
        controller.layoutSettings = layoutSettings
        controller.show(selectedTab)
    }
}
