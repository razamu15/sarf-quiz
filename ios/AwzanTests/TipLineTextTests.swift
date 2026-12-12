// How a tip's line is drawn: its example right to left inside one isolate, a particle kept with its verb, and every line one height.

import CoreText
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct TipLineTextTests {
    private let rli = "\u{2067}", fsi = "\u{2068}", pdi = "\u{2069}", noBreakSpace = "\u{00A0}", strut = "\u{200B}"

    /// The line's characters, with or without its struts.
    private func drawn(_ rule: String, _ arabicExample: [String]?, struts: Bool = false, whole: Bool = false) -> String {
        let text = String(TipLineText.attributed(TipLine(rule: rule, arabicExample: arabicExample),
                                                 keepsExampleWhole: whole).characters)
        return struts ? text : text.replacingOccurrences(of: strut, with: "")
    }

    // MARK: The text as drawn

    /// The rule's Arabic is isolated as RunningText isolates it, and a rule with no
    /// example ends where the rule does.
    @Test func theRulesArabicIsIsolated() {
        #expect(drawn("The ending ـتِ is أَنْتِ.", nil) == "The ending \(fsi)ـتِ\(pdi) is \(fsi)أَنْتِ\(pdi).")
    }

    /// The example follows the rule after a space, inside one right-to-left isolate.
    @Test func theExampleIsOneRightToLeftIsolate() {
        #expect(drawn("A rule.", ["يُكْتِبُ", "يُكْتَبُ"])
                == "A rule. \(rli)\(fsi)يُكْتِبُ\(pdi)\(noBreakSpace)· \(fsi)يُكْتَبُ\(pdi)\(pdi)")
    }

    /// A particle and its verb are joined by a space a line does not break at.
    @Test func aParticleIsJoinedToItsVerbByANoBreakSpace() {
        let text = drawn("A rule.", ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"])
        #expect(text.contains("لَنْ\(noBreakSpace)يَكْتُبَا"))
        #expect(!text.contains("لَنْ "))
    }

    /// An example kept whole has no space a line can break at.
    @Test func anExampleKeptWholeHasNoBreak() {
        #expect(drawn("A rule.", ["يُكْتِبُ", "لَنْ يُكْتَبَ"], whole: true)
                == "A rule. \(rli)\(fsi)يُكْتِبُ\(pdi)\(noBreakSpace)·\(noBreakSpace)\(fsi)لَنْ\(noBreakSpace)يُكْتَبَ\(pdi)\(pdi)")
    }

    /// A strut opens the line and follows each space a line can break at, and each strut
    /// is in the Arabic face.
    @Test func aStrutOpensEveryLine() {
        #expect(drawn("The ending ـتِ is أَنْتِ.", ["كَتَبْتِ"], struts: true)
                == "\(strut)The \(strut)ending \(strut)\(fsi)ـتِ\(pdi) \(strut)is \(strut)\(fsi)أَنْتِ\(pdi). "
                + "\(strut)\(rli)\(fsi)كَتَبْتِ\(pdi)\(pdi)")
        let text = TipLineText.attributed(TipLine(rule: "A rule.", arabicExample: nil), keepsExampleWhole: false)
        for run in text.runs where String(text[run.range].characters) == strut {
            #expect(run[AttributeScopes.SwiftUIAttributes.FontAttribute.self] == RunningText.arabicRunFont(.arabicBody))
        }
        #expect(text.runs.filter { String(text[$0.range].characters) == strut }.count == 2)
    }

    // MARK: The order on the line

    /// Where the glyph of each piece's first letter is drawn, in points from the left, as
    /// CoreText lays the line out. An Arabic word's first letter is at its right end. Each
    /// piece is found where it last appears: يَكْتُبَا is also the start of يَكْتُبَانِ.
    private func offsets(of pieces: [String], in rule: String, _ arabicExample: [String]?) -> [CGFloat] {
        let text = drawn(rule, arabicExample, struts: true) as NSString
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text as String))
        var glyphX: [Int: CGFloat] = [:]
        for run in CTLineGetGlyphRuns(line) as! [CTRun] {
            let count = CTRunGetGlyphCount(run)
            var indices = [CFIndex](repeating: 0, count: count)
            var positions = [CGPoint](repeating: .zero, count: count)
            CTRunGetStringIndices(run, CFRange(location: 0, length: count), &indices)
            CTRunGetPositions(run, CFRange(location: 0, length: count), &positions)
            for (index, position) in zip(indices, positions) { glyphX[index] = position.x }
        }
        return pieces.map { piece in
            let index = text.range(of: piece, options: .backwards).location
            precondition(index != NSNotFound, "\(piece) is not on the line")
            guard let x = glyphX[index] else { preconditionFailure("\(piece)'s first letter has no glyph of its own") }
            return x
        }
    }

    /// The first word of a pair is drawn to the right of the second, as Arabic reads.
    @Test func aPairReadsRightToLeft() {
        let x = offsets(of: ["يُكْتِبُ", "يُكْتَبُ"], in: "Look before the last letter.", ["يُكْتِبُ", "يُكْتَبُ"])
        #expect(x[0] > x[1])
    }

    /// A particle is drawn in front of its verb, to its right, and the pair still reads
    /// right to left.
    @Test func aParticleStaysInFrontOfItsVerb() {
        let x = offsets(of: ["يَكْتُبَانِ", "لَنْ", "يَكْتُبَا"], in: "It is dual.", ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"])
        #expect(x[0] > x[1])
        #expect(x[1] > x[2])
    }

    /// The full stop after an Arabic word at the end of the rule stays after it, to its right.
    @Test func punctuationAfterArabicStaysAfterIt() {
        let x = offsets(of: ["is", "أَنْتِ", "."], in: "The ending ـتِ is أَنْتِ.", ["كَتَبْتِ"])
        #expect(x[0] < x[1])
        #expect(x[1] <= x[2])
    }

    // MARK: The line height

    /// A line with Arabic in it stands no taller than a line without.
    @Test func aLineWithArabicIsAsTallAsOneWithout() throws {
        func height(_ line: TipLine) throws -> CGFloat {
            try RenderedView(TipLineText(line).frame(width: 600)).size.height
        }
        let english = try height(TipLine(rule: "A rule.", arabicExample: nil))
        let arabic = try height(TipLine(rule: "A rule.", arabicExample: ["يُكْتِبُ", "يُكْتَبُ"]))
        #expect(abs(english - arabic) < 0.5)
    }

    /// An example that doesn't fit beside its rule starts a line of its own: two lines in
    /// all, with nothing Arabic on the first.
    @Test func anExampleThatDoesNotFitStartsItsOwnLine() throws {
        func drawn(_ rule: String, _ example: [String]?) throws -> RenderedView {
            try RenderedView(TipLineText(TipLine(rule: rule, arabicExample: example)).frame(width: 200))
        }
        let english = try drawn("Look before it.\nAb", nil)
        let withExample = try drawn("Look before it.", ["يَسْتَنْصِرُ", "يَنْصُرُ"])
        #expect(abs(withExample.size.height - english.size.height) < 0.5)
        let arabicTop = try #require(withExample.bounds(of: Midad.ink)).minY
        #expect(arabicTop > english.size.height * 0.4)
    }

    /// An example longer than a line is still broken between its entries, not inside a word.
    @Test func anExampleLongerThanALineBreaksBetweenItsEntries() throws {
        let line = TipLine(rule: "Look.", arabicExample: ["يَسْتَنْصِرُونَ", "يَسْتَنْصِرَانِ"])
        let oneLine = try RenderedView(TipLineText(TipLine(rule: "Look.", arabicExample: nil)).frame(width: 120)).size.height
        let height = try RenderedView(TipLineText(line).frame(width: 120)).size.height
        #expect(height >= 2 * oneLine - 0.5)
    }

    /// The English on a line with Arabic sits as high as on a line without.
    @Test func theEnglishSitsAtOneHeightWithArabicOrWithout() throws {
        func englishTop(_ line: TipLine) throws -> CGFloat {
            let drawn = try RenderedView(TipLineText(line).frame(width: 600))
            return try #require(drawn.bounds(of: Midad.inkMuted)).minY
        }
        let english = try englishTop(TipLine(rule: "Ab cd.", arabicExample: nil))
        let arabic = try englishTop(TipLine(rule: "Ab cd.", arabicExample: ["كَتَبَ"]))
        #expect(abs(english - arabic) < 0.5)
    }
}
