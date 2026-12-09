// The pager's bookkeeping: which screens and stills are in the view hierarchy, what the tab bar selects, what it tells the app, and when it pages.

import SarfQuiz
import Testing
import UIKit
@testable import Awzan

/// A pager over four plain pages, laid out 402pt wide with no window. Swipes are
/// played by setting the scroll view's offset and calling the delegate as UIKit would.
/// A view in no window draws nothing, so each still is a marker naming its screen.
@MainActor
final class TabPagerControllerTests {
    /// The still the pager is handed for a screen.
    private final class Still: UIView {
        let screen: UIView
        init(of screen: UIView) {
            self.screen = screen
            super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { nil }
    }

    private var selected: [AppTab] = []
    private var popped: [AppTab] = []
    private var startedOver: [AppTab] = []
    private let pages: [AppTab: UIViewController]

    init() {
        var pages: [AppTab: UIViewController] = [:]
        for tab in AppTab.allCases { pages[tab] = UIViewController() }
        self.pages = pages
    }

    /// The pager with its callbacks recorded here, laid out on a tab.
    private func laidOut(on tab: AppTab = .home, tabsAtRoot: Set<AppTab> = Set(AppTab.allCases)) -> TabPagerController {
        let pager = TabPagerController(pages: pages, currentTab: tab, tabsAtRoot: tabsAtRoot,
                                       layoutSettings: TabLayoutSettings(showsWhatASetupAsks: false, doerRowName: .pronoun),
                                       select: { [unowned self] in selected.append($0) },
                                       popToRoot: { [unowned self] in popped.append($0) },
                                       startOver: { [unowned self] in startedOver.append($0) },
                                       takeStill: { Still(of: $0) })
        pager.view.frame = CGRect(x: 0, y: 0, width: 402, height: 874)
        pager.view.layoutIfNeeded()
        return pager
    }

    /// The tabs whose live screens are in the scroll view.
    private func inHierarchy(_ pager: TabPagerController) -> Set<AppTab> {
        Set(AppTab.allCases.filter { pages[$0]?.viewIfLoaded?.superview === pager.scrollView })
    }

    /// The tabs whose stills are in the scroll view.
    private func stillsInHierarchy(_ pager: TabPagerController) -> Set<AppTab> {
        let stills = pager.scrollView.subviews.compactMap { $0 as? Still }
        return Set(AppTab.allCases.filter { tab in stills.contains { $0.screen === pages[tab]?.viewIfLoaded } })
    }

    private func barSelection(_ pager: TabPagerController) -> AppTab? {
        guard let item = pager.tabBar.selectedItem, let position = pager.tabBar.items?.firstIndex(of: item) else {
            return nil
        }
        return AppTab.allCases[position]
    }

    /// Plays a swipe from where the pager is to a page, let go there, settling.
    private func swipe(_ pager: TabPagerController, landingOn tab: AppTab, by offset: CGFloat) {
        let scroll = pager.scrollView
        pager.scrollViewWillBeginDragging(scroll)
        // Setting the offset calls the pager's scrollViewDidScroll, as a drag does.
        scroll.contentOffset.x = offset
        var target = CGPoint(x: CGFloat(AppTab.allCases.firstIndex(of: tab) ?? 0) * 402, y: 0)
        pager.scrollViewWillEndDragging(scroll, withVelocity: .zero, targetContentOffset: &target)
        scroll.contentOffset = target
        pager.scrollViewDidEndDecelerating(scroll)
    }

    // MARK: Pages in the hierarchy

    @Test func itOpensWithOnlyItsTabOnScreen() {
        let pager = laidOut(on: .tables)
        #expect(inHierarchy(pager) == [.tables])
        #expect(pager.scrollView.contentOffset.x == 804)
        #expect(barSelection(pager) == .tables)
        #expect(selected.isEmpty)
    }

