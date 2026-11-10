// The student's settings: one row each, with its choices.

import SwiftUI

/// "Study", then a row per user setting: its name, and a segmented control
/// under it with the value now set selected. Picking a segment saves it.
///
/// Used by: the More screen.
struct MoreStudySection: View {
    let model: MoreModel

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.studySection)
            ListGroup {
                ForEach(model.settingRows) { row in
                    MoreSettingRow(row: row, selection: Self.selection(of: row, in: model))
                }
            }
        }
    }

    /// A row's segmented control reads the value the row was drawn with, and a
    /// tap saves through the model.
    ///
    /// Used by: the section's rows, and MoreStudySectionTests.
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
