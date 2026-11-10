// Where each verb group's words come from.

/// How a verb group gets its words.
///
/// Used by: engineBacking(for:), ConjugationService (checks its engines against
/// it), load, and the app's debug page, which shows each group's.
public enum EngineBacking: Hashable, Sendable {
    /// Built by the group's own engine.
    case engine
    /// Looked up in the exported corpus (golden-corpus.json).
    case corpus
    /// No engine and no corpus entry. Every word is nil.
    case unbuilt
}

/// The backing of each group. Flipping a group to `.engine` is this line and the
/// group's entry in `ConjugationService.engines`; the service won't load with
/// one and not the other.
///
/// ACCEPTED TRADE-OFF: until a group is `.engine`, its words are looked up, not
/// generated. Prefix / stem / suffix output can't come from a string corpus, so
/// anything that needs it waits for the engines.
///
/// A switch with no default, so a new group can't be left out.
///
/// Used by: ConjugationService (checks its engines against this), load, and the
/// app's debug page (MoreDebugModel.verbTypeRows), which shows each group's.
public func engineBacking(for group: VerbTypeGroup) -> EngineBacking {
    switch group {
    case .salim:   return .engine
    case .mahmuz:  return .engine
    case .mudaaf:  return .engine
    case .mithal:  return .engine
    case .ajwaf:   return .engine
    case .naqis:   return .engine
    case .lafif:   return .unbuilt
    }
}
