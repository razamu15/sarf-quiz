// The student's settings: one row each, with its choices.

import SwiftUI

/// "Study", then a row per user setting: its name, and a segmented control
/// under it with the value now set selected. Picking a segment saves it.
///
/// Used by: the More screen.
struct MoreStudySection: View {
    let model: MoreModel

    var body: some View {
        let rows = model.settingRows
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.studySection)
            MoreGroup {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    Row(model: model, row: row)
                    if index < rows.count - 1 {
                        Divider().overlay(Midad.line)
                    }
                }
            }
        }
    }

    // CHOICE: the control sits under the title, full width, not on the right of
    // the row, so a setting with longer labels still fits.
    private struct Row: View {
        let model: MoreModel
        let row: MoreModel.SettingRow

        var body: some View {
            VStack(alignment: .leading, spacing: Midad.space2) {
                Text(row.title)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
                SegmentedRow(row.segments, selection: MoreStudySection.selection(of: row, in: model))
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space3)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// A row's segmented control reads the value the row was drawn with, and a
    /// tap saves through the model.
    ///
    /// Used by: Row, and MoreStudySectionTests.
    static func selection(of row: MoreModel.SettingRow, in model: MoreModel) -> Binding<SettingOption> {
        Binding(get: { row.selectedOption }, set: { model.choose($0, for: row) })
    }
}

#if DEBUG
#Preview("MoreStudySection · as shipped", traits: .sizeThatFitsLayout) {
    MoreStudySection(model: MoreModel(settings: Settings(), bundle: .main))
        .padding(Midad.space4)
        .background(Midad.ground)
}
#endif
