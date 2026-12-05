// The Full table settings: one row each, with its choices.

import SwiftUI

/// "Full table", then a row per Full table setting: its name, and a segmented
/// control under it with the value now set selected. Picking a segment saves it.
///
///     Person labels   Right · Left · Off
///     Label language  Both · English · Arabic
///     Gender          m / f · Colour · Stripe · None
///
/// Used by: the More screen.
struct MoreFullTableSection: View {
    let model: MoreModel

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.fullTableSection)
            ListGroup {
                ForEach(model.settingRows(in: .fullTable)) { row in
                    MoreSettingRow(row: row, selection: MoreSettingRow.selection(of: row, in: model))
                }
            }
        }
    }
}

#if DEBUG
#Preview("MoreFullTableSection · as shipped", traits: .sizeThatFitsLayout) {
    MoreFullTableSection(model: MoreModel(settings: Settings(), bundle: .main))
        .padding(Midad.space4)
        .background(Midad.ground)
}
#endif
