// The tip table and the tips it picks (Fixtures/tips.json) are the JS's, row for row and answer for answer.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Tips match the JS")
struct TipParityTests {
    /// tips.json as `web-prototype/tools/dump-tips.mjs` writes it.
    private struct Dump: Decodable {
        let tips: [TipRow]
        let judgements: [Judgement]
        let sheets: [Sheet]
    }

    /// One row of the JS table.
    private struct TipRow: Decodable {
        let id: String
        let category: JudgementCategory
        let en: String
        let ar: String?
    }

    /// The word a question drew, by its keys. Nil where a fact does not apply.
    private struct Word: Decodable {
        let rootKey: String
        let form: VerbForm
        let tense: Tense?
        let voice: Voice?
        let mood: Mood?
        let slot: PronounSlot?
        let derivedNounType: DerivedNounType?
    }

    /// One wrong verdict and the tips the JS gives it: keys picked against keys
    /// wanted, or a typed word against the accepted one. A parse row's also has
    /// its card's Tense row's right chips, nil where the card asks no tense.
    private struct Judgement: Decodable {
        let category: JudgementCategory
        let word: Word
        let picked: [String]?
        let wanted: [String]?
        let tenseRowWanted: [String]?
        let typed: String?
        let acceptedWord: String?
        let divergeAt: Int?
        let tips: [String]
    }

    /// One parse card wrong on more than one row, and the two tips its sheet shows.
    private struct Sheet: Decodable {
        let word: Word
        let rows: [SheetRow]
        let shown: [String]
    }

    /// One row of a parse card as it was answered.
    private struct SheetRow: Decodable {
        let axis: ParseAxis
        let wanted: [String]
        let picked: [String]
        let isCorrect: Bool
    }

