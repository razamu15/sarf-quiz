// The saved names of what starts a session, and of Home's three drills, typed out.

import Testing
@testable import SarfQuiz

@Suite("Session kinds")
struct SessionKindTests {
    /// Every kind there is, written out by hand so a new one has to be added here.
    ///
    /// Used by: every test below that walks the kinds.
    private static let everyKind: [SessionKind] = [
        .preset(.salim), .preset(.mutall), .preset(.mazeed),
        .custom, .endless, .replay, .drillTheMisses,
    ]

    @Test func theThreeDrillsSavedIds() {
        #expect(DrillPreset.allCases.map(\.rawValue) == ["salim", "mutall", "mazeed"])
    }

    /// A drill is saved as its own id; every other kind as its name.
    @Test func eachKindIsSavedLikeThis() {
        #expect(Self.everyKind.map(\.rawValue) == [
            "salim", "mutall", "mazeed",
            "custom", "endless", "replay", "drillTheMisses",
        ])
    }

    @Test(arguments: everyKind)
    func eachKindReadsBackEqual(kind: SessionKind) {
        #expect(SessionKind(rawValue: kind.rawValue) == kind)
    }

    /// One string column holds both, so a drill's id may never be a kind's name.
    @Test func noTwoKindsShareASavedName() {
        let names = Self.everyKind.map(\.rawValue)
        #expect(Set(names).count == names.count)
    }

    /// A name this version doesn't know is not a kind; nothing stands in for it.
    @Test(arguments: ["", "preset", "Custom", "sound", "endless ", "unknown"])
    func aNameThatIsNoKindReadsAsNil(name: String) {
        #expect(SessionKind(rawValue: name) == nil)
    }
}
