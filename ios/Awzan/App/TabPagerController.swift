// The four tabs' screens side by side in a sideways pager, over the system tab bar.

import UIKit

// CHOICE: a paging UIScrollView, not a pan driving the tab bar controller's
// transition: the system then settles a swipe, rubber-bands at the ends, and
// hands a mostly-vertical drag to the screen's own scroll view, as every
// paging app does. The tab bar is the system's UITabBar, docked under it.
/// Holds each tab's screen in its own hosting controller, side by side in a paging
/// scroll view, with the system tab bar under them. A sideways swipe drags the next
/// tab's screen in beside the current one; when it is let go, the tab bar selects
/// the tab it settles on. A tap on the tab bar switches at once.
///
/// Only the tab at rest has its live screen in the view hierarchy; a tab a swipe
/// uncovers shows a still of itself (see TabPagerPages). So a screen appears, and
/// reads its data, when the pager settles on it, as after a tap on its tab; and
/// VoiceOver, the keyboard and the status-bar tap only ever meet the screen that is up.
///
/// Used by: TabPager.
final class TabPagerController: UIViewController {
    /// The tab on screen, or the one a released swipe is settling on.
    private(set) var currentTab: AppTab

    /// The tabs showing their own screen, nothing pushed. Paging is on only at one of them.
    var tabsAtRoot: Set<AppTab> {
        didSet { if tabsAtRoot != oldValue { updatePaging() } }
    }

    /// The settings that change how a tab is laid out. A change drops every still, as
    /// a change of colours or text size does.
    var layoutSettings: TabLayoutSettings {
        didSet { if layoutSettings != oldValue { pagesInPager.forgetStills() } }
    }

    let scrollView = UIScrollView()
    let tabBar = UITabBar()
    private let pages: [AppTab: UIViewController]
    /// What the scroll view holds for each tab: its live screen, or a still.
    private let pagesInPager: TabPagerPages
    /// Tells the app which tab is on screen, after a swipe or a tap.
    private let select: @MainActor (AppTab) -> Void
    /// Pops a tab back to its own screen, after a second tap on its tab.
    private let popToRoot: @MainActor (AppTab) -> Void
    /// Puts a tab back as it is when first opened, after a second tap on its tab
    /// at its own screen.
    private let startOver: @MainActor (AppTab) -> Void

    /// The pager's arithmetic for its present width; nil until it is first laid out.
    private var paging: TabPaging?
    /// Where a released swipe is headed, kept only when Reduce Motion is on.
    private var reduceMotionTarget: CGPoint?
    /// True while the pager sets its own offset. Stopping a slide under way reports
    /// the slide's end at the old offset, which is not where the pager comes to rest.
    private var isPlacing = false

    /// - Parameter takeStill: makes the still a swipe shows of a tab it uncovers;
    ///   a test hands in its own, since a view in no window draws nothing.
    init(pages: [AppTab: UIViewController], currentTab: AppTab, tabsAtRoot: Set<AppTab>,
         layoutSettings: TabLayoutSettings,
         select: @escaping @MainActor (AppTab) -> Void, popToRoot: @escaping @MainActor (AppTab) -> Void,
         startOver: @escaping @MainActor (AppTab) -> Void,
         takeStill: @escaping @MainActor (UIView) -> UIView? = { $0.snapshotView(afterScreenUpdates: false) }) {
        precondition(Set(pages.keys) == Set(AppTab.allCases), "The pager holds one page per tab")
        self.pages = pages
        pagesInPager = TabPagerPages(pages: pages, in: scrollView, takeStill: takeStill)
        self.currentTab = currentTab
        self.tabsAtRoot = tabsAtRoot
        self.layoutSettings = layoutSettings
        self.select = select
        self.popToRoot = popToRoot
        self.startOver = startOver
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("TabPagerController is made in code")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        // What a drag past Home or More uncovers.
        view.backgroundColor = UIColor(resource: .ground)
        for tab in TabPaging.tabsInOrder {
            guard let page = pages[tab] else { continue }
            addChild(page)
            page.didMove(toParent: self)
        }
        setUpScrollView()
        setUpTabBar()
        view.addSubview(scrollView)
        view.addSubview(tabBar)
        NotificationCenter.default.addObserver(self, selector: #selector(assistiveTechnologyChanged),
                                               name: UIAccessibility.voiceOverStatusDidChangeNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(assistiveTechnologyChanged),
                                               name: UIAccessibility.switchControlStatusDidChangeNotification, object: nil)
        registerForTraitChanges([UITraitUserInterfaceStyle.self, UITraitPreferredContentSizeCategory.self]) {
            (self: Self, _: UITraitCollection) in
            self.pagesInPager.forgetStills()
        }
    }