    private let dump: Dump
    private let lexicon: LexiconService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "tips.json"))
        lexicon = try LexiconService.load()
    }

    // MARK: The table

    /// Every row is the JS's: the same tips, in the same order, in the same
    /// categories, with the same sentence and example letter for letter. A stale
    /// dump fails here: regenerate it with `node tools/dump-tips.mjs`.
    @Test func theTableIsTheJSTableRowForRow() {
        #expect(TriggeredTip.all.map(\.tip.id) == dump.tips.map(\.id))
        for (triggered, row) in zip(TriggeredTip.all, dump.tips) {
            #expect(triggered.category == row.category, "\(triggered.tip.id)")
            #expect(triggered.tip.english == row.en, "\(triggered.tip.id)")
            #expect(triggered.tip.arabicExample == row.ar, "\(triggered.tip.id)")
        }
    }

    // MARK: Each wrong verdict

    /// Each wrong verdict gets the JS's tips, all of them and in its order, and
    /// the sheet shows the first two.
    @Test func everyWrongVerdictGetsTheJSTips() throws {
        var differ: [String] = []
        for judgement in dump.judgements {
            let answer = try wrongAnswer(judgement)
            let confusions = Confusion.all(in: answer)
            try #require(confusions.count == 1, "\(judgement.category) \(judgement.word.rootKey)")
            let tips = Tip.fitting(confusions[0], in: answer.question).map(\.id)
            let shown = Tip.shown(for: answer).map(\.id)
            if tips != judgement.tips || shown != Array(judgement.tips.prefix(2)) {
                differ.append("\(judgement.category) \(judgement.word.rootKey): Swift \(tips), JS \(judgement.tips)")
            }
        }
        #expect(differ.isEmpty, "\(differ.count) of \(dump.judgements.count) differ, first \(differ.prefix(3))")
    }

    /// A card wrong on several rows shows the JS's two: each row's tips in card
    /// order, the first two.
    @Test func everyCardWrongOnSeveralRowsShowsTheJSTwo() throws {
        var differ: [String] = []
        for sheet in dump.sheets {
            let shown = Tip.shown(for: try parseAnswer(sheet)).map(\.id)
            if shown != sheet.shown { differ.append("\(sheet.word.rootKey): Swift \(shown), JS \(sheet.shown)") }
        }
        #expect(differ.isEmpty, "\(differ.count) of \(dump.sheets.count) differ, first \(differ.prefix(3))")
    }

    /// The same questions answered right get no tip, ever.
    @Test func noTipFollowsTheRightAnswerToAnyOfTheseQuestions() throws {
        var followed: [String] = []
        for judgement in dump.judgements {
            let answer = try rightAnswer(judgement)
            if !Tip.shown(for: answer).isEmpty { followed.append("\(judgement.category) \(judgement.word.rootKey)") }
        }
        #expect(followed.isEmpty, "\(followed.count) right answers got a tip, first \(followed.prefix(3))")
    }

    // MARK: What the dump reaches

    /// The dump is a real stream, wide enough that every category's tips fire on
    /// a real wrong answer.
    @Test func everyCategoryFiresATipInTheDump() {
        #expect(dump.judgements.count > 500)
        #expect(dump.sheets.count > 50)
        let fired = Set(dump.judgements.filter { !$0.tips.isEmpty }.map(\.category))
        // Gender, Person and Number have no tips, and the JS asks the doer by pronoun.
        #expect(fired == Set(JudgementCategory.allCases).subtracting([.gender, .person, .number]))
    }

    /// Every tip fires somewhere in the dump, and every tip that is not shown on
    /// every miss of its category is silent somewhere too. So each row's trigger
    /// is tested both ways.
    @Test func everyTipFiresAndIsSilentSomewhere() {
        for row in TriggeredTip.all {
            let ofItsCategory = dump.judgements.filter { $0.category == row.category }
            #expect(ofItsCategory.contains { $0.tips.contains(row.tip.id) }, "\(row.tip.id) never fires")
            if row.trigger != .always {
                #expect(ofItsCategory.contains { !$0.tips.contains(row.tip.id) }, "\(row.tip.id) never silent")
            }
        }
    }

    // MARK: Rebuilding the answers

    // The tips read no prompt and no feedback, so a rebuilt question fills them
    // with this.
    private static let notReadByTips = "not read by the tips"

    /// A wrong answer whose one wrong verdict is the dumped one: a parse card of
    /// that row, after its Tense row where it has one, or the whole choice or
    /// typed question.
    ///
    /// Used by: everyWrongVerdictGetsTheJSTips().
    private func wrongAnswer(_ judgement: Judgement) throws -> Answer {
        let given = judgement.category == .produce ? [try #require(judgement.typed)] : try #require(judgement.picked)
        return try answer(judgement, given: given, divergeAt: judgement.divergeAt, isCorrect: false)
    }

    /// The same question, answered with exactly what was wanted.
    ///
    /// Used by: noTipFollowsTheRightAnswerToAnyOfTheseQuestions().
    private func rightAnswer(_ judgement: Judgement) throws -> Answer {
        let given = judgement.category == .produce
            ? [try #require(judgement.acceptedWord)] : try #require(judgement.wanted)
        return try answer(judgement, given: given, divergeAt: nil, isCorrect: true)
    }

    /// The dumped judgement's question, answered with `given`: the keys picked,
    /// or the one word typed.
    ///
    /// Used by: wrongAnswer(_:), rightAnswer(_:).
    private func answer(_ judgement: Judgement, given: [String], divergeAt: Int?, isCorrect: Bool) throws -> Answer {
        let category = judgement.category
        let wordSpec = try self.wordSpec(judgement.word, derivedNoun: Self.isDerivedNoun(category))
        if category == .produce {
            let question = Question(
                category: .produce, wordSpec: wordSpec, prompt: .spec(gloss: Self.notReadByTips),
                response: .typed(acceptedWord: try #require(judgement.acceptedWord)), feedback: Self.feedback)
            return Self.answer(question, .typed(text: try #require(given.first), divergeAt: divergeAt), isCorrect)
        }
        let wanted = try Self.keys(try #require(judgement.wanted), as: category)
        let picked = try Self.keys(given, as: category)
        if let axis = Self.axis(of: category) {
            var rows = [try Self.row(axis, wanted: wanted, picked: picked)]
            // The card's Tense row, unjudged, which says whether another tense spells the word.
            if let tenseRowWanted = judgement.tenseRowWanted, axis != .tense {
                rows.insert(try Self.row(.tense, wanted: try Self.keys(tenseRowWanted, as: .tense), picked: []), at: 0)
            }
            let question = Question(
                category: .parse, wordSpec: wordSpec, prompt: .word(text: Self.notReadByTips, gloss: Self.notReadByTips),
                response: .parse(rows: rows), feedback: Self.feedback)
            return Self.answer(question, .parse(rows: [AxisJudgement(axis: axis, picked: picked, isCorrect: isCorrect)]),
                               isCorrect)
        }
        let questionCategory = try #require(QuestionCategory(rawValue: category.rawValue))
        let question = Question(
            category: questionCategory, wordSpec: wordSpec, prompt: Self.prompt(of: questionCategory),
            response: .choice(selectionRule: wanted.count > 1 ? .many : .one,
                              options: Self.options(wanted: wanted, picked: picked)),
            feedback: Self.feedback)
        return Self.answer(question, .choice(picked: picked), isCorrect)
    }

    /// A dumped parse card, every row as it was answered.
    ///
    /// Used by: everyCardWrongOnSeveralRowsShowsTheJSTwo().
    private func parseAnswer(_ sheet: Sheet) throws -> Answer {
        var rows: [AxisRow] = []
        var judgements: [AxisJudgement] = []
        for row in sheet.rows {
            let category = JudgementCategory(row.axis)
            let wanted = try Self.keys(row.wanted, as: category)
            let picked = try Self.keys(row.picked, as: category)
            rows.append(try Self.row(row.axis, wanted: wanted, picked: picked))
            judgements.append(AxisJudgement(axis: row.axis, picked: picked, isCorrect: row.isCorrect))
        }
        let question = Question(
            category: .parse, wordSpec: try wordSpec(sheet.word, derivedNoun: false),
            prompt: .word(text: Self.notReadByTips, gloss: Self.notReadByTips),
            response: .parse(rows: rows), feedback: Self.feedback)
        return Self.answer(question, .parse(rows: judgements), judgements.allSatisfy(\.isCorrect))
    }

    private static let feedback = Feedback(readings: [], word: notReadByTips, citation: notReadByTips, facts: [], notes: [])

    /// Used by: the rebuilds above.
    private static func answer(_ question: Question, _ given: GivenAnswer, _ isCorrect: Bool) -> Answer {
        Answer(question: question, given: given, isCorrect: isCorrect, answeredAt: Date(timeIntervalSince1970: 0))
    }

    /// The word, from the lexicon: a derived noun for a derived-noun question,
    /// otherwise a chart cell.
    ///
    /// Used by: the rebuilds above.
    private func wordSpec(_ word: Word, derivedNoun: Bool) throws -> WordSpec {
        let root = try #require(lexicon.root(forKey: word.rootKey), "\(word.rootKey) is not in the lexicon")
        if derivedNoun {
            return WordSpec(root: root, form: word.form,
                            position: .derivedNoun(type: try #require(word.derivedNounType)))
        }
        let tense = try #require(word.tense)
        let voice = try #require(word.voice)
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: word.mood))
        return WordSpec(root: root, form: word.form, position: .chartCell(shape: shape, slot: try #require(word.slot)))
    }

    /// Used by: answer(_:given:divergeAt:isCorrect:).
    private static func isDerivedNoun(_ category: JudgementCategory) -> Bool {
        [.derivedPick, .derivedKind, .derivedForm].contains(category)
    }

    /// The parse row a category is, or nil for a kind of question.
    ///
    /// Used by: answer(_:given:divergeAt:isCorrect:).
    private static func axis(of category: JudgementCategory) -> ParseAxis? {
        ParseAxis.allCases.first { JudgementCategory($0) == category }
    }

    /// The prompt kind each choice question shows.
    ///
    /// Used by: answer(_:given:divergeAt:isCorrect:).
    private static func prompt(of category: QuestionCategory) -> Prompt {
        switch category {
        case .derivedPick:              return .derivedRequest(verb: notReadByTips, gloss: notReadByTips)
        case .derivedKind, .derivedForm: return .derivedWord(text: notReadByTips, gloss: notReadByTips)
        case .fromMeaning:              return .meaning(reading: notReadByTips)
        case .parse, .produce:          preconditionFailure("\(category) is not a choice question")
        }
    }

    /// A parse row offering the wanted chips and the wrong ones picked, with the
    /// row's own selection rule.
    ///
    /// Used by: the rebuilds above.
    private static func row(_ axis: ParseAxis, wanted: [OptionKey], picked: [OptionKey]) throws -> AxisRow {
        let rule = try #require(ParseAxisRule.all.first { $0.axis == axis }).selectionRule
        return AxisRow(axis: axis, selectionRule: rule, options: options(wanted: wanted, picked: picked))
    }

    /// The wanted options, then the wrong ones picked. The tips read no other
    /// option, and no option's word spec.
    ///
    /// Used by: row(_:wanted:picked:), answer(_:given:divergeAt:isCorrect:).
    private static func options(wanted: [OptionKey], picked: [OptionKey]) -> [AnswerOption] {
        let right = wanted.map { AnswerOption(key: $0, wordSpec: nil, isCorrect: true, governingParticle: nil) }
        let wrong = picked.filter { !wanted.contains($0) }
            .map { AnswerOption(key: $0, wordSpec: nil, isCorrect: false, governingParticle: nil) }
        return right + wrong
    }

    /// The JS's value keys, as the option keys this category's verdicts hold.
    ///
    /// Used by: the rebuilds above.
    private static func keys(_ valueKeys: [String], as category: JudgementCategory) throws -> [OptionKey] {
        try valueKeys.map { valueKey in
            switch category {
            case .form, .derivedForm:       return .form(try #require(VerbForm(rawValue: valueKey), "\(valueKey)"))
            case .tense:                    return .tense(try #require(Tense(rawValue: valueKey), "\(valueKey)"))
            case .mood:                     return .irabState(try #require(IrabState(rawValue: valueKey), "\(valueKey)"))
            case .voice:                    return .voice(try #require(Voice(rawValue: valueKey), "\(valueKey)"))
            case .doer:                     return .pronounSlot(try #require(PronounSlot(rawValue: valueKey), "\(valueKey)"))
            case .gender:
                return .grammaticalGender(try #require(GrammaticalGender(rawValue: valueKey), "\(valueKey)"))
            case .person:
                return .grammaticalPerson(try #require(GrammaticalPerson(rawValue: valueKey), "\(valueKey)"))
            case .number:
                return .grammaticalNumber(try #require(GrammaticalNumber(rawValue: valueKey), "\(valueKey)"))
            case .derivedKind:
                return .derivedNounType(try #require(DerivedNounType(rawValue: valueKey), "\(valueKey)"))
            case .derivedPick, .fromMeaning: return .word(valueKey)
            case .produce:                  preconditionFailure("a typed answer has no keys")
            }
        }
    }
}
