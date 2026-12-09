// The card over the comparison table: what the right side is, the presets that vary it, and how many rows differ.

import SwiftUI

/// A raised card. Its top row names the right side and closes the comparison; under it a
/// wrapping row of preset chips; under that the summary and the "differing rows only" tick.
///
///     Compared with                              ✕
///     majhūl
///     Vary   ( Voice )  ( Iʿrāb )  ( Tense )  ( Wazn )
///     9 of 14 rows differ              ☐ Differing rows only
///
/// The screen puts its own per-axis editor under the bar.
///
/// Used by: the Tables screen's compare view; the gallery's CompareComponentsBench;
/// ComparisonBarTests.
public struct ComparisonBar: View {
    private let heading: String
    private let rightSideName: String
    private let presetsLabel: String
    private let presets: [ComparisonPreset]
    private let choosePreset: (ComparisonPreset) -> Void
    private let summary: String
    private let differingOnlyLabel: String
    private let differingOnly: Binding<Bool>
    private let closeLabel: String
    private let close: () -> Void

    @ScaledMetric(relativeTo: .footnote) private var closeSize: CGFloat = 14

    /// - Parameters:
    ///   - heading: "Compared with".
    ///   - rightSideName: what the right chart is: "majhūl", "Form II · majhūl", "the same chart".
    ///   - presetsLabel: the label over the chips: "Vary".
    ///   - presets: the chips, in order.
    ///   - choosePreset: called with the preset whose available chip was tapped.
    ///   - summary: "9 of 14 rows differ".
    ///   - differingOnlyLabel: the tick's words: "Differing rows only".
    ///   - differingOnly: whether the table shows only the rows that differ.
    ///   - closeLabel: what VoiceOver says for the ✕.
    ///   - close: called when the ✕ is tapped.
    public init(
        heading: String, rightSideName: String, presetsLabel: String, presets: [ComparisonPreset],
        choosePreset: @escaping (ComparisonPreset) -> Void, summary: String,
        differingOnlyLabel: String, differingOnly: Binding<Bool>,
        closeLabel: String, close: @escaping () -> Void
    ) {
        self.heading = heading
        self.rightSideName = rightSideName
        self.presetsLabel = presetsLabel
        self.presets = presets
        self.choosePreset = choosePreset
        self.summary = summary
        self.differingOnlyLabel = differingOnlyLabel
        self.differingOnly = differingOnly
        self.closeLabel = closeLabel
        self.close = close
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            top
            VStack(alignment: .leading, spacing: Midad.space2) {
                SectionLabel(presetsLabel)
                FlowLayout {
                    ForEach(presets) { preset in
                        Chip(ChipLabel(english: preset.label), isSelected: preset.isOn, isEnabled: preset.isAvailable) {
                            choosePreset(preset)
                        }
                        .accessibilityHint(preset.unavailableReason ?? "")
                    }
                }
            }
            summaryRow
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .statsCardSurface()
        .accessibilityElement(children: .contain)
    }

    private var top: some View {
        HStack(spacing: Midad.space3) {
            VStack(alignment: .leading, spacing: Midad.space1) {
                SectionLabel(heading)
                Text(rightSideName.bidiIsolated)
                    .typeStyle(.headline)
                    .foregroundStyle(Midad.ink)
            }
            Spacer(minLength: 0)
            Button(action: close) {
                Image(systemName: "xmark")
                    .font(.system(size: closeSize, weight: .semibold))
                    .foregroundStyle(Midad.inkMuted)
                    .frame(minWidth: Midad.tapTarget, minHeight: Midad.tapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(closeLabel)
            // The glyph sits in a 44pt target, so pull it out toward the card's corner.
            .padding(.trailing, -Midad.space3)
        }
    }

    private var summaryRow: some View {
        let summaryText = Text(summary.leftToRightLine).typeStyle(.headline).foregroundStyle(Midad.ink)
        let tick = ComparisonDifferingOnlyTick(label: differingOnlyLabel, isTicked: differingOnly)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: Midad.space3) {
                summaryText
                Spacer(minLength: Midad.space3)
                tick
            }
            VStack(alignment: .leading, spacing: Midad.space3) {
                summaryText
                tick
            }
        }
    }
}
