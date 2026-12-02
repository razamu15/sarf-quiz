// What the tab pager's scroll view holds for each tab: its live screen, or a still of it as it was left.

import UIKit

// CHOICE: a tab a swipe uncovers is shown as a still, not its live screen, so it
// neither appears nor reads its data mid-drag. Home reads its history when it
// appears, on the main thread, which held a drag still for about 0.2 s with 1,800
// answers saved. It reads when the pager settles on it, as after a tap on its tab.
/// Each tab's place in the pager. The tab at rest has its live screen in the
/// scroll view. A tab a swipe uncovers shows a still of how it looked when it was
/// last left, until the pager settles on it and its live screen takes the still's
/// place. A tab with no still yet, such as one never left, comes live as it is uncovered.
///
///     pages.keepStill(of: .home)              // Home is about to be swiped away
///     pages.uncover(.home, at: frame)         // a swipe back shows the still
///     pages.settle(on: .home, at: frame)      // and Home comes live when the pager rests
///
/// Used by: TabPagerController.
@MainActor
final class TabPagerPages {
    private let pages: [AppTab: UIViewController]
    private let scrollView: UIScrollView
    /// Takes a still of a screen as it is drawn now, or nil when it can't.
    private let takeStill: @MainActor (UIView) -> UIView?

    /// Each tab's still, as it looked when last left. A tab that comes live loses its still.
    private var stills: [AppTab: UIView] = [:]
    /// The tabs whose live screen is in the scroll view.
    private(set) var liveTabs: Set<AppTab> = []

    init(pages: [AppTab: UIViewController], in scrollView: UIScrollView,
         takeStill: @escaping @MainActor (UIView) -> UIView?) {
        self.pages = pages
        self.scrollView = scrollView
        self.takeStill = takeStill
    }

    /// Keeps a still of a live tab as it is drawn now, for a swipe back to show.
    /// Called while the tab still fills the screen, just before it may leave.
    func keepStill(of tab: AppTab) {
        guard liveTabs.contains(tab), let screen = pages[tab]?.viewIfLoaded else { return }
        stills[tab]?.removeFromSuperview()
        guard let still = takeStill(screen) else {
            stills[tab] = nil
            return
        }
        still.isUserInteractionEnabled = false
        still.accessibilityElementsHidden = true
        stills[tab] = still
    }

    /// Shows a tab a swipe uncovers: its still if it has one, else its live screen.
    /// Nothing changes for a tab already shown.
    func uncover(_ tab: AppTab, at frame: CGRect) {
        guard !liveTabs.contains(tab) else { return }
        guard let still = stills[tab] else {
            showLive(tab, at: frame)
            return
        }
        guard still.superview !== scrollView else { return }
        still.frame = frame
        scrollView.addSubview(still)
    }

    /// The pager rests on a tab: its live screen in place of any still, and every
    /// other tab's screen and still out of the scroll view. The stills are kept.
    func settle(on tab: AppTab, at frame: CGRect) {
        showLive(tab, at: frame)
        for other in liveTabs where other != tab {
            liveTabs.remove(other)
            pages[other]?.viewIfLoaded?.removeFromSuperview()
        }
        for still in stills.values {
            still.removeFromSuperview()
        }
    }

    /// Drops every still, as when the colours, the text size or a layout setting
    /// change and a still would show the old ones.
    func forgetStills() {
        for still in stills.values {
            still.removeFromSuperview()
        }
        stills = [:]
    }

    /// Moves every live screen to its place for a new page width.
    func layOut(frame: (AppTab) -> CGRect) {
        for tab in liveTabs {
            pages[tab]?.viewIfLoaded?.frame = frame(tab)
        }
    }

    private func showLive(_ tab: AppTab, at frame: CGRect) {
        stills[tab]?.removeFromSuperview()
        stills[tab] = nil
        guard !liveTabs.contains(tab), let page = pages[tab] else { return }
        liveTabs.insert(tab)
        page.view.frame = frame
        scrollView.addSubview(page.view)
    }
}
