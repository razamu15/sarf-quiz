// What the paradigm grid draws for a labelling: the person labels, the m / f marks, the gender tint and stripe, and the hit over the tint.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ParadigmGridLabellingTests {
    private static let width: CGFloat = 358
    private static let personWidth = ParadigmGridLabelColumns.personLabelsWidth
    private static let marksWidth = ParadigmGridLabelColumns.genderMarksWidth

    /// Every text in the words is a space, which has a line's height and no ink, so the only
    /// ink on the grid is the labels' and the rows are as tall as real ones.
    private static let emptyHeads = (0..<3).map { _ in ParadigmGridColumnHead(arabic: " ", english: " ") }

    private func labelling(_ personLabels: ParadigmGridLabelling.PersonLabels,
                           _ language: ParadigmGridLabelling.Language,
                           _ genderMark: ParadigmGridLabelling.GenderMark) -> ParadigmGridLabelling {
        ParadigmGridLabelling(personLabels: personLabels, language: language, genderMark: genderMark)
    }

    /// A grid whose words are empty, with the cells in `hits` (by place) outlined.
    private func drawn(_ layout: ParadigmGridLayout, _ labelling: ParadigmGridLabelling,
                      hits: Set<Int> = []) throws -> RenderedView {
        let cells = (0..<layout.cellCount).map {
            ParadigmGridCell(pronoun: " ", word: " ", mark: hits.contains($0) ? .met : .plain)
        }
        return try RenderedView(
            ParadigmGrid(layout, cells: cells, columnHeads: Self.emptyHeads,
                         rowHeads: ParadigmGridSamples.rowHeads, labelling: labelling)
                .frame(width: Self.width))
    }

    private func strip(_ grid: RenderedView, from x: CGFloat, to endX: CGFloat) -> CGRect {
        CGRect(x: x, y: 0, width: endX - x, height: grid.size.height)
    }

    // MARK: The person labels

    /// Arabic only, so the label's ink is the only ink: it is in the strip on the right and
    /// nowhere else.
    @Test func personLabelsOnTheRightStandBesideTheSingular() throws {
        let grid = try drawn(.fullChart, labelling(.right, .arabic, .none))
        #expect(grid.share(of: Midad.ink, in: strip(grid, from: Self.width - Self.personWidth, to: Self.width)) > 0.001)
        #expect(grid.share(of: Midad.ink, in: strip(grid, from: 0, to: Self.width - Self.personWidth)) == 0)
    }

    @Test func personLabelsOnTheLeftStandBesideThePlural() throws {
        let grid = try drawn(.fullChart, labelling(.left, .arabic, .none))
        #expect(grid.share(of: Midad.ink, in: strip(grid, from: 0, to: Self.personWidth)) > 0.001)
        #expect(grid.share(of: Midad.ink, in: strip(grid, from: Self.personWidth, to: Self.width)) == 0)
    }

    @Test func personLabelsOffDrawNoLabel() throws {
        #expect(try !drawn(.fullChart, labelling(.off, .arabic, .none)).contains(Midad.ink))
    }

    /// One label to a person: each of the three has its own run of ink down the strip,
    /// the I / we label under the "you" label.
    @Test func eachPersonHasOneLabel() throws {
        let grid = try drawn(.fullChart, labelling(.right, .arabic, .none))
        let x = Self.width - Self.personWidth
        let labelRows = (0..<Int(grid.size.height)).filter { y in
            grid.share(of: Midad.ink, in: CGRect(x: x, y: CGFloat(y), width: Self.personWidth, height: 1)) > 0
        }
        // Ink more than a few points apart is a separate label; a word's own marks are closer.
        let labels = labelRows.reduce(into: [[Int]]()) { groups, y in
            if let last = groups.last?.last, y - last <= 12 { groups[groups.count - 1].append(y) } else { groups.append([y]) }
        }
        #expect(labels.count == 3)
    }

    /// The command is one person, so it has one label, over both rows.
    @Test func theCommandHasOneLabelOverBothRows() throws {
        let grid = try drawn(.command, labelling(.right, .arabic, .none))
        let x = Self.width - Self.personWidth
        let rowsOfInk = (0..<Int(grid.size.height)).filter { y in
            grid.share(of: Midad.ink, in: CGRect(x: x, y: CGFloat(y), width: Self.personWidth, height: 1)) > 0
        }
        let middle = grid.size.height / 2
        // Centred over the two rows, so about half way down the grid.
        #expect(abs(CGFloat(rowsOfInk.first!) + CGFloat(rowsOfInk.last! - rowsOfInk.first!) / 2 - middle) < grid.size.height * 0.2)
    }

    // MARK: The m / f marks

    /// The marks are `inkMuted`, as are no other texts here. With the person labels on
    /// the right, the column stands between them and the words.
    @Test func theMarkColumnStandsBetweenTheLabelsAndTheWords() throws {
        let grid = try drawn(.fullChart, labelling(.right, .arabic, .text))
        let marks = strip(grid, from: Self.width - Self.personWidth - Self.marksWidth, to: Self.width - Self.personWidth)
        #expect(grid.share(of: Midad.inkMuted, in: marks) > 0.001)
        #expect(grid.share(of: Midad.inkMuted, in: strip(grid, from: 0, to: marks.minX)) == 0)
    }

    @Test func withLabelsOffTheMarksStandOnTheRight() throws {
        let grid = try drawn(.fullChart, labelling(.off, .arabic, .text))
        #expect(grid.share(of: Midad.inkMuted, in: strip(grid, from: Self.width - Self.marksWidth, to: Self.width)) > 0.001)
        #expect(grid.share(of: Midad.inkMuted, in: strip(grid, from: 0, to: Self.width - Self.marksWidth)) == 0)
    }

    @Test func withLabelsOnTheLeftTheMarksStandBesideTheWords() throws {
        let grid = try drawn(.fullChart, labelling(.left, .arabic, .text))
        let marks = strip(grid, from: Self.personWidth, to: Self.personWidth + Self.marksWidth)
        #expect(grid.share(of: Midad.inkMuted, in: marks) > 0.001)
        #expect(grid.share(of: Midad.inkMuted, in: strip(grid, from: marks.maxX, to: Self.width)) == 0)
    }

    /// The I / we row has no gender, so the last row's cell in the mark column is blank.
    @Test func theIAndWeRowHasNoMark() throws {
        let grid = try drawn(.fullChart, labelling(.off, .arabic, .text))
        let lastRow = CGRect(x: Self.width - Self.marksWidth, y: grid.size.height - 60, width: Self.marksWidth, height: 56)
        #expect(grid.share(of: Midad.inkMuted, in: lastRow) == 0)
        let youRows = CGRect(x: Self.width - Self.marksWidth, y: grid.size.height - 270, width: Self.marksWidth, height: 200)
        #expect(grid.share(of: Midad.inkMuted, in: youRows) > 0.001)
    }

    @Test func noMarkColumnWhenGenderIsShownAnotherWay() throws {
        for mark in [ParadigmGridLabelling.GenderMark.colour, .stripe, .none] {
            #expect(try !drawn(.fullChart, labelling(.off, .arabic, mark)).contains(Midad.inkMuted))
        }
    }

    // MARK: The tint

    @Test func colourTintsEachRowInItsGender() throws {
        let grid = try drawn(.command, labelling(.off, .arabic, .colour))
        #expect(grid.share(of: Midad.genderMasculineSoft) > 0.2)
        #expect(grid.share(of: Midad.genderFeminineSoft) > 0.2)
    }

    @Test func noOtherSettingTints() throws {
        for mark in [ParadigmGridLabelling.GenderMark.text, .stripe, .none] {
            let grid = try drawn(.command, labelling(.off, .arabic, mark))
            #expect(!grid.contains(Midad.genderMasculineSoft))
            #expect(!grid.contains(Midad.genderFeminineSoft))
        }
    }

    /// The I / we row has no gender, so it stays `raised` while the others are tinted.
    @Test func theIAndWeRowIsNotTinted() throws {
        let grid = try drawn(.fullChart, labelling(.off, .arabic, .colour))
        let lastRow = CGRect(x: 0, y: grid.size.height - 60, width: Self.width, height: 56)
        #expect(grid.share(of: Midad.genderMasculineSoft, in: lastRow) == 0)
        #expect(grid.share(of: Midad.genderFeminineSoft, in: lastRow) == 0)
        #expect(grid.share(of: Midad.raised, in: lastRow) > 0.5)
    }

    /// The met cell is gold over the tint: the first cell is أَنْتَ, a masculine row, and
    /// its column shows `selectSoft`, not the masculine tint.
    @Test func theHitKeepsItsFillOverTheTint() throws {
        let tinted = try drawn(.command, labelling(.off, .arabic, .colour), hits: [0])
        let singular = strip(tinted, from: Self.width * 2 / 3, to: Self.width)
        #expect(tinted.share(of: Midad.selectSoft, in: singular) > 0.1)
        #expect(tinted.share(of: Midad.selectLine) > 0.005)
        // The rest of that row still carries the tint.
        #expect(tinted.share(of: Midad.genderMasculineSoft) > 0.1)
    }

    @Test func aHitIsGoldWhateverTheRowsGender() {
        let hit = ParadigmGridCell(pronoun: "هِيَ", word: "تَنْصُرُ", mark: .met)
        for gender in [ParadigmGridGender.masculine, .feminine] {
            #expect(ParadigmGrid.fill(of: hit, rowGender: gender, genderMark: .colour) == Midad.selectSoft)
        }
    }

    @Test func aGapStaysOnGroundOverTheTint() {
        let gap = ParadigmGridCell(pronoun: "أَنْتُنَّ", word: nil, mark: .plain)
        #expect(ParadigmGrid.fill(of: gap, rowGender: .feminine, genderMark: .colour) == Midad.ground)
    }

    @Test func eachGendersTintIsItsSoftColour() {
        let cell = ParadigmGridCell(pronoun: "هُوَ", word: "يَنْصُرُ", mark: .plain)
        #expect(ParadigmGrid.fill(of: cell, rowGender: .masculine, genderMark: .colour) == Midad.genderMasculineSoft)
        #expect(ParadigmGrid.fill(of: cell, rowGender: .feminine, genderMark: .colour) == Midad.genderFeminineSoft)
        #expect(ParadigmGrid.fill(of: cell, rowGender: nil, genderMark: .colour) == Midad.raised)
    }

    // MARK: The stripe

    @Test func eachGendersStripeIsItsLineColour() {
        #expect(ParadigmGrid.stripeColour(rowGender: .masculine, genderMark: .stripe) == Midad.genderMasculineLine)
        #expect(ParadigmGrid.stripeColour(rowGender: .feminine, genderMark: .stripe) == Midad.genderFeminineLine)
    }

    @Test func noStripeWithoutAGenderOrTheStripeSetting() {
        #expect(ParadigmGrid.stripeColour(rowGender: nil, genderMark: .stripe) == nil)
        for mark in [ParadigmGridLabelling.GenderMark.text, .colour, .none] {
            #expect(ParadigmGrid.stripeColour(rowGender: .masculine, genderMark: mark) == nil)
        }
    }

    /// The stripe is 3pt along the grid's right edge, in each row's colour, when labels are off.
    @Test func theStripeIsOnTheRightEdgeWhenLabelsAreOffOrOnTheRight() throws {
        for personLabels in [ParadigmGridLabelling.PersonLabels.off, .right] {
            let grid = try drawn(.command, labelling(personLabels, .arabic, .stripe))
            let x = personLabels == .off ? Self.width : Self.width - Self.personWidth
            let edge = strip(grid, from: x - 3.5, to: x - 1)
            #expect(grid.share(of: Midad.genderMasculineLine, in: edge) > 0.2)
            #expect(grid.share(of: Midad.genderFeminineLine, in: edge) > 0.2)
            #expect(grid.share(of: Midad.genderMasculineLine, in: strip(grid, from: 0, to: x - 8)) == 0)
        }
    }

    @Test func theStripeIsOnTheLeftWhenLabelsAreOnTheLeft() throws {
        let grid = try drawn(.command, labelling(.left, .arabic, .stripe))
        let edge = strip(grid, from: Self.personWidth + 1, to: Self.personWidth + 3.5)
        #expect(grid.share(of: Midad.genderMasculineLine, in: edge) > 0.2)
        #expect(grid.share(of: Midad.genderFeminineLine, in: edge) > 0.2)
        #expect(grid.share(of: Midad.genderMasculineLine, in: strip(grid, from: Self.personWidth + 8, to: Self.width)) == 0)
    }

    /// The I / we row has no gender, so no stripe runs beside it.
    @Test func theIAndWeRowHasNoStripe() throws {
        let grid = try drawn(.fullChart, labelling(.off, .arabic, .stripe))
        let lastRow = CGRect(x: Self.width - 4, y: grid.size.height - 60, width: 3, height: 56)
        #expect(grid.share(of: Midad.genderMasculineLine, in: lastRow) == 0)
        #expect(grid.share(of: Midad.genderFeminineLine, in: lastRow) == 0)
    }

    // MARK: Nothing

    /// No labels and no gender mark is the grid as it was: the same size and no label ink.
    @Test func noLabelsAndNoGenderDrawNothingExtra() throws {
        let grid = try drawn(.fullChart, labelling(.off, .arabicOverEnglish, .none))
        #expect(!grid.contains(Midad.ink))
        #expect(!grid.contains(Midad.genderMasculineSoft))
        #expect(!grid.contains(Midad.genderMasculineLine))
    }
}