    /// A tab never left comes live as a swipe uncovers it, and the tab left goes once the pager settles.
    @Test func aSwipeShowsBothPagesThenOnlyTheOneItSettlesOn() {
        let pager = laidOut()
        pager.scrollView.contentOffset.x = 150
        #expect(inHierarchy(pager) == [.home, .practice])
        #expect(barSelection(pager) == .home)
        swipe(pager, landingOn: .practice, by: 300)
        #expect(inHierarchy(pager) == [.practice])
        #expect(barSelection(pager) == .practice)
        #expect(selected == [.practice])
    }

    /// A tab swiped away shows as its still when a swipe uncovers it again, and comes
    /// live, to appear and read its data, only when the pager settles on it.
    @Test func aTabSwipedAwayIsUncoveredAsItsStill() {
        let pager = laidOut()
        swipe(pager, landingOn: .practice, by: 300)
        pager.scrollViewWillBeginDragging(pager.scrollView)
        pager.scrollView.contentOffset.x = 300
        #expect(inHierarchy(pager) == [.practice])
        #expect(stillsInHierarchy(pager) == [.home])
        // Let go short of halfway: back to Practice, and the still goes.
        var target = CGPoint(x: 402, y: 0)
        pager.scrollViewWillEndDragging(pager.scrollView, withVelocity: .zero, targetContentOffset: &target)
        pager.scrollView.contentOffset = target
        pager.scrollViewDidEndDecelerating(pager.scrollView)
        #expect(stillsInHierarchy(pager).isEmpty)
        #expect(inHierarchy(pager) == [.practice])
        swipe(pager, landingOn: .home, by: 100)
        #expect(inHierarchy(pager) == [.home])
        #expect(stillsInHierarchy(pager) == [])
        #expect(selected == [.practice, .home])
    }

    /// A layout setting changed on another tab drops the stills, so a swipe back to
    /// Practice shows its live screen, with its bar as the setting now draws it. The
    /// same value again keeps them.
    @Test func aLayoutSettingChangeDropsTheStills() {
        let pager = laidOut()
        swipe(pager, landingOn: .practice, by: 300)
        swipe(pager, landingOn: .tables, by: 700)
        pager.layoutSettings = TabLayoutSettings(showsWhatASetupAsks: false, doerRowName: .pronoun)
        pager.scrollViewWillBeginDragging(pager.scrollView)
        pager.scrollView.contentOffset.x = 700
        #expect(stillsInHierarchy(pager) == [.practice])
        var target = CGPoint(x: 804, y: 0)
        pager.scrollViewWillEndDragging(pager.scrollView, withVelocity: .zero, targetContentOffset: &target)
        pager.scrollView.contentOffset = target
        pager.scrollViewDidEndDecelerating(pager.scrollView)

        pager.layoutSettings = TabLayoutSettings(showsWhatASetupAsks: true, doerRowName: .pronoun)
        pager.scrollViewWillBeginDragging(pager.scrollView)
        pager.scrollView.contentOffset.x = 700
        #expect(stillsInHierarchy(pager).isEmpty)
        #expect(inHierarchy(pager) == [.practice, .tables])
    }

    /// The word on the doer's row is one of the layout settings: a change of it drops the
    /// stills too, since Practice and Stats write it.
    @Test func aChangeOfTheDoerRowNameDropsTheStills() {
        let pager = laidOut()
        swipe(pager, landingOn: .practice, by: 300)
        swipe(pager, landingOn: .tables, by: 700)
        pager.layoutSettings = TabLayoutSettings(showsWhatASetupAsks: false, doerRowName: .subject)
        pager.scrollViewWillBeginDragging(pager.scrollView)
        pager.scrollView.contentOffset.x = 700
        #expect(stillsInHierarchy(pager).isEmpty)
    }

