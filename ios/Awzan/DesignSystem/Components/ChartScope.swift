// Practice's three chart axes (Tense, Iʿrāb under it, Voice) and the count of charts they add up to.

import SwiftUI

/// The axes a Practice pool is drawn from: Tense, Iʿrāb indented under it because it
/// belongs to the muḍāriʿ, and Voice, each a labelled row of chips; then one line
/// saying how many whole charts they make: `2 of 9 charts in scope`.
///
///     ChartScope(tense: …, mood: …, voice: …, count: "2 of 9", countLabel: "charts in scope")
///
/// An axis that cannot apply stays where it is with its chips disabled, so nothing
/// under a tap moves.
///
/// Used by: PracticeChartScopeSection, on the Practice screen; the gallery's
/// PracticeHomeBench; and ChartScopeTests.
public struct ChartScope: View {
    private let tense: ChartScopeAxis
    private let mood: ChartScopeAxis
    private let voice: ChartScopeAxis
    private let count: String
    private let countLabel: String

    /// - Parameters:
    ///   - mood: the Iʿrāb axis, drawn under Tense. CHOICE: named after the plan's
    ///     `moods`; `Iʿrāb` is its label's text.
    ///   - count: the charts in scope out of all there are, as the screen words it: `2 of 9`.
    ///   - countLabel: the muted words after it: `charts in scope`.
    public init(
        tense: ChartScopeAxis,
        mood: ChartScopeAxis,
        voice: ChartScopeAxis,
        count: String,
        countLabel: String
    ) {
        self.tense = tense
        self.mood = mood
        self.voice = voice
        self.count = count
        self.countLabel = countLabel
    }

    public var body: some View {
        AxisStack {
            group(tense, level: .top)
            group(mood, level: .under)
            group(voice, level: .top)
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(count.bidiIsolated)
                    // CHOICE: `label` (13/600), the nearest style; the design sets the
                    // count at 14/700.
                    .typeStyle(.label)
                    .monospacedDigit()
                    .foregroundStyle(Midad.ink)
                Text(countLabel.bidiIsolated)
                    // CHOICE: `caption` (12/500), the nearest style; the design sets the
                    // count's words at 13/500.
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityElement(children: .combine)
        }
    }

    private func group(_ axis: ChartScopeAxis, level: AxisLevel) -> some View {
        AxisGroup(axis.label, note: axis.note, hint: axis.hint, level: level) {
            ForEach(axis.chips.indices, id: \.self) { index in
                let chip = axis.chips[index]
                // CHOICE: an axis that cannot apply disables its chips in place and keeps
                // their choice, rather than vanishing and moving everything under it.
                Chip(chip.label, isSelected: chip.isSelected, isEnabled: axis.applies, action: chip.action)
            }
        }
    }
}

// MARK: - Previews

#Preview("ChartScope · māḍī and muḍāriʿ", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheDefaultSetup.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ChartScope · the amr alone", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheAmrAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ChartScope · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheAmrAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ChartScope · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheDefaultSetup.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
