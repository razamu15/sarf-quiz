// The page each tab has pushed over its root screen, so the app knows when a tab is at its root.

import Observation
import SwiftUI

/// What Home and More have pushed over their root screens. Practice and Tables
/// have no navigation stack, so they are always at their root. A tab pages
/// sideways only at its root, and a second tap on its tab pops it back there.
///
///     stacks.more = .licences       // More shows the licences
///     stacks.isAtRoot(.more)        // false
///     stacks.popToRoot(.more)       // More's own screen again
///
/// Only the first page pushed over a root is held here; a page pushed over that
/// one (a session, then a question) is popped with it.
///
/// Used by: AppModel (holds the one), HomeScreen and MoreScreen (push and pop
/// through its bindings), RootView (pages and pops through it); TabStacksTests.
@MainActor @Observable
final class TabStacks {
    /// The page Home's weak spots row pushes.
    enum HomePage: Hashable, Sendable {
        case statsAndHistory
    }

    /// The pages More's rows push.
    enum MorePage: Hashable, Sendable {
        case statsAndHistory
        case licences
        /// Set only in a debug build, which is the only one with the row.
        case debug
    }

    /// The page pushed over Home's screen, or nil at Home's screen.
    var home: HomePage?
    /// The page pushed over More's screen, or nil at More's screen.
    var more: MorePage?

    private let settings: Settings

    init(settings: Settings) {
        self.settings = settings
    }

    /// Whether the tab shows its own screen, with nothing pushed over it.
    ///
    /// Used by: tabsAtRoot, and TabStacksTests.
    func isAtRoot(_ tab: AppTab) -> Bool {
        switch tab {
        case .home:              return isShown(home) == false
        case .practice, .tables: return true
        case .more:              return isShown(more) == false
        }
    }

    /// The tabs that show their own screen. The pager reads it, so a push or a
    /// pop on any tab reaches it.
    ///
    /// Used by: RootView, for the pager.
    var tabsAtRoot: Set<AppTab> {
        Set(AppTab.allCases.filter(isAtRoot))
    }

    /// Pops whatever the tab has pushed, back to its own screen.
    ///
    /// Used by: RootView, for a second tap on the tab on screen.
    func popToRoot(_ tab: AppTab) {
        switch tab {
        case .home:              home = nil
        case .practice, .tables: break
        case .more:              more = nil
        }
    }

    /// Whether Home's Stats and history is pushed, for its navigation destination.
    /// Setting it false, as the back button does, pops it.
    ///
    /// Used by: HomeScreen.
    var homeShowsStatsAndHistory: Binding<Bool> {
        Binding(get: { self.home == .statsAndHistory },
                set: { isPushed in self.home = isPushed ? .statsAndHistory : nil })
    }

    /// Whether this page is pushed over More's screen, for its navigation
    /// destination. Setting it false pops it, unless another page has taken its place.
    ///
    /// Used by: MoreScreen, MoreAboutSection, MoreDebugSection.
    func moreShows(_ page: MorePage) -> Binding<Bool> {
        Binding(get: { self.more == page },
                set: { isPushed in
                    if isPushed {
                        self.more = page
                    } else if self.more == page {
                        self.more = nil
                    }
                })
    }

    // Stats and history is up only while the settings offer it, as its destination says.
    private func isShown(_ page: HomePage?) -> Bool {
        switch page {
        case nil:              return false
        case .statsAndHistory: return settings.showsStatsAndHistory
        }
    }

    private func isShown(_ page: MorePage?) -> Bool {
        switch page {
        case nil:                return false
        case .statsAndHistory:   return settings.showsStatsAndHistory
        case .licences, .debug:  return true
        }
    }
}
