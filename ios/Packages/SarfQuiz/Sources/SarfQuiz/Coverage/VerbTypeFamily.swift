// The kinds of verb as a student first meets them: Sound, Doubled, Weak and Hamzated, each covering whole groups.

import SarfCore

// CHOICE: Hamzated is a family of its own, neither sound nor weak.
/// A kind of verb named broadly, the weak ones under one name. A finer list names the
/// groups themselves (Assimilated, Hollow, …).
///
///     sound      sālim
///     doubled    muḍāʿaf
///     weak       mithāl, ajwaf, nāqiṣ, lafīf
///     hamzated   mahmūz
///
/// Used by: Coverage's cover and uncover, the list of what a student has covered, Home's
/// line naming the verbs; VerbTypeFamilyTests.
public enum VerbTypeFamily: CaseIterable, Hashable, Sendable {
    case sound, doubled, weak, hamzated

    /// The groups in this family, in the order they are taught.
    ///
    /// Used by: offered(playableTypes:), Coverage's cover, uncover and covers.
    public var groups: [VerbTypeGroup] {
        switch self {
        case .sound:    return [.salim]
        case .doubled:  return [.mudaaf]
        case .weak:     return [.mithal, .ajwaf, .naqis, .lafif]
        case .hamzated: return [.mahmuz]
        }
    }

    /// The families with at least one playable type, in order.
    ///
    ///     mahmūz held back   sound, doubled, weak
    ///
    /// Used by: the list of what a student has covered, Home's line naming the verbs.
    public static func offered(playableTypes: [VerbType]) -> [VerbTypeFamily] {
        allCases.filter { family in
            family.groups.contains { group in group.verbTypes.contains { playableTypes.contains($0) } }
        }
    }
}
