// The answer sheet's account of the word as drawn: the word beside its root and verb, the grid's columns and how it wraps, and the notes.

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
        AnswerSheetFacts(word: "تَنْصُرُ", pronounParts: [], source: .sample(),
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
            try details(AnswerSheetFacts(word: "", pronounParts: [], source: .sample(), grid: [fact], notes: [])).size.height
        }
        let whole = try height(AnswerSheetFact(label: "Iʿrāb", arabic: "مَرْفُوع", english: "marfūʿ"))
        let noName = try height(AnswerSheetFact(label: nil, arabic: "مَرْفُوع", english: "marfūʿ"))
        let englishOnly = try height(AnswerSheetFact(label: nil, arabic: nil, english: "to help"))
        #expect(whole > noName && noName > englishOnly)
    }

    private static func word(_ word: String, verb: String, note: String,
                             parts: [AnswerSheetPronounParts] = []) -> AnswerSheetFacts {
        AnswerSheetFacts(word: word, pronounParts: parts, source: .sample(root: ["ن", "ص", "ر"], verb: verb, note: note),
                         grid: [], notes: [])
    }

    private static let masculinePlural = [AnswerSheetPronounParts(gender: "masculine", number: "plural", person: "3rd person")]

    /// The root is drawn as tiles: their raised fill and strong border, which nothing
    /// else in the details draws.
    @Test func theRootIsDrawnAsTiles() throws {
        let withRoot = try details(Self.word("تَنْصُرُ", verb: "نَصَرَ يَنْصُرُ", note: "Form I"))
        let without = try details(AnswerSheetFacts(word: "تَنْصُرُ", pronounParts: [],
                                                   source: .sample(verb: "نَصَرَ يَنْصُرُ", note: "Form I"), grid: [], notes: []))
        #expect(withRoot.contains(Midad.lineStrong))
        #expect(!without.contains(Midad.lineStrong))
    }

    /// A short word sits beside its root and verb, so the block is as tall as the taller
    /// side, not both.
    @Test func aShortWordSitsBesideItsRootAndVerb() throws {
        let beside = try details(Self.word("تَنْصُرُ", verb: "نَصَرَ يَنْصُرُ", note: "Form I")).size.height
        let wordAlone = try details(AnswerSheetFacts(word: "تَنْصُرُ", pronounParts: [], source: .sample(),
                                                     grid: [], notes: [])).size.height
        #expect(beside < wordAlone + 40)
    }

    /// The widest word fits beside its verb at a phone's width. Where the two do not fit,
    /// the word stands over its root and verb, which adds their height to its own.
    @Test func aWordThatDoesNotFitStandsOverItsRootAndVerb() throws {
        let long = Self.word("يَسْتَغْفِرُونَ", verb: "اِسْتَغْفَرَ يَسْتَغْفِرُ", note: "Form X")
        let beside = try details(long).size.height
        let over = try details(long, width: 250).size.height
        #expect(over > beside + 60)
    }

    /// Beside the verb the pronoun's parts take two lines under the word; over it, one.
    @Test func thePronounsPartsTakeTwoLinesBesideAndOneOver() throws {
        func added(width: CGFloat) throws -> CGFloat {
            try details(Self.word("يَسْتَغْفِرُونَ", verb: "اِسْتَغْفَرَ يَسْتَغْفِرُ", note: "Form X", parts: Self.masculinePlural),
                        width: width).size.height
                - details(Self.word("يَسْتَغْفِرُونَ", verb: "اِسْتَغْفَرَ يَسْتَغْفِرُ", note: "Form X"), width: width).size.height
        }
        // Over: one line of caption is added whole.
        let over = try added(width: 250)
        #expect(over > 10 && over < 24)
        // Beside: two lines, on a side centred against the other, so they add less than their own height at most.
        let beside = try added(width: 350)
        #expect(beside >= 0 && beside <= 34)
    }

    /// A word that is several pronouns has a line for each, so a third pronoun adds a line.
    @Test func eachPronounOfTheWordHasItsLine() throws {
        let she = AnswerSheetPronounParts(gender: "feminine", number: "dual", person: "3rd")
        let youM = AnswerSheetPronounParts(gender: "masculine", number: "dual", person: "2nd")
        let youF = AnswerSheetPronounParts(gender: "feminine", number: "dual", person: "2nd")
        func height(_ parts: [AnswerSheetPronounParts]) throws -> CGFloat {
            try details(Self.word("تَنْصُرَانِ", verb: "نَصَرَ يَنْصُرُ", note: "Form I", parts: parts)).size.height
        }
        let two = try height([she, youM])
        let three = try height([she, youM, youF])
        #expect(three > two + 10 && three < two + 24)
    }

    /// At the largest text nothing sits side by side, and the block still draws whole.
    @Test func atTheLargestTextTheWordStandsOverItsRootAndVerb() throws {
        let large = try details(Self.word("تَنْصُرُ", verb: "نَصَرَ يَنْصُرُ", note: "Form I", parts: Self.masculinePlural),
                                size: .accessibility5).size.height
        let usual = try details(Self.word("تَنْصُرُ", verb: "نَصَرَ يَنْصُرُ", note: "Form I", parts: Self.masculinePlural)).size.height
        #expect(large > usual + 80)
    }

    /// The notes add to the details.
    @Test func theNotesAreDrawnUnderTheGrid() throws {
        let grid = Self.grid(3)
        let withNote = try details(AnswerSheetFacts(word: grid.word, pronounParts: [], source: .sample(), grid: grid.grid,
                                                    notes: ["As in لَنْ تَنْصُرَ — لَنْ makes it manṣūb."]))
        #expect(withNote.size.height > (try details(grid)).size.height + 10)
    }
}
