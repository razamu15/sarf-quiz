// Where each tab's page sits in the sideways pager, which tabs a scroll shows, which tab a point on the bar is, and when it may page.

import CoreGraphics

/// The pager's arithmetic: the tabs side by side in the tab bar's order, Home's
/// page at the left edge, each page as wide as the screen. No page lies before
/// Home or after More, so a drag past either end shows no other tab.
///
///     let paging = TabPaging(pageWidth: 402)
///     paging.tabsOnScreen(atOffset: 201)   // [.home, .practice], half of each
///     paging.tab(atOffset: 804)            // .tables
///
/// Used by: TabPagerController; TabPagingTests.
struct TabPaging: Equatable {
    /// The width of one page: the pager's own width.
    let pageWidth: CGFloat

    /// The tabs in the order their pages lie, left to right, as the tab bar draws them.
    static let tabsInOrder = AppTab.allCases

    /// A page showing less than this much is not on screen.
    static let visibleSliver: CGFloat = 1

    init(pageWidth: CGFloat) {
        precondition(pageWidth > 0, "A pager is laid out before its pages are placed")
        self.pageWidth = pageWidth
    }

    /// The width of every page together: what the pager scrolls across.
    ///
    /// Used by: TabPagerController's layout.
    var contentWidth: CGFloat {
        pageWidth * CGFloat(Self.tabsInOrder.count)
    }

    /// Where a tab's page starts: the pager's offset when that tab fills the screen.
    ///
    /// Used by: TabPagerController (placing pages, and jumping to one).
    func pageOrigin(of tab: AppTab) -> CGFloat {
        pageWidth * CGFloat(Self.position(of: tab))
    }

    /// The tab whose page is nearest this offset. Paging comes to rest on a page's
    /// origin, so at rest this is the tab on screen; an offset past either end is
    /// that end's tab.
    ///
    /// Used by: TabPagerController, for where a released swipe is headed and where it settled.
    func tab(atOffset offset: CGFloat) -> AppTab {
        let nearest = Int((offset / pageWidth).rounded())
        return Self.tabsInOrder[min(max(nearest, 0), Self.tabsInOrder.count - 1)]
    }

    /// The tabs whose pages show at this offset, left to right: one at rest, two
    /// mid-swipe, and only the end tab while a drag pulls past Home or More.
    ///
    /// Used by: TabPagerController, to put a page on screen as a swipe uncovers it.
    func tabsOnScreen(atOffset offset: CGFloat) -> [AppTab] {
        let leftEdge = offset + Self.visibleSliver
        let rightEdge = offset + pageWidth - Self.visibleSliver
        return Self.tabsInOrder.filter { tab in
            let origin = pageOrigin(of: tab)
            return origin < rightEdge && origin + pageWidth > leftEdge
        }
    }

    /// The tab whose slot in the tab bar holds this point. The bar fills its width
    /// with one equal slot per tab, in the same order as the pages.
    ///
    ///     TabPaging.tab(atBarOffset: 250, barWidth: 402)   // .tables
    ///
    /// Used by: TabPagerController, for a long press on the bar at the accessibility text sizes; TabPagingTests.
    static func tab(atBarOffset offset: CGFloat, barWidth: CGFloat) -> AppTab {
        let slot = Int(offset / (barWidth / CGFloat(tabsInOrder.count)))
        return tabsInOrder[min(max(slot, 0), tabsInOrder.count - 1)]
    }

    // CHOICE: under VoiceOver or Switch Control the pager does not page at all,
    // so those users switch tabs with the tab bar, as before, and a three-finger
    // swipe only ever scrolls the screen.
    /// Whether a sideways swipe may move to the next tab: only at the tab's own
    /// screen, never over a pushed page, and not while an assistive technology drives the screen.
    ///
    /// Used by: TabPagerController; TabPagingTests.
    static func pages(tabIsAtRoot: Bool, assistiveTechnologyIsRunning: Bool) -> Bool {
        tabIsAtRoot && !assistiveTechnologyIsRunning
    }

    private static func position(of tab: AppTab) -> Int {
        guard let position = tabsInOrder.firstIndex(of: tab) else {
            preconditionFailure("\(tab) is one of AppTab.allCases")
        }
        return position
    }
}
