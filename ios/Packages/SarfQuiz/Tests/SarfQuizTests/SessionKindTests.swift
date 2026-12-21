// The saved names of what starts a session, and of Home's three drills, typed out.

import Testing
@testable import SarfQuiz

@Suite("Session kinds")
struct SessionKindTests {
    /// The six kinds that are not a Home drill, written out by hand.
    ///
    /// Used by: everyKind.
    private static let kindsThatAreNoDrill: [SessionKind] = [.coveredMix, .custom, .endless, .replay,
                                                             .drillTheMisses, .drillTheWeakSpot]

    /// Every kind there is: one per drill in `DrillPreset.allCases`, so a new drill is walked too, then the six.
    ///
    /// Used by: every test below that walks the kinds.
    private static let everyKind: [SessionKind] = DrillPreset.allCases.map(SessionKind.preset) + kindsThatAreNoDrill

    /// Whether two kinds are the same case. `==` can't tell: on a `RawRepresentable` it compares the saved names,
    /// so two cases saved under one name would be equal. The switch has no default, so a new kind must be added.
    ///
    /// Used by: eachKindReadsBackAsTheSameCase.
    private static func isSameCase(_ kind: SessionKind, _ other: SessionKind) -> Bool {
        switch kind {
        case .preset(let drill):
            if case .preset(drill) = other { return true }
        case .coveredMix:
            if case .coveredMix = other { return true }
        case .custom:
            if case .custom = other { return true }
        case .endless:
            if case .endless = other { return true }
        case .replay:
            if case .replay = other { return true }
        case .drillTheMisses:
            if case .drillTheMisses = other { return true }
        case .drillTheWeakSpot:
            if case .drillTheWeakSpot = other { return true }
        }
        return false
    }

    @Test func theThreeDrillsSavedIds() {
        #expect(DrillPreset.allCases.map(\.rawValue) == ["salim", "mutall", "mazeed"])
    }

    /// A drill is saved as its own id; every other kind as its name.
    @Test func eachKindIsSavedLikeThis() {
        #expect(Self.everyKind.map(\.rawValue) == [
            "salim", "mutall", "mazeed",
            "coveredMix", "custom", "endless", "replay", "drillTheMisses", "drillTheWeakSpot",
        ])
    }

    @Test(arguments: everyKind)
    func eachKindReadsBackAsTheSameCase(kind: SessionKind) throws {
        let readBack = try #require(SessionKind(rawValue: kind.rawValue), "\(kind.rawValue) reads back as no kind")
        #expect(Self.isSameCase(readBack, kind), "\(kind.rawValue) reads back as \(readBack)")
    }

    /// One string column holds both, so a drill's id may never be a kind's name, including a drill added later.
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
