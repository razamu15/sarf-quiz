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

    static let seedHistoryRow = "Seed history"
    static let seedHistoryIdle = "Adds about 40 sessions over the last 5 weeks. Each tap adds another batch."

    static let showGuidesAgainRow = "Show the guides again"
    static let showGuidesAgainSubtitle = "Forgets the welcome, each quiz's callouts and what you’ve covered. "
        + "The welcome and the level question show at the next launch, the callouts at the next quiz."
}

extension SeedHistoryState {
    /// What the Seed history row says under its title.
    ///
    ///     Adding sessions, 12 of 40
    ///     Added 40 sessions and 468 questions. Each tap adds another batch.
    ///
    /// Used by: the debug section's Seed history row.
    var subtitle: String {
        switch self {
        case .idle: MoreDebugCopy.seedHistoryIdle
        case .running(let done, let total): "Adding sessions, \(done) of \(total)"
        case .finished(let summary):
            "Added \(summary.sessions) sessions and \(summary.questions) questions"
                + (summary.skippedSessions == 0 ? "" : ", \(summary.skippedSessions) skipped for want of words")
                + ". Each tap adds another batch."
        case .failed(let reason): "Seeding stopped. \(reason)"
        }
    }
}
#endif
