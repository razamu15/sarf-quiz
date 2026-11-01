// The marks, and the shapes the grammar tables are written in.

import Testing
@testable import SarfCore

@Suite("Marks")
struct MarkTests {
    @Test func fiveMarksAtTheirOwnScalars() {
        #expect(Mark.fatha.value == 0x064E)
        #expect(Mark.damma.value == 0x064F)
        #expect(Mark.kasra.value == 0x0650)
        #expect(Mark.sukun.value == 0x0652)
        #expect(Mark.shadda.value == 0x0651)
    }

    @Test func theVowelsAreTheHarakat() {
        for haraka in Haraka.allCases {
            let mark: Unicode.Scalar = switch haraka {
            case .fatha: Mark.fatha
            case .damma: Mark.damma
            case .kasra: Mark.kasra
            }
            #expect(mark == haraka.scalar, "\(haraka)")
        }
    }

    /// The letters the templates write by name are one scalar each, so a scalar
    /// comparison sees them whole.
    @Test func theLettersTheTemplatesWriteAreSingleScalars() {
        for letter in ["أ", "ا", "و", "ي", "ت", "ن"] {
            #expect(letter.unicodeScalars.count == 1, "\(letter)")
        }
        #expect("أ".unicodeScalars.first?.value == 0x0623)
    }
}

@Suite("Endings")
struct AffixTests {
    @Test func aFinalMarkIsAMarkOrNothing() {
        #expect(FinalMark.fatha.scalar == Mark.fatha)
        #expect(FinalMark.damma.scalar == Mark.damma)
        #expect(FinalMark.kasra.scalar == Mark.kasra)
        #expect(FinalMark.sukun.scalar == Mark.sukun)
        #expect(FinalMark.bare.scalar == nil)
    }

    @Test func writtenIntoAWordABareMarkIsEmpty() {
        #expect(FinalMark.bare.string == "")
        #expect(FinalMark.sukun.string.unicodeScalars.map(\.value) == [0x0652])
    }

    @Test func anAffixIsItsMarkAndItsLetters() {
        let affix = Affix(.sukun, "تُ")
        #expect(affix.mark == .sukun)
        #expect(affix.suffix == "تُ")
        #expect(affix == Affix(.sukun, "تُ"))
        #expect(affix != Affix(.fatha, "تُ"))
    }
}
