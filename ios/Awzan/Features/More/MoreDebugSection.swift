// The More tab's way to the debug page. Only in a debug build.

#if DEBUG
import SwiftUI

/// "Debug", then one row that opens the debug page, one that seeds history, and one
/// that shows the welcome screen, the coverage questions and the quiz callouts again.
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
                if let forgetGuidesAndCoverage = model.forgetGuidesAndCoverage {
                    ListRow(MoreDebugCopy.showGuidesAgainRow, subtitle: MoreDebugCopy.showGuidesAgainSubtitle,
                            action: forgetGuidesAndCoverage)
                }
            }
        }
        .navigationDestination(isPresented: $showsDebugPage) {
            MoreDebugPage(model: model.debug)
        }
    }
}
#endif
