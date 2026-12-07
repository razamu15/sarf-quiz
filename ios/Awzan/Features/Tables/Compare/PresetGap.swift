// Why a comparison preset is greyed out.

/// Why a preset has nothing to compare.
///
/// Used by: PresetDelta, and the comparison's presets.
enum PresetGap: Equatable {
    /// Voice, over the command.
    case commandHasNoVoice
    /// Iʿrāb, when the left chart isn't the present.
    case noMoodOnTheLeft
    /// Next form, when no other form of the verb has the left chart.
    case noOtherForm
    /// The preset's chart doesn't exist.
    case missingChart(RightChartGap)
}
