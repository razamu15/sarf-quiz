// The comparison components' previews: the table and the bar, in Paper, Night and the largest text.

#if DEBUG
import SwiftUI

/// The pairs and bar states the previews below draw.
///
/// Used by: the previews below.
@MainActor private func comparisonTableSamples() -> some View {
    VStack(spacing: Midad.space6) {
        // Most rows differ in the two first vowels.
        ComparisonTable(
            leftHeading: "Form I · maʿrūf", rightHeading: "Form I · majhūl",
            rows: ComparisonSamples.rows(left: ComparisonSamples.mudariMaruf, right: ComparisonSamples.mudariMajhul, first: 5),
            absentWords: "no word")
        // Only the last ḥaraka differs, and some rows are the same.
        ComparisonTable(
            leftHeading: "Subjunctive", rightHeading: "Jussive",
            rows: ComparisonSamples.rows(left: ComparisonSamples.mudariMansub, right: ComparisonSamples.mudariMajzum, first: 5),
            absentWords: "no word")
        // The command has words for the second person only.
        ComparisonTable(
            leftHeading: "Past", rightHeading: "Command",
            rows: Array(ComparisonSamples.rows(left: ComparisonSamples.madi, right: ComparisonSamples.amr)[4..<12]),
            absentWords: "no word")
    }
    .frame(width: 390)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("ComparisonTable · pairs", traits: .sizeThatFitsLayout) { comparisonTableSamples() }

#Preview("ComparisonTable · Night", traits: .sizeThatFitsLayout) {
    comparisonTableSamples().preferredColorScheme(.dark)
}

#Preview("ComparisonTable · largest text", traits: .sizeThatFitsLayout) {
    comparisonTableSamples().environment(\.dynamicTypeSize, .accessibility5)
}

/// The bar with Voice on, and with nothing on and the same-chart name.
@MainActor private func comparisonBarSamples() -> some View {
    VStack(spacing: Midad.space4) {
        ComparisonBar(
            heading: "Compared with", rightSideName: "majhūl", presetsLabel: "Vary",
            presets: ComparisonSamples.presets, choosePreset: { _ in }, summary: "14 of 14 rows differ",
            differingOnlyLabel: "Differing rows only", differingOnly: .constant(false),
            closeLabel: "Close the comparison", close: {})
        ComparisonBar(
            heading: "Compared with", rightSideName: "the same chart", presetsLabel: "Vary",
            presets: ComparisonSamples.presets.map {
                ComparisonPreset(id: $0.id, label: $0.label, isAvailable: $0.isAvailable, isOn: false)
            },
            choosePreset: { _ in }, summary: "These two charts are identical",
            differingOnlyLabel: "Differing rows only", differingOnly: .constant(true),
            closeLabel: "Close the comparison", close: {})
    }
    .frame(width: 390)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("ComparisonBar · two states", traits: .sizeThatFitsLayout) { comparisonBarSamples() }

#Preview("ComparisonBar · Night", traits: .sizeThatFitsLayout) {
    comparisonBarSamples().preferredColorScheme(.dark)
}

#Preview("ComparisonBar · largest text", traits: .sizeThatFitsLayout) {
    comparisonBarSamples().environment(\.dynamicTypeSize, .accessibility5)
}
#endif
