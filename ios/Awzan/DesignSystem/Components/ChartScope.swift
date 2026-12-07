// Practice's three chart axes: Tense, Iʿrāb while it can apply, and Voice.

import SwiftUI

/// The axes a Practice pool is drawn from, each a chip group: Tense, Iʿrāb, Voice.
///
///     ChartScope(tense: …, mood: …, voice: …)
///     ChartScope(tense: …, mood: nil, voice: …)     // no Iʿrāb row
///
/// Iʿrāb is drawn only while the screen hands one over. Voice, when it cannot apply,
/// stays where it is with its chips disabled.
///
/// Used by: PracticeChartScopeSection, in Practice's charts card; the gallery's
/// PracticeHomeBench; and ChartScopeTests.
public struct ChartScope: View {
    private let tense: ChartScopeAxis
    private let mood: ChartScopeAxis?
    private let voice: ChartScopeAxis

    /// - Parameters:
    ///   - mood: the Iʿrāb axis, drawn under Tense; nil draws no Iʿrāb row.
    ///     CHOICE: named after the plan's `moods`; `Iʿrāb` is its label's text.
    public init(tense: ChartScopeAxis, mood: ChartScopeAxis?, voice: ChartScopeAxis) {
        self.tense = tense
        self.mood = mood
        self.voice = voice
    }

    // CHOICE: the three groups on one left edge, as the design draws the open card, and
    // in the same stack as the verbs card's groups, so every open card reads alike.
    public var body: some View {
        ChipGroupStack {
            group(tense)
            if let mood {
                group(mood)
            }
            group(voice)
        }
    }

    private func group(_ axis: ChartScopeAxis) -> some View {
        ChipGroup(axis.label, sentence: axis.sentence, hint: axis.hint) {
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

#Preview("ChartScope · the māḍī alone", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheMadiAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ChartScope · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheAmrAlone.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ChartScope · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.scopeOfTheDefaultSetup.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
