// The answer sheet's account of the word as drawn: the lines under the word, the grid's columns and how it wraps, and the notes.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct AnswerSheetFactsLayoutTests {
    /// The details drawn on their own at this width and text size: in the sheet they sit
    /// in a scroll view, which an offscreen drawing leaves blank.
    private func details(_ facts: AnswerSheetFacts, width: CGFloat = 350,
                         size: DynamicTypeSize = .large) throws -> RenderedView {
        try RenderedView(
            AnswerSheetDetails(diff: nil, incorrectRows: nil, facts: facts, tips: [])
                .frame(width: width)
                .environment(\.dynamicTypeSize, size)
        )
    }

    private static func grid(_ count: Int) -> AnswerSheetFacts {
        AnswerSheetFacts(word: "تَنْصُرُ", sourceLines: [],
                         grid: Array(repeating: AnswerSheetFact(label: "Tense", arabic: "مُضَارِع", english: "present"),
                                     count: count),
                         notes: [])
    }

    /// Up to four facts share a line, two at the accessibility sizes, and the lines share
    /// the facts evenly.
    @Test func theGridsColumns() {
        #expect(AnswerSheetFactGrid.mostInALine(at: .large) == 4)
        #expect(AnswerSheetFactGrid.mostInALine(at: .xxxLarge) == 4)
        #expect(AnswerSheetFactGrid.mostInALine(at: .accessibility1) == 2)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 1, mostInALine: 4) == 1)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 4, mostInALine: 4) == 4)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 5, mostInALine: 4) == 3)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 6, mostInALine: 4) == 3)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 7, mostInALine: 4) == 4)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 4, mostInALine: 2) == 2)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 3, mostInALine: 2) == 2)
        #expect(AnswerSheetFactGrid.columnCount(factCount: 0, mostInALine: 4) == 0)
    }

    /// Four facts take one line; five take a second, and the facts keep their size.
    @Test func theGridWrapsPastFour() throws {
        let four = try details(Self.grid(4)).size.height
        let five = try details(Self.grid(5)).size.height
        #expect(five > four + 40)
    }

    /// At the largest text four facts take two lines of two.
    @Test func atTheLargestTextTheGridTakesTwoALine() throws {
        let two = try details(Self.grid(2), size: .accessibility5).size.height
        let four = try details(Self.grid(4), size: .accessibility5).size.height
        #expect(four > two + 60)
    }

    /// A fact with no Arabic, or no English, or no name, still draws.
    @Test func aFactWithSomePartsDraws() throws {
        func height(_ fact: AnswerSheetFact) throws -> CGFloat {
            try details(AnswerSheetFacts(word: "", sourceLines: [], grid: [fact], notes: [])).size.height
        }
        let whole = try height(AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"))
        let noName = try height(AnswerSheetFact(label: nil, arabic: "مَرْفُوع", english: "marfūʿ"))
        let englishOnly = try height(AnswerSheetFact(label: nil, arabic: nil, english: "to help"))
        #expect(whole > noName && noName > englishOnly)
    }

    /// The root is drawn as tiles: their raised fill and strong border, which no other
    /// line draws.
    @Test func theRootIsDrawnAsTiles() throws {
        let verb = AnswerSheetSourceLine("Verb", .text("نَصَرَ يَنْصُرُ · Form I"))
        let withRoot = try details(AnswerSheetFacts(
            word: "تَنْصُرُ", sourceLines: [AnswerSheetSourceLine("Root", .rootLetters(["ن", "ص", "ر"])), verb],
            grid: [], notes: []))
        let without = try details(AnswerSheetFacts(word: "تَنْصُرُ", sourceLines: [verb], grid: [], notes: []))
        #expect(withRoot.contains(Midad.lineStrong))
        #expect(!without.contains(Midad.lineStrong))
    }

    /// Each line under the word adds to the details: a Form I line makes them taller.
    @Test func aFormILineAddsALine() throws {
        let verb = AnswerSheetSourceLine("Verb", .text("قَدَّمَ يُقَدِّمُ · Form II"))
        let formI = AnswerSheetSourceLine("Form I", .text("قَدُمَ يَقْدُمُ · “to be old / ancient”"))
        let two = try details(AnswerSheetFacts(word: "يُقَدِّمَانِ", sourceLines: [verb, formI], grid: [], notes: []))
        let one = try details(AnswerSheetFacts(word: "يُقَدِّمَانِ", sourceLines: [verb], grid: [], notes: []))
        #expect(two.size.height > one.size.height + 20)
    }

    /// The notes add to the details.
    @Test func theNotesAreDrawnUnderTheGrid() throws {
        let grid = Self.grid(3)
        let withNote = try details(AnswerSheetFacts(word: grid.word, sourceLines: [], grid: grid.grid,
                                                    notes: ["It follows شَرِبَ يَشْرَبُ, kasra / fatḥa."]))
        #expect(withNote.size.height > (try details(grid)).size.height + 10)
    }
}
