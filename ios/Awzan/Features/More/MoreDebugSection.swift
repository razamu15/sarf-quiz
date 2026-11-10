// The More tab's way to the debug page. Only in a debug build.

#if DEBUG
import SwiftUI

/// "Debug", then one row that opens the debug page.
///
/// Used by: the More screen, below About.
struct MoreDebugSection: View {
    let model: MoreModel

    /// Whether the debug page is pushed. Set by the row's tap.
    @State private var showsDebugPage = false

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreDebugCopy.section)
            ListGroup {
                ListRow(MoreDebugCopy.row, subtitle: MoreDebugCopy.rowSubtitle) {
                    showsDebugPage = true
                }
            }
        }
        .navigationDestination(isPresented: $showsDebugPage) {
            MoreDebugPage(model: model.debug)
        }
    }
}
#endif
