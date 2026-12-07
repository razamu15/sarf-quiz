// The bar over a comparison: what the right side is, the presets, the summary and the ✕.

import SwiftUI

/// Names the right chart, offers the five presets (greyed out where they give no
/// chart), says how many rows differ, and closes the comparison.
///
/// Used by: the Tables screen, while comparing.
struct TablesCompareBarSection: View {
    let model: TablesModel

    var body: some View {
        // FUTURE FIX, greyed-out preset reason: PresetGap.sentence says why a preset
        // is greyed out, but ComparisonPreset has no field for it, so VoiceOver
        // can't say it yet.
        // FUTURE FIX, tick without rows: the differing-rows tick still shows when
        // a chart is missing and there are no rows to filter.
        if let comparison = model.comparison, let compared = model.chartComparison {
            let presets = model.comparisonPresets
            ComparisonBar(
                heading: TablesCompareCopy.comparedWith,
                rightSideName: compared.rightSideName,
                presetsLabel: TablesCompareCopy.presetsLabel,
                presets: presets.map(\.chip),
                choosePreset: { chip in
                    guard let option = presets.first(where: { $0.chip.id == chip.id }) else { return }
                    model.choose(preset: option.kind)
                },
                summary: compared.summary,
                differingOnlyLabel: TablesCompareCopy.differingRowsOnly,
                differingOnly: Binding(get: { comparison.showsDifferingRowsOnly },
                                       set: { comparison.showDifferingRowsOnly($0) }),
                closeLabel: TablesCompareCopy.close,
                close: model.stopComparing)
        }
    }
}

#if DEBUG
#Preview("TablesCompareBarSection · majhūl, Form II of مدّ", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space6) {
        TablesCompareBarSection(model: .preview(showing: "كتب", comparing: .init(voice: .majhul)))
        TablesCompareBarSection(model: .preview(showing: "مدد", comparing: .init(form: .ii)))
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
