// What a long press on a tab shows at the accessibility text sizes.

import UIKit

/// A tab's title and symbol, shown large over the screen while a long press holds
/// the tab at the accessibility text sizes, as a tab bar controller's bar shows them.
///
/// Used by: TabPagerController, for its tab bar's large content viewer.
@MainActor
final class TabBarLargeContent: NSObject, UILargeContentViewerItem {
    let tab: AppTab

    init(tab: AppTab) {
        self.tab = tab
    }

    var showsLargeContentViewer: Bool { true }
    var largeContentTitle: String? { tab.title }
    var largeContentImage: UIImage? { UIImage(systemName: tab.systemImage) }
    var scalesLargeContentImage: Bool { true }
    var largeContentImageInsets: UIEdgeInsets { .zero }
}
