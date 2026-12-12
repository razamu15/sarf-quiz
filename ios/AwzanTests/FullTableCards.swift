// Questions about a word of any verb, its rows' right chips given by hand, for the tests of the Full table's chart and note.

import Foundation
import SarfCore
@testable import SarfQuiz
import Testing
@testable import Awzan

/// Cards whose right chips a test names itself, over the bundled lexicon's real words.
///
///     card("سمو", .iii, .raf, .p3fs, irab: [.raf, .nasb, .jazm], doer: [.p3fs, .p2ms, .p2fs])
///         تُسَامِي, Iʿrāb and Pronoun asked, three right chips each
///
/// Used by: FullTableChartTests, FullTableNoteTests, ResultsMissTests, HistoryQuestionModelTests.
@MainActor
enum FullTableCards {
    static let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

    /// The right chips of the rows that ask who the doer is.
    enum DoerRows {
        case pronoun(Set<PronounSlot>)
        case genderPersonNumber(Set<GrammaticalGender>, Set<GrammaticalPerson>, Set<GrammaticalNumber>)
    }

    /// A present on a parse card with a Pronoun row. A nil `irab` is a card with no Iʿrāb row.
    static func card(_ rootKey: String, _ form: VerbForm, _ mood: Mood, _ slot: PronounSlot, voice: Voice = .malum,
                     irab: Set<IrabState>?, doer: Set<PronounSlot>) throws -> Question {
        let shape = try #require(ChartShape(tense: .mudari, voice: voice, mood: mood))
        return try card(rootKey, form, shape, slot, irab: irab, doerRows: .pronoun(doer))
    }

    /// Any conjugated word on a parse card: an Iʿrāb row unless `irab` is nil, then the doer's rows.
    static func card(_ rootKey: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot,
                     irab: Set<IrabState>?, doerRows: DoerRows) throws -> Question {
        var rows: [AxisRow] = []
        if let irab {
            rows.append(row(.mood, IrabState.allCases.map { (.irabState($0), irab.contains($0)) }))
        }
        switch doerRows {
        case .pronoun(let slots):
            rows.append(row(.doer, PronounSlot.allCases.map { (.pronounSlot($0), slots.contains($0)) }))
        case .genderPersonNumber(let genders, let persons, let numbers):
            rows.append(row(.gender, GrammaticalGender.allCases.map { (.grammaticalGender($0), genders.contains($0)) }))
            rows.append(row(.person, GrammaticalPerson.allCases.map { (.grammaticalPerson($0), persons.contains($0)) }))
            rows.append(row(.number, GrammaticalNumber.allCases.map { (.grammaticalNumber($0), numbers.contains($0)) }))
        }
        return try question(rootKey, form, shape, slot, category: .parse) { _ in .parse(rows: rows) }
    }

    /// The same word to write, which has no rows.
    static func write(_ rootKey: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) throws -> Question {
        try question(rootKey, form, shape, slot, category: .produce) { .typed(acceptedWord: $0) }
    }

    /// The peek the question's Full table opens.
    static func peek(_ question: Question) throws -> QuizPeekModel {
        let (lexicon, conjugation) = try bundled.get()
        let chart = try #require(QuizModel.fullTableChart(of: question))
        return QuizPeekModel(chart: chart, lexicon: lexicon, conjugation: conjugation)
    }

    private static func row(_ axis: ParseAxis, _ chips: [(OptionKey, Bool)]) -> AxisRow {
        AxisRow(axis: axis, selectionRule: .many, options: chips.map {
            AnswerOption(key: $0.0, wordSpec: nil, isCorrect: $0.1, governingParticle: nil)
        })
    }

    private static func question(_ rootKey: String, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot,
                                 category: QuestionCategory, response: (String) -> Response) throws -> Question {
        let (lexicon, conjugation) = try bundled.get()
        let root = try #require(lexicon.root(forKey: rootKey))
        let word = try #require(conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot))
        let citation = try #require(conjugation.citation(root, form: form))
        return Question(
            category: category,
            wordSpec: WordSpec(root: root, form: form, position: .chartCell(shape: shape, slot: slot)),
            prompt: category == .parse ? .word(text: word, gloss: "a gloss") : .spec(gloss: "a gloss"),
            response: response(word),
            feedback: Feedback(readings: [], word: word, citation: citation, facts: [], notes: []))
    }
}
