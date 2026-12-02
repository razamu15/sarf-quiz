// The More tab's way to the debug page. Only in a debug build.

#if DEBUG
import SwiftUI

/// "Debug", then one row that opens the debug page, and one that seeds history.
///
/// Used by: the More screen, below About.
struct MoreDebugSection: View {
    let model: MoreModel
    /// Whether the debug page is pushed. Set by the row's tap, and held by the
    /// app's tab stacks.
    @Binding var showsDebugPage: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreDebugCopy.section)
            ListGroup {
                ListRow(MoreDebugCopy.row, subtitle: MoreDebugCopy.rowSubtitle) {
                    showsDebugPage = true
                }
                // Absent in a model made without a history to write to, as in previews.
                if let historySeeding = model.historySeeding {
                    SeedHistoryRow(seeding: historySeeding)
                }
            }
        }
        .navigationDestination(isPresented: $showsDebugPage) {
            MoreDebugPage(model: model.debug)
        }
    }
}
#endif