    private func setUpScrollView() {
        scrollView.delegate = self
        scrollView.isPagingEnabled = true
        scrollView.isDirectionalLockEnabled = true
        scrollView.alwaysBounceVertical = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.showsVerticalScrollIndicator = false
        scrollView.contentInsetAdjustmentBehavior = .never
        // A tap on the status bar is for the screen's own scroll view.
        scrollView.scrollsToTop = false
        // A button is pressed as soon as it is touched, as it is without the pager.
        scrollView.delaysContentTouches = false
        scrollView.keyboardDismissMode = .onDrag
    }

    private func setUpTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(resource: .raised)
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = UIColor(resource: .ink)
        tabBar.items = TabPaging.tabsInOrder.map { tab in
            UITabBarItem(title: tab.title, image: UIImage(systemName: tab.systemImage), selectedImage: nil)
        }
        // Equal slots across the bar, as a phone's bar lays them out anyway; the large
        // content viewer below finds a tab by its slot.
        tabBar.itemPositioning = .fill
        tabBar.selectedItem = item(for: currentTab)
        tabBar.delegate = self
        // At the accessibility text sizes a long press shows the tab large, as a tab
        // bar controller's bar does; a bar on its own needs the interaction added.
        tabBar.addInteraction(UILargeContentViewerInteraction(delegate: self))
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let bounds = view.bounds
        guard bounds.width > 0 else { return }
        // The bar's fitting height counts its own safe area once it is in place; its items' height doesn't.
        let itemsHeight = tabBar.sizeThatFits(bounds.size).height - tabBar.safeAreaInsets.bottom
        let barHeight = itemsHeight + view.safeAreaInsets.bottom
        tabBar.frame = CGRect(x: 0, y: bounds.height - barHeight, width: bounds.width, height: barHeight)
        let paging = TabPaging(pageWidth: bounds.width)
        scrollView.frame = bounds
        for tab in TabPaging.tabsInOrder {
            guard let page = pages[tab] else { continue }
            // Each screen ends at the tab bar's top, as in a tab bar controller.
            if page.additionalSafeAreaInsets.bottom != itemsHeight {
                page.additionalSafeAreaInsets.bottom = itemsHeight
            }
        }
        pagesInPager.layOut { pageFrame(of: $0, in: paging) }
        guard paging != self.paging else { return }
        self.paging = paging
        scrollView.contentSize = CGSize(width: paging.contentWidth, height: bounds.height)
        scrollView.contentOffset = CGPoint(x: paging.pageOrigin(of: currentTab), y: 0)
        settle()
    }

    private func pageFrame(of tab: AppTab, in paging: TabPaging) -> CGRect {
        CGRect(x: paging.pageOrigin(of: tab), y: 0, width: paging.pageWidth, height: view.bounds.height)
    }

    // MARK: Which tab is on screen

    /// Shows the tab the app has selected, at once. Nothing happens when it is the
    /// tab already on screen, or the one a swipe is settling on.
    ///
    /// Used by: TabPager, when the app's selected tab changes.
    func show(_ tab: AppTab) {
        guard tab != currentTab else { return }
        jump(to: tab)
    }

    /// Puts the tab's page on screen with no slide, stopping any swipe still settling.
    private func jump(to tab: AppTab) {
        if isAtRest {
            pagesInPager.keepStill(of: currentTab)
        }
        currentTab = tab
        tabBar.selectedItem = item(for: tab)
        guard let paging else { return }
        place(at: paging.pageOrigin(of: tab))
    }

    /// Moves the pager to an offset with no slide, stopping any slide under way, and
    /// settles there.
    private func place(at offset: CGFloat) {
        isPlacing = true
        scrollView.setContentOffset(CGPoint(x: offset, y: 0), animated: false)
        isPlacing = false
        settle()
        // No slide is left under way to be stopped by turning paging off.
        scrollView.isScrollEnabled = allowsPaging
    }

    /// The tab bar and the app follow the tab; it does not move the pager.
    private func choose(_ tab: AppTab) {
        tabBar.selectedItem = item(for: tab)
        guard tab != currentTab else { return }
        currentTab = tab
        select(tab)
    }

    /// The pager has come to rest: the tab at rest is the chosen one, its screen
    /// comes live, and every other screen and still leaves the view hierarchy.
    private func settle() {
        guard let paging else { return }
        reduceMotionTarget = nil
        let settled = paging.tab(atOffset: scrollView.contentOffset.x)
        pagesInPager.settle(on: settled, at: pageFrame(of: settled, in: paging))
        choose(settled)
        updatePaging()
    }

    /// Whether the pager is still, with the tab on screen filling it.
    private var isAtRest: Bool {
        !scrollView.isDragging && !scrollView.isDecelerating
    }

    // MARK: When it pages

    /// Turns paging on or off for the tab on screen. Left alone mid-swipe, since
    /// turning scrolling off stops a swipe where it is; the swipe's settle applies it.
    private func updatePaging() {
        guard isAtRest else { return }
        scrollView.isScrollEnabled = allowsPaging
    }

    private var allowsPaging: Bool {
        TabPaging.pages(
            tabIsAtRoot: tabsAtRoot.contains(currentTab),
            assistiveTechnologyIsRunning: UIAccessibility.isVoiceOverRunning || UIAccessibility.isSwitchControlRunning)
    }

    @objc private func assistiveTechnologyChanged() {
        updatePaging()
    }

    // MARK: A second tap on the tab on screen

    // CHOICE: a second tap pops the tab to its own screen, or at its own screen
    // scrolls it to the top, as SwiftUI's tab view did. The scroll view scrolled is
    // the first in the screen that takes the status bar's tap.
    /// Pops the tab back to its own screen. At its own screen, puts the tab back as
    /// it was first opened (Tables' empty search) and scrolls it to the top.
    private func tappedAgain(_ tab: AppTab) {
        guard tabsAtRoot.contains(tab) else {
            popToRoot(tab)
            return
        }
        // No field has focus on a first open, so starting over ends any typing.
        pages[tab]?.viewIfLoaded?.endEditing(true)
        startOver(tab)
        var queue: [UIView] = pages[tab]?.viewIfLoaded.map { [$0] } ?? []
        while !queue.isEmpty {
            let view = queue.removeFirst()
            if let screenScroll = view as? UIScrollView, screenScroll.scrollsToTop, !screenScroll.isHidden {
                screenScroll.setContentOffset(CGPoint(x: screenScroll.contentOffset.x,
                                                      y: -screenScroll.adjustedContentInset.top), animated: true)
                return
            }
            queue.append(contentsOf: view.subviews)
        }
    }

    // MARK: Tab bar items

    private func item(for tab: AppTab) -> UITabBarItem? {
        guard let position = TabPaging.tabsInOrder.firstIndex(of: tab) else { return nil }
        return tabBar.items?[position]
    }

    private func tab(for item: UITabBarItem) -> AppTab? {
        guard let position = tabBar.items?.firstIndex(of: item) else { return nil }
        return TabPaging.tabsInOrder[position]
    }
}

