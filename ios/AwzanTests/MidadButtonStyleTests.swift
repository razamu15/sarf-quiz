// The button kinds' sizes and colours: which are full width, how tall each is, which
// is a link, and each one's label, fill and border, enabled and disabled.

import SwiftUI
import Testing
@testable import Awzan

struct MidadButtonStyleTests {
    typealias Kind = MidadButtonStyle.Kind

    @Test func eachKindHasItsHeight() {
        #expect(Kind.primary.minHeight == 52)
        #expect(Kind.secondary.minHeight == Midad.tapTarget)
        #expect(Kind.quiet.minHeight == Midad.tapTarget)
        #expect(Kind.small.minHeight == 36)
        // The narrow secondary stands beside the primary, so it matches the primary's height.
        #expect(Kind.secondaryNarrow.minHeight == Kind.primary.minHeight)
        // A link draws no box but still takes a full-size tap.
        #expect(Kind.link.minHeight == Midad.tapTarget)
    }

    @Test func onlyPrimaryAndSecondaryFillTheWidth() {
        #expect(Kind.allCases.filter(\.fillsWidth) == [.primary, .secondary])
    }

    /// The narrow secondary keeps the secondary's padding, corner, ink, fill and border.
    @Test func theNarrowSecondaryLooksLikeTheSecondary() {
        #expect(Kind.secondaryNarrow.sidePadding == Kind.secondary.sidePadding)
        #expect(Kind.secondaryNarrow.cornerRadius == Kind.secondary.cornerRadius)
        for isEnabled in [true, false] {
            #expect(Kind.secondaryNarrow.labelInk(isEnabled: isEnabled) == Kind.secondary.labelInk(isEnabled: isEnabled))
            #expect(Kind.secondaryNarrow.fill(isEnabled: isEnabled) == Kind.secondary.fill(isEnabled: isEnabled))
            #expect(Kind.secondaryNarrow.border(isEnabled: isEnabled)?.color
                == Kind.secondary.border(isEnabled: isEnabled)?.color)
            #expect(Kind.secondaryNarrow.border(isEnabled: isEnabled)?.style
                == Kind.secondary.border(isEnabled: isEnabled)?.style)
        }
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

    // MARK: Colours

    @Test func eachKindsLabelHasItsInk() {
        #expect(Kind.allCases.map { $0.labelInk(isEnabled: true) }
            == [Midad.onAction, Midad.ink, Midad.inkMuted, Midad.ink, Midad.ink, Midad.ink])
        // Disabled, only the primary keeps a readable label, on its grey fill.
        #expect(Kind.allCases.map { $0.labelInk(isEnabled: false) }
            == [Midad.inkMuted, Midad.inkFaint, Midad.inkFaint, Midad.inkFaint, Midad.inkFaint, Midad.inkFaint])
    }

    @Test func onlyTheOutlinedKindsAreRaisedAndThePrimaryIsFilled() {
        #expect(Kind.allCases.map { $0.fill(isEnabled: true) }
            == [Midad.action, Midad.raised, .clear, Midad.raised, .clear, Midad.raised])
        #expect(Kind.allCases.map { $0.fill(isEnabled: false) }
            == [Midad.fill, .clear, .clear, .clear, .clear, .clear])
    }

    @Test func theQuietButtonAndTheLinkHaveNoBorder() {
        for isEnabled in [true, false] {
            #expect(Kind.quiet.border(isEnabled: isEnabled) == nil)
            #expect(Kind.link.border(isEnabled: isEnabled) == nil)
        }
    }

    @Test func thePrimarysBorderIsItsFill() {
        #expect(Kind.primary.border(isEnabled: true)?.color == Midad.action)
        #expect(Kind.primary.border(isEnabled: true)?.style == StrokeStyle(lineWidth: 1))
        #expect(Kind.primary.border(isEnabled: false)?.color == Midad.fill)
        #expect(Kind.primary.border(isEnabled: false)?.style == StrokeStyle(lineWidth: 1))
    }

    /// The secondary and the small button share their outline, dashed when disabled.
    @Test func anOutlinedButtonIsDashedWhenDisabled() {
        for kind in [Kind.secondary, .small] {
            #expect(kind.border(isEnabled: true)?.color == Midad.lineStrong, "\(kind)")
            #expect(kind.border(isEnabled: true)?.style == StrokeStyle(lineWidth: 1), "\(kind)")
            #expect(kind.border(isEnabled: false)?.color == Midad.lineStrong, "\(kind)")
            #expect(kind.border(isEnabled: false)?.style == StrokeStyle(lineWidth: 1, dash: [4, 3]), "\(kind)")
        }
    }

    /// The order the kinds are listed in, which the colour tests above read.
    @Test func theKindsAreListedInOrder() {
        #expect(Kind.allCases == [.primary, .secondary, .quiet, .small, .link, .secondaryNarrow])
    }
}
