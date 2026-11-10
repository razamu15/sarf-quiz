// The words the debug page writes: each backing, each recorded read, and the
// names on the page and on its row.

#if DEBUG
import SarfCore
import Testing
@testable import Awzan

struct MoreDebugWordingTests {
    @Test func eachBackingInAWord() {
        #expect(EngineBacking.engine.label == "Engine")
        #expect(EngineBacking.corpus.label == "Corpus")
        #expect(EngineBacking.unbuilt.label == "Unbuilt")
    }

    /// A read nothing records says so, never read or unread.
    @Test func eachReadAsRecorded() {
        #expect(EngineReadState.read.label == "Read")
        #expect(EngineReadState.calibrationRead.label == "Calibration read")
        #expect(EngineReadState.notRecorded.label == "Not recorded")
    }

    /// Sentence case, never spaced capitals.
    @Test func theNamesOnThePage() {
        #expect(MoreDebugCopy.section == "Debug")
        #expect(MoreDebugCopy.pageTitle == "Debug")
        #expect(MoreDebugCopy.leversSection == "Developer levers")
        #expect(MoreDebugCopy.verbTypesSection == "Verb types")
    }
}
#endif
