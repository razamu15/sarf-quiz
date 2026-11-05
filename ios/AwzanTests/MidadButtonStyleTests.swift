// The button kinds' sizes: which are full width, how tall each is, and which is a link.

import Testing
@testable import Awzan

struct MidadButtonStyleTests {
    typealias Kind = MidadButtonStyle.Kind

    @Test func eachKindHasItsHeight() {
        #expect(Kind.primary.minHeight == 52)
        #expect(Kind.secondary.minHeight == Midad.tapTarget)
        #expect(Kind.quiet.minHeight == Midad.tapTarget)
        #expect(Kind.small.minHeight == 36)
        // A link draws no box but still takes a full-size tap.
        #expect(Kind.link.minHeight == Midad.tapTarget)
    }

    @Test func onlyPrimaryAndSecondaryFillTheWidth() {
        #expect(Kind.allCases.filter(\.fillsWidth) == [.primary, .secondary])
    }

    @Test func theSmallButtonIsTighterAndLessRound() {
        #expect(Kind.small.sidePadding == Midad.space3)
        #expect(Kind.small.cornerRadius == Midad.radiusSm)
        #expect(Kind.secondary.sidePadding == Midad.space5)
        #expect(Kind.secondary.cornerRadius == Midad.radiusMd)
    }

    @Test func onlyTheLinkIsUnderlinedAndHasNoSidePadding() {
        #expect(Kind.allCases.filter(\.isUnderlined) == [.link])
        #expect(Kind.link.sidePadding == 0)
    }

    @Test func everyKindButTheLinkMovesWhenPressed() {
        #expect(Kind.allCases.filter { !$0.movesWhenPressed } == [.link])
    }
}
