// What a comparison preset writes into the delta, or why it writes nothing.

/// What a preset writes, or why it writes nothing.
///
/// Used by: ComparisonPresetKind.delta, and the comparison's presets.
enum PresetDelta: Equatable {
    case writes(ChartDelta)
    case none(PresetGap)
}
