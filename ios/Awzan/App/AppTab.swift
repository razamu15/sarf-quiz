// The app's four tabs.

/// A tab of the main screen, in the order the tab bar shows them, left to right.
/// The sideways pager lays their pages out in the same order.
///
/// Used by: AppModel (which one is selected), AppRoot (the launch switch), RootView,
/// TabStacks, and the tab pager (TabPager, TabPagerController, TabPaging).
enum AppTab: CaseIterable, Hashable, Sendable {
    case home
    case practice
    case tables
    case more

    var title: String {
        switch self {
        case .home:     return "Home"
        case .practice: return "Practice"
        case .tables:   return "Tables"
        case .more:     return "More"
        }
    }

    // CHOICE: the names are the filled forms the system tab bar draws for the
    // design's house, tablecells and ellipsis.circle; slider.horizontal.3 has none.
    /// The SF Symbol drawn above the title, selected or not.
    var systemImage: String {
        switch self {
        case .home:     return "house.fill"
        case .practice: return "slider.horizontal.3"
        case .tables:   return "tablecells.fill"
        case .more:     return "ellipsis.circle.fill"
        }
    }
}