extension TabPagerController: UITabBarDelegate {
    /// A tap on a tab switches to it at once, mid-swipe too; a tap on the tab
    /// already at rest on screen is a second tap.
    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        guard let tab = tab(for: item) else { return }
        if tab == currentTab && isAtRest {
            tappedAgain(tab)
        } else {
            jump(to: tab)
            select(tab)
        }
    }
}

extension TabPagerController: UILargeContentViewerInteractionDelegate {
    /// The tab under a long press on the bar, shown large.
    func largeContentViewerInteraction(_ interaction: UILargeContentViewerInteraction,
                                       itemAt point: CGPoint) -> (any UILargeContentViewerItem)? {
        TabBarLargeContent(tab: TabPaging.tab(atBarOffset: point.x, barWidth: tabBar.bounds.width))
    }

    /// Letting go on a tab picks it, as a tap would.
    func largeContentViewerInteraction(_ interaction: UILargeContentViewerInteraction,
                                       didEndOn item: (any UILargeContentViewerItem)?, at point: CGPoint) {
        guard let content = item as? TabBarLargeContent, let barItem = self.item(for: content.tab) else { return }
        tabBar.selectedItem = barItem
        tabBar(tabBar, didSelect: barItem)
    }
}

extension TabPagerController: UIScrollViewDelegate {
    /// A swipe from rest starts: the tab on screen keeps a still of itself, for a swipe back to show.
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        guard !scrollView.isDecelerating else { return }
        pagesInPager.keepStill(of: currentTab)
    }

    /// A tab comes on screen as the swipe first uncovers it, and stays until the pager settles.
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard let paging else { return }
        for tab in paging.tabsOnScreen(atOffset: scrollView.contentOffset.x) {
            pagesInPager.uncover(tab, at: pageFrame(of: tab, in: paging))
        }
    }

    /// The finger lifts: the tab bar moves to the tab the swipe will settle on.
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint,
                                   targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        guard let paging else { return }
        choose(paging.tab(atOffset: targetContentOffset.pointee.x))
        // CHOICE: with Reduce Motion the page lands at once when let go, as the
        // app's sheets do, rather than sliding the rest of the way.
        reduceMotionTarget = UIAccessibility.isReduceMotionEnabled ? targetContentOffset.pointee : nil
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate { settle() }
    }

    func scrollViewWillBeginDecelerating(_ scrollView: UIScrollView) {
        guard let target = reduceMotionTarget else { return }
        place(at: target.x)
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        guard !isPlacing else { return }
        settle()
    }

    func scrollViewDidEndScrollingAnimation(_ scrollView: UIScrollView) {
        guard !isPlacing else { return }
        settle()
    }
}
