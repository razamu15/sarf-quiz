// What the comparison table draws: the tint of a differing row, which clusters carry the sign colour, one line for every word, and the absent words.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ComparisonTableTests {
    private func word(_ text: String, differing: Range<Int>? = nil) -> ComparedWord {
        ComparedWord(clusters: text.map(String.init), differingClusters: differing)
    }

    /// The same word on both sides.
    private func sameRow(_ text: String = "يَكْتُبُ", hint: String = "he") -> ComparisonRow {
        ComparisonRow(id: "same", pronoun: "هُوَ", pronounHint: hint, left: word(text), right: word(text), differs: false)
    }

    /// يَكْتُبُ beside يُكْتَبُ, with the clusters that differ marked.
    private func differingRow(hint: String = "he") -> ComparisonRow {
        ComparisonRow(id: "differs", pronoun: "هُوَ", pronounHint: hint,
                      left: word("يَكْتُبُ", differing: 2..<3), right: word("يُكْتَبُ", differing: 2..<3), differs: true)
    }

    /// A table 360pt wide with empty headings, so no heading draws in `ink`.
    private func table(_ rows: [ComparisonRow], absent: String = "no word") -> some View {
        ComparisonTable(leftHeading: "", rightHeading: "", rows: rows, absentWords: absent).frame(width: 360)
    }

    // MARK: Tint and ink

    @Test func aDifferingRowIsTintedAndASameRowIsNot() throws {
        // A blended hairline edge can match the tint by chance, so the tint is measured by area.
        let tinted = try RenderedView(table([differingRow()])).points(of: Midad.fill)
        let plain = try RenderedView(table([sameRow()])).points(of: Midad.fill)
        #expect(tinted > 2000, "tinted \(tinted)")
        #expect(plain < 100, "plain \(plain)")
    }

    /// A same row is dimmed to `inkMuted`; a differing row keeps full `ink` for its letters.
    @Test func aSameRowIsDimmedAndADifferingRowIsInInk() throws {
        let same = try RenderedView(table([sameRow(hint: "")]))
        #expect(same.points(of: Midad.inkMuted) > 3 * same.points(of: Midad.ink), "same \(same.points(of: Midad.inkMuted)) \(same.points(of: Midad.ink))")
        let differing = try RenderedView(table([differingRow(hint: "")]))
        #expect(differing.points(of: Midad.ink) > 3 * differing.points(of: Midad.inkMuted), "differing \(differing.points(of: Midad.ink)) \(differing.points(of: Midad.inkMuted))")
    }

    @Test func aTintCanBeSetThroughTheEnvironment() throws {
        let onGround = table([differingRow()]).environment(\.comparisonDifferingRowTint, Midad.ground)
        #expect(try RenderedView(onGround).points(of: Midad.fill) < 100)
    }

    // MARK: Which letters carry the sign

    @Test func aWordThatIsTheSameHasNoSignColour() throws {
        let view = try RenderedView(table([sameRow()]))
        #expect(!view.contains(Midad.sign))
        #expect(!view.contains(Midad.signSoft))
    }

    /// Only the third cluster of يَكْتُبُ is `sign`, on `signSoft`, so the `sign` letters cover
    /// less of the row than the `ink` ones.
    @Test func onlyTheDifferingClustersCarryTheSign() throws {
        let view = try RenderedView(table([differingRow()]))
        #expect(view.contains(Midad.signSoft))
        let sign = try #require(view.bounds(of: Midad.sign))
        let ink = try #require(view.bounds(of: Midad.ink))
        #expect(view.area(of: Midad.sign) < view.area(of: Midad.ink))
        // The marked cluster sits inside the word, not at an end it does not have.
        #expect(sign.width < ink.width)
    }

    /// Reading order runs right to left: the first cluster is the rightmost, so marking it
    /// puts the `sign` on the right of the `ink`, not the left.
    @Test func theFirstClusterIsOnTheRight() throws {
        let first = ComparisonRow(id: "first", pronoun: "هُوَ", pronounHint: "",
                                  left: word("يَكْتُبُ", differing: 0..<1), right: word("يَكْتُبُ", differing: 0..<1), differs: true)
        let view = try RenderedView(table([first]))
        let sign = try #require(view.bounds(of: Midad.sign))
        let last = ComparisonRow(id: "last", pronoun: "هُوَ", pronounHint: "",
                                 left: word("يَكْتُبُ", differing: 3..<4), right: word("يَكْتُبُ", differing: 3..<4), differs: true)
        let lastView = try RenderedView(table([last]))
        let lastSign = try #require(lastView.bounds(of: Midad.sign))
        // The last cluster is drawn further left than the first.
        #expect(lastSign.minX < sign.minX)
    }

    // MARK: One line

    /// A word of thirty clusters scales down; the row is no taller than a short word's.
    @Test func aLongWordDoesNotWrap() throws {
        let long = String(repeating: "يَسْتَكْتِبُونَ", count: 3)
        let short = try RenderedView(table([sameRow("يَكْتُبُ")])).size.height
        let tall = try RenderedView(table([sameRow(long)])).size.height
        #expect(abs(short - tall) < 0.5, "short \(short), long \(tall)")
    }

    /// Every row of a table is as tall as the others, whatever its words, so the columns
    /// stay aligned.
    @Test func rowsOfDifferentWordsAreTheSameHeight() throws {
        let one = try RenderedView(table([sameRow("يَكْتُبُ")])).size.height
        let three = try RenderedView(table([sameRow("يَكْتُبُ"), sameRow("يَسْتَكْتِبُونَ"), sameRow("نَصَرَ")])).size.height
        let heading = try RenderedView(table([])).size.height
        #expect(abs((three - heading) - 3 * (one - heading)) < 0.5)
    }

    // MARK: Absent words

    @Test func aSideWithNoWordShowsTheAbsentWordsInMutedInk() throws {
        let row = ComparisonRow(id: "none", pronoun: "هُوَ", pronounHint: "", left: word("كَتَبَ"), right: nil, differs: false)
        // The right word's half of the row holds nothing else in that colour.
        let rightHalf = CGRect(x: 200, y: 0, width: 160, height: 120)
        let shown = try RenderedView(table([row], absent: "no word")).share(of: Midad.inkMuted, in: rightHalf)
        let left = try RenderedView(table([row], absent: "")).share(of: Midad.inkMuted, in: rightHalf)
        #expect(shown > 0.001 && left == 0, "shown \(shown), left out \(left)")
    }

    /// A word against nothing is tinted like a difference.
    @Test func aSideWithNoWordMakesTheRowTinted() throws {
        let row = ComparisonRow(id: "none", pronoun: "هُوَ", pronounHint: "", left: word("كَتَبَ"), right: nil, differs: false)
        #expect(try RenderedView(table([row])).points(of: Midad.fill) > 2000)
    }

    // MARK: Large text

    /// At the largest size the hint is dropped, to leave the Arabic room.
    @Test func theHintIsDroppedAtAccessibilitySizes() throws {
        let row = differingRow(hint: "they two (m)")
        let normal = try RenderedView(table([row])).points(of: Midad.inkMuted)
        let large = try RenderedView(table([row]).environment(\.dynamicTypeSize, .accessibility5)).points(of: Midad.inkMuted)
        #expect(normal > 3 * large + 10, "normal \(normal), large \(large)")
    }

    /// The words are scaled to their columns at the largest size, and none of the drawn
    /// letters runs out of the table.
    @Test func theLargestTextDoesNotClip() throws {
        let long = String(repeating: "يَسْتَكْتِبُونَ", count: 2)
        let row = ComparisonRow(id: "long", pronoun: "أَنْتُمَا", pronounHint: "you two (m)",
                                left: word(long, differing: 0..<5), right: word(long, differing: 0..<5), differs: true)
        let view = try RenderedView(table([row]).environment(\.dynamicTypeSize, .accessibility5))
        let ink = try #require(view.bounds(of: Midad.ink))
        #expect(view.size.width == 360)
        // Clear of the table's edges, past the box's own border and padding.
        #expect(ink.minX > 4 && ink.maxX < view.size.width - 4, "\(ink)")
    }
}
