// A strip of ground behind the status bar, so a tab's content scrolled up passes under it, not under the clock.

import SwiftUI

public extension View {
    /// Covers the status bar's strip with `ground`, so what scrolls up under it
    /// is hidden there and the clock stays readable. The strip is a zero-height
    /// inset whose fill runs up into the top safe area.
    ///
    ///     ScrollView { … }
    ///         .groundBehindTheStatusBar()
    ///
    /// Used by: the Home, Practice, Tables and More screens, on their scroll views.
    func groundBehindTheStatusBar() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 0)
                .background(Midad.ground)
        }
    }
}
