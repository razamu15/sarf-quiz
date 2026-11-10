// Which verb types a Home drill draws from: the types of some groups, or every playable type.

import SarfCore

// CHOICE: "every playable type" is a case of its own, not a missing list of groups.
/// Which verb types a Home drill draws from, before they are narrowed to the
/// types playable now.
///
///     .groups([.salim, .mudaaf, .mahmuz])   Sound verbs: the types of these groups
///     .everyPlayableType                    Mazīd fīhi: whatever is playable
///
/// Used by: DrillPreset.drillVerbTypes (each drill's), DrillPreset.plan(playableTypes:)
/// (narrows them).
enum DrillVerbTypes: Hashable, Sendable {
    /// The engine types of these groups, as a student names them.
    case groups([VerbTypeGroup])
    /// Every type that is playable, whatever its group.
    case everyPlayableType
}
