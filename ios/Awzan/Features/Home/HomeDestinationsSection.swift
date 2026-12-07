// Home's rows under Quick practice: an icon and a title each, leading to Practice, Tables or Stats.

import SwiftUI

/// The rows under Quick practice, one line each: an icon, where it leads, and a
/// chevron. A tap goes there.
///
/// Used by: the Home screen.
struct HomeDestinationsSection: View {
    /// The rows to show, top to bottom.
    let destinations: [HomeDestination]
    let go: (HomeDestination) -> Void

    var body: some View {
        ListGroup {
            ForEach(destinations, id: \.self) { destination in
                ListRow(destination.title, systemImage: Self.systemImage(of: destination)) {
                    go(destination)
                }
            }
        }
    }

    // CHOICE: Practice's and Tables' rows wear the outline of their tab's own icon,
    // so the row and the tab it opens look alike.
    /// The SF Symbol on a row's tile.
    ///
    /// Used by: body.
    static func systemImage(of destination: HomeDestination) -> String {
        switch destination {
        case .practice: "slider.horizontal.3"
        case .tables:   "tablecells"
        case .stats:    "chart.bar"
        }
    }
}
