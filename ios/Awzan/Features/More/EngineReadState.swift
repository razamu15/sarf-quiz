// Whether each verb type's engine has been read by the owner, as recorded. Only in a debug build.

#if DEBUG
import SarfCore

/// Whether the owner has read a verb type's engine, as the repo records it. A
/// read nobody wrote down is not recorded: never taken for read or for unread.
///
/// Used by: MoreDebugModel, for the debug page's verb types.
enum EngineReadState: Equatable {
    /// Read in full, grammar and conjugator.
    case read
    /// A first pass over the grammar file and the start of the conjugator, made
    /// to set the style for the engines after it.
    case calibrationRead
    /// Nothing records a read.
    case notRecorded
}

extension VerbTypeGroup {
    /// What is recorded of the owner's read of this group's engine. A read is
    /// recorded by changing its line.
    ///
    /// A switch with no default, so a new group can't be left out.
    ///
    /// Used by: MoreDebugModel.verbTypeRows.
    var engineReadState: EngineReadState {
        switch self {
        case .salim:  return .read
        case .mahmuz: return .notRecorded
        case .mudaaf: return .calibrationRead
        case .mithal: return .notRecorded
        case .ajwaf:  return .notRecorded
        case .naqis:  return .notRecorded
        case .lafif:  return .notRecorded
        }
    }
}
#endif
