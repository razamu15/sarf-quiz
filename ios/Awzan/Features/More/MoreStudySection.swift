// The Study settings: one row each, with its choices.

import SwiftUI

/// "Study", then a row per Study setting: its name, and a segmented control
/// under it with the value now set selected. Picking a segment saves it. After
/// them, What you've covered, which opens its list, and while the settings offer the
/// page, a Stats and history row that opens it.
///
/// Used by: the More screen.
struct MoreStudySection: View {
    let model: MoreModel
    /// What the What you've covered row does: the app puts the list up.
    let openCoverageList: () -> Void
    /// What the Stats and history row does: the screen pushes the page.
    let openStatsAndHistory: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(MoreCopy.studySection)
            ListGroup {
                ForEach(model.settingRows(in: .study)) { row in
                    MoreSettingRow(row: row, selection: MoreSettingRow.selection(of: row, in: model))
                }
                ListRow(StartingPointWording.moreRow, subtitle: StartingPointWording.moreSubtitle,
                        action: openCoverageList)
                if model.settings.showsStatsAndHistory {
                    let row = StatsAndHistoryCopy.moreRow(showsHistory: model.settings.showsHistory)
                    ListRow(row.title, subtitle: row.subtitle, action: openStatsAndHistory)
                }
            }
        }
    }
}

#if DEBUG
#Preview("MoreStudySection · as shipped", traits: .sizeThatFitsLayout) {
    MoreStudySection(model: MoreModel(settings: Settings(), bundle: .main), openCoverageList: {},
                     openStatsAndHistory: {})
        .padding(Midad.space4)
        .background(Midad.ground)
}
#endif
