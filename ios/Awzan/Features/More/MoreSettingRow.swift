// One setting as a row: its name, and a segmented control of its values under it.

import SwiftUI

// CHOICE: the control sits under the title, full width, not on the right of
// the row, so a setting with longer labels still fits.

/// A setting's name, then a segmented control with the value now set selected.
/// A tap is saved through the caller's binding.
///
/// Used by: the Study section, and the debug page's levers.
struct MoreSettingRow: View {
    let row: MoreModel.SettingRow
    let selection: Binding<SettingOption>

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            Text(row.title)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
            SegmentedRow(row.segments, selection: selection)
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
