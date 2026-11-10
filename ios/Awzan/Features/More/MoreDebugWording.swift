// The words the debug page writes. Only in a debug build.

#if DEBUG
import SarfCore

extension EngineBacking {
    /// Where a verb type's words come from, in a word.
    ///
    /// Used by: the debug page's verb types.
    var label: String {
        switch self {
        case .engine:  "Engine"
        case .corpus:  "Corpus"
        case .unbuilt: "Unbuilt"
        }
    }
}

extension EngineReadState {
    /// Used by: the debug page's verb types.
    var label: String {
        switch self {
        case .read:            "Read"
        case .calibrationRead: "Calibration read"
        case .notRecorded:     "Not recorded"
        }
    }
}

/// The names on the debug page and the row that opens it.
///
/// Used by: the More screen's Debug section, and the debug page.
enum MoreDebugCopy {
    static let section = "Debug"
    static let row = "Debug"
    static let rowSubtitle = "Developer levers, and each verb type's engine"
    static let pageTitle = "Debug"
    static let leversSection = "Developer levers"
    static let verbTypesSection = "Verb types"
    static let verbTypesNote = "where its words come from · its read"
}
#endif
