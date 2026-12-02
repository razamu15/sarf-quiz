// The pager's arithmetic: where each tab's page lies, which tabs a swipe uncovers, where a released swipe lands, and when it may page.

import CoreGraphics
import Testing
@testable import Awzan

struct TabPagingTests {
    /// An iPhone 17 Pro's width.
    private let paging = TabPaging(pageWidth: 402)

    // MARK: Where the pages lie

    @Test func thePagesLieInTheTabBarsOrderLeftToRight() {
        #expect(TabPaging.tabsInOrder == [.home, .practice, .tables, .more])
        #expect(TabPaging.tabsInOrder.map(paging.pageOrigin(of:)) == [0, 402, 804, 1206])
        #expect(paging.contentWidth == 1608)
    }

    // MARK: Which tabs a swipe uncovers

    @Test func atRestOnlyTheTabOnScreenIsShown() {
        #expect(paging.tabsOnScreen(atOffset: 0) == [.home])
        #expect(paging.tabsOnScreen(atOffset: 402) == [.practice])
        #expect(paging.tabsOnScreen(atOffset: 804) == [.tables])
        #expect(paging.tabsOnScreen(atOffset: 1206) == [.more])
    }

    /// A finger moving left uncovers the tab to the right in the bar, and moving
    /// right the tab to the left.
    @Test func aSwipeUncoversTheNeighbourInTheBarsOrder() {
        #expect(paging.tabsOnScreen(atOffset: 10) == [.home, .practice])
        #expect(paging.tabsOnScreen(atOffset: 402 + 10) == [.practice, .tables])
        #expect(paging.tabsOnScreen(atOffset: 402 - 10) == [.home, .practice])
        #expect(paging.tabsOnScreen(atOffset: 1206 - 10) == [.tables, .more])
    }

    /// Past Home or More the pager only rubber-bands: no tab from the other end comes in.
    @Test func noTabLiesPastEitherEnd() {
        #expect(paging.tabsOnScreen(atOffset: -60) == [.home])
        #expect(paging.tabsOnScreen(atOffset: 1206 + 60) == [.more])
    }

    @Test func aSliverUnderAPointIsNotOnScreen() {
        #expect(paging.tabsOnScreen(atOffset: 0.5) == [.home])
        #expect(paging.tabsOnScreen(atOffset: 402 - 0.5) == [.practice])
        #expect(paging.tabsOnScreen(atOffset: 1.5) == [.home, .practice])
    }

    // MARK: Where a released swipe lands

    /// Paging lands on a page's origin; that origin names the tab the bar selects.
    @Test func aPagesOriginNamesItsTab() {
        for tab in TabPaging.tabsInOrder {
            #expect(paging.tab(atOffset: paging.pageOrigin(of: tab)) == tab)
        }
    }

    @Test func anOffsetBetweenPagesNamesTheNearer() {
        #expect(paging.tab(atOffset: 200) == .home)
        #expect(paging.tab(atOffset: 202) == .practice)
        #expect(paging.tab(atOffset: 1000) == .tables)
    }

    /// A rubber-band past an end still names that end's tab, never the other end's.
    @Test func anOffsetPastAnEndNamesThatEnd() {
        #expect(paging.tab(atOffset: -120) == .home)
        #expect(paging.tab(atOffset: -300) == .home)
        #expect(paging.tab(atOffset: 1206 + 120) == .more)
        #expect(paging.tab(atOffset: 1206 + 300) == .more)
    }

    // MARK: The tab bar's slots

    /// The bar's four equal slots, edges included, for a long press at the largest text sizes.
    @Test func eachQuarterOfTheBarIsItsTab() {
        #expect(TabPaging.tab(atBarOffset: 0, barWidth: 402) == .home)
        #expect(TabPaging.tab(atBarOffset: 100, barWidth: 402) == .home)
        #expect(TabPaging.tab(atBarOffset: 101, barWidth: 402) == .practice)
        #expect(TabPaging.tab(atBarOffset: 250, barWidth: 402) == .tables)
        #expect(TabPaging.tab(atBarOffset: 402, barWidth: 402) == .more)
    }

    // MARK: When it may page

    @Test func itPagesOnlyAtTheRootWithNoAssistiveTechnology() {
        #expect(TabPaging.pages(tabIsAtRoot: true, assistiveTechnologyIsRunning: false))
        #expect(!TabPaging.pages(tabIsAtRoot: false, assistiveTechnologyIsRunning: false))
        #expect(!TabPaging.pages(tabIsAtRoot: true, assistiveTechnologyIsRunning: true))
        #expect(!TabPaging.pages(tabIsAtRoot: false, assistiveTechnologyIsRunning: true))
    }
}