    /// A tap leaves a still of the tab it leaves, too.
    @Test func aTabTappedAwayIsUncoveredAsItsStill() throws {
        let pager = laidOut(on: .practice)
        pager.tabBar(pager.tabBar, didSelect: try #require(pager.tabBar.items?[2]))
        pager.scrollView.contentOffset.x = 804 - 100
        #expect(inHierarchy(pager) == [.tables])
        #expect(stillsInHierarchy(pager) == [.practice])
    }

    /// The bar and the app learn the tab when the finger lifts, before the page settles.
    @Test func theBarMovesWhenTheFingerLifts() {
        let pager = laidOut()
        pager.scrollView.contentOffset.x = 250
        var target = CGPoint(x: 402, y: 0)
        pager.scrollViewWillEndDragging(pager.scrollView, withVelocity: CGPoint(x: 1, y: 0), targetContentOffset: &target)
        #expect(barSelection(pager) == .practice)
        #expect(pager.currentTab == .practice)
        #expect(selected == [.practice])
        #expect(inHierarchy(pager) == [.home, .practice])
    }

    /// A swipe let go short of halfway settles back, and tells the app nothing.
    @Test func aSwipeThatGoesBackChangesNothing() {
        let pager = laidOut(on: .practice)
        swipe(pager, landingOn: .practice, by: 402 + 120)
        #expect(inHierarchy(pager) == [.practice])
        #expect(barSelection(pager) == .practice)
        #expect(selected.isEmpty)
    }

    // MARK: The app and the bar

    /// The app's own choice of tab, such as the launch switch: at once, and not told back to it.
    @Test func theAppsChoiceJumpsThere() {
        let pager = laidOut()
        pager.show(.more)
        #expect(pager.scrollView.contentOffset.x == 1206)
        #expect(inHierarchy(pager) == [.more])
        #expect(barSelection(pager) == .more)
        #expect(selected.isEmpty)
    }

    @Test func aTapOnTheBarSwitchesAtOnceAndTellsTheApp() throws {
        let pager = laidOut()
        let tablesItem = try #require(pager.tabBar.items?[2])
        pager.tabBar(pager.tabBar, didSelect: tablesItem)
        #expect(pager.scrollView.contentOffset.x == 804)
        #expect(inHierarchy(pager) == [.tables])
        #expect(selected == [.tables])
    }

    @Test func aSecondTapAtTheRootPopsNothingAndStartsTheTabOver() throws {
        let pager = laidOut(on: .more)
        pager.tabBar(pager.tabBar, didSelect: try #require(pager.tabBar.items?[3]))
        #expect(popped.isEmpty)
        #expect(startedOver == [.more])
        #expect(selected.isEmpty)
    }

    @Test func aSecondTapOnTablesStartsTablesOver() throws {
        let pager = laidOut(on: .tables)
        pager.tabBar(pager.tabBar, didSelect: try #require(pager.tabBar.items?[2]))
        #expect(startedOver == [.tables])
        #expect(selected.isEmpty)
    }

    @Test func aSecondTapOverAPushedPagePopsItAndStartsNothingOver() throws {
        let pager = laidOut(on: .more, tabsAtRoot: [.home, .practice, .tables])
        pager.tabBar(pager.tabBar, didSelect: try #require(pager.tabBar.items?[3]))
        #expect(popped == [.more])
        #expect(startedOver.isEmpty)
        #expect(selected.isEmpty)
    }

    @Test func aFirstTapOnATabStartsNothingOver() throws {
        let pager = laidOut()
        pager.tabBar(pager.tabBar, didSelect: try #require(pager.tabBar.items?[2]))
        #expect(startedOver.isEmpty)
    }

    // MARK: When it pages

    @Test func itPagesOnlyWhileTheTabOnScreenIsAtItsRoot() {
        let pager = laidOut(on: .home, tabsAtRoot: [.practice, .tables, .more])
        #expect(!pager.scrollView.isScrollEnabled)
        pager.tabsAtRoot = Set(AppTab.allCases)
        #expect(pager.scrollView.isScrollEnabled)
        // A page pushed on another tab doesn't stop this one paging.
        pager.tabsAtRoot = [.home, .practice, .tables]
        #expect(pager.scrollView.isScrollEnabled)
    }

    /// Landing on a tab with a page pushed turns paging off once the swipe settles.
    @Test func landingOnAPushedTabStopsPaging() {
        let pager = laidOut(on: .practice, tabsAtRoot: [.practice, .tables, .more])
        #expect(pager.scrollView.isScrollEnabled)
        swipe(pager, landingOn: .home, by: 200)
        #expect(pager.currentTab == .home)
        #expect(!pager.scrollView.isScrollEnabled)
    }
}
