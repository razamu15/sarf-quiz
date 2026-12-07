// One setting as a row: its name, and a segmented control of its values under it.

import SwiftUI

// CHOICE: the control sits under the title, full width, not on the right of
// the row, so a setting with longer labels still fits.

/// A setting's name, the line saying what it does when it has one, then a segmented
/// control with the value now set selected. A tap is saved through the caller's binding.
///
/// Used by: the Study and Full table sections, and the debug page's levers.
struct MoreSettingRow: View {
    let row: MoreModel.SettingRow
    let selection: Binding<SettingOption>

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space2) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                if let note = row.note {
                    // Set as a list row's line under its title.
                    Text(note)
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            SegmentedRow(row.segments, selection: selection)
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// A row's segmented control reads the value the row was drawn with, and a
    /// tap saves through the model.
    ///
    /// Used by: the Study and Full table sections' rows, and MoreSettingRowTests.
    static func selection(of row: MoreModel.SettingRow, in model: MoreModel) -> Binding<SettingOption> {
        Binding(get: { row.selectedOption }, set: { model.choose($0, for: row) })
    }
}
