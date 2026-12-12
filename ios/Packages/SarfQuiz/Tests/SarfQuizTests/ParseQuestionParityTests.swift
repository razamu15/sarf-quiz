// The parse card Swift makes for each word the JS drew (Fixtures/parse-questions.json) is the JS's card.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Parse cards match the JS")
struct ParseQuestionParityTests {
    /// parse-questions.json as `web-prototype/tools/dump-parse-questions.mjs`
    /// writes it. Used by: the tests below.
    private struct Dump: Decodable {
        let rootsHash: String
        let plans: [PlanBlock]
    }

    /// One plan, its live rows and its sample of cards. Used by: Dump.
    private struct PlanBlock: Decodable {
        let name: String
        let plan: DumpedPlan
        let live: [ParseAxis]
        let questions: [Card]
    }

    /// One card as the JS built it, under the JS's own names. Used by: PlanBlock.
    private struct Card: Decodable {
        let word: Word
        let text: String
        let gloss: String
        let rows: [Row]
        /// The drawn cell's English, nil when it has none.
        let meaning: String?
        let explanation: String
    }

    /// The word drawn, by its keys. Used by: Card.
    private struct Word: Decodable {
        let rootKey: String
        let form: VerbForm
        let tense: Tense
        let voice: Voice
        let mood: Mood?
        let slot: PronounSlot
    }

    /// One row as offered: its options' values in the order shown, and the right ones. Used by: Card.
    private struct Row: Decodable {
        let axis: ParseAxis
        let select: SelectionRule
        let options: [String]
        let correct: [String]
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "parse-questions.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// A JS value as the option key its row holds, or nil if it names nothing.
    /// Used by: the card test below.
    private static func optionKey(_ value: String, on axis: ParseAxis) -> OptionKey? {
        switch axis {
        case .form:  return VerbForm(rawValue: value).map(OptionKey.form)
        case .tense: return Tense(rawValue: value).map(OptionKey.tense)
        case .mood:  return IrabState(rawValue: value).map(OptionKey.irabState)
        case .voice: return Voice(rawValue: value).map(OptionKey.voice)
        case .doer:  return PronounSlot(rawValue: value).map(OptionKey.pronounSlot)
        case .gender: return GrammaticalGender(rawValue: value).map(OptionKey.grammaticalGender)
        case .person: return GrammaticalPerson(rawValue: value).map(OptionKey.grammaticalPerson)
        case .number: return GrammaticalNumber(rawValue: value).map(OptionKey.grammaticalNumber)
        }
    }

    // CHOICE: the two words the glossary settled differently from the JS are
    // mapped here, beside the comparison: the voice is مَعْرُوف, not مَعْلُوم,
    // and the doer's row is "Who the doer can be", not "Who the doer is".
    // ACCEPTED TRADE-OFF, the JS's two notes: the JS's card says "Form II (tafʿīl) takes
    // no bāb." on a mazīd word, and ends "One written form, several readings: …" on a
    // word with more than one reading. This package's card says neither, so both are
    // taken out of the JS's explanation before the two are compared.
    /// The JS's explanation in the glossary's words, without its no-bāb sentence and
    /// its several-readings sentence. Used by: the card test below.
    private static func inTheGlossarysWords(_ explanation: String) -> String {
        let mazidForms: [VerbForm] = [.ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x]
        var words = mazidForms.reduce(explanation) { explanation, form in
            explanation.replacingOccurrences(of: " \(form.fullName.english) takes no bāb.", with: "")
        }
        // The several-readings sentence is the explanation's last.
        if let severalReadings = words.range(of: " One written form, several readings:") {
            words.removeSubrange(severalReadings.lowerBound...)
        }
        return words.replacingOccurrences(of: "مَعْلُوم", with: "مَعْرُوف")
    }

    /// The dump was made from the lexicon this package reads. Checked first, so
    /// an edited lexicon fails here and not as hundreds of wrong cards.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        #expect(dump.rootsHash == (try BundledCorpus.rootsHash()),
                "stale: regenerate with node web-prototype/tools/dump-parse-questions.mjs")
    }

    /// The dump holds the first-open plan, the widest standard plan, the amr
    /// alone, the present in Forms I and IV, the past and the command in Form
    /// VI, and Form IV's past and present, 200 cards each. Between them they
    /// reach every row, every tense, and every row's collapse, and a mabnī present
    /// drawn from a chart that isn't marfūʿ, on a card asking its iʿrāb, whose
    /// reading leads in rafʿ. The voice collapses on a sound verb only where
    /// another tense names the other voice, as أُكْتِبَ's does, so يُرَادُّ in the
    /// maker's tests is the check of a voice collapse within one tense.
    @Test func theDumpReachesEveryRowEveryTenseAndEveryCollapse() {
        #expect(dump.plans.map(\.name)
            == ["first open", "every tense, both voices, all moods", "amr only", "forms I and IV, the present",
                "form VI, the past and the command", "form IV, the past and the present"])
        #expect(dump.plans.allSatisfy { $0.questions.count == 200 })
        let questions = dump.plans.flatMap(\.questions)
        #expect(Set(questions.map(\.word.tense)) == Set(Tense.allCases))
        let rows = questions.flatMap(\.rows)
        #expect(Set(rows.map(\.axis)) == Set(ParseAxisRule.all.map(\.axis)))
        #expect(Set(rows.filter { $0.correct.count > 1 }.map(\.axis)) == Set(ParseAxisRule.all.map(\.axis)))
        // أُكْتِبَ's Iʿrāb row names its past reading's mabnī beside its present's manṣūb.
        #expect(rows.contains { $0.axis == .mood && $0.correct == ["nasb", "mabni"] })
        #expect(rows.contains { $0.axis == .mood && $0.correct == ["mabni"] })
        #expect(questions.contains { card in
            card.word.tense == .mudari && card.word.mood != .raf
                && card.rows.contains { $0.axis == .mood && $0.correct == ["mabni"] }
        })
    }

    /// Relevance asks the rows the JS asks, in the same order.
    @Test func theLiveRowsAreTheJSs() throws {
        for block in dump.plans {
            let pool = WordPool(plan: block.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
                Issue.record("\(block.name): a parse plan's relevance is a parse card's")
                continue
            }
            #expect(live.map(\.axis) == block.live, "\(block.name)")
        }
    }

    // ACCEPTED TRADE-OFF, a defective present's readings in another mood's chart: the JS
    // reads only the drawn mood's chart, so تَرْمِينَ drawn as manṣūb أَنْتُنَّ is mabnī alone
    // there, and marfūʿ أَنْتِ too here. Only defective verbs have such words, and the dump
    // asks of none, so its cards are compared whole.
    /// No plan of the dump holds a defective verb, the one kind whose cards differ
    /// from the JS's on purpose. A plan that adds one needs that difference set apart.
    @Test func noCardIsOfAVerbWhoseReadingsDifferFromTheJSs() {
        for block in dump.plans {
            #expect(block.plan.quizPlan.verbTypes.isDisjoint(with: [.naqisWaw, .naqisYa]), "\(block.name)")
        }
    }

    /// Each word the JS drew gets the JS's card: the same prompt, the same rows
    /// with the same right chips, the drawn cell's reading first and the JS's
    /// explanation. The doer row's wrong slots are sampled, so only how many
    /// there are is compared; the other rows' chips are compared in the order
    /// shown, case order in both.
    @Test func everyDrawnWordGetsTheJSsCard() throws {
        var differ: [String] = []
        for block in dump.plans {
            let pool = WordPool(plan: block.plan.quizPlan, lexicon: lexicon, conjugation: conjugation)
            guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: []) else {
                Issue.record("\(block.name): a parse plan's relevance is a parse card's")
                continue
            }
            var random = SeededRandomSource(seed: 0)
            for card in block.questions {
                let word = card.word
                let root = try #require(lexicon.root(forKey: word.rootKey), "\(word.rootKey)")
                let shape = try #require(ChartShape(tense: word.tense, voice: word.voice, mood: word.mood))
                let spec = ConjugationSpec(root: root, form: word.form, shape: shape)
                let drawn = DrawnWord(conjugationSpec: spec, slot: word.slot, word: card.text)
                let label = "\(block.name) · \(card.text)"
                let swiftWord = conjugation.conjugate(spec, slot: word.slot)
                guard swiftWord == card.text else {
                    differ.append("\(label): Swift writes \(String(describing: swiftWord))")
                    continue
                }
                let question = parseQuestion(asking: live, about: drawn, in: pool, using: &random)
                guard case .parse(let rows) = question.response else {
                    differ.append("\(label): not a parse response")
                    continue
                }
                if question.prompt != .word(text: card.text, gloss: card.gloss) { differ.append("\(label): prompt") }
                if question.wordSpec != drawn.wordSpec { differ.append("\(label): word spec") }
                if rows.map(\.axis) != card.rows.map(\.axis) {
                    differ.append("\(label): rows \(rows.map(\.axis)) against \(card.rows.map(\.axis))")
                    continue
                }
                for (row, jsRow) in zip(rows, card.rows) {
                    let jsOptions = try jsRow.options.map { try #require(Self.optionKey($0, on: jsRow.axis), "\($0)") }
                    let jsCorrect = try jsRow.correct.map { try #require(Self.optionKey($0, on: jsRow.axis), "\($0)") }
                    if row.selectionRule != jsRow.select { differ.append("\(label): \(row.axis) select") }
                    if Set(row.correctKeys) != Set(jsCorrect) { differ.append("\(label): \(row.axis) right chips") }
                    switch row.axis {
                    // CHOICE: the doer row is compared by its right chips and its count;
                    // its wrong slots are a random sample in both, so they can't match.
                    case .doer:
                        if row.options.count != jsOptions.count { differ.append("\(label): doer chip count") }
                    case .form, .tense, .mood, .voice, .gender, .person, .number:
                        if row.options.map(\.key) != jsOptions { differ.append("\(label): \(row.axis) chips") }
                    }
                }
                if question.feedback.readings.first != card.meaning { differ.append("\(label): reading") }
                let sentence = question.feedback.sentence(for: question.category)
                if sentence != Self.inTheGlossarysWords(card.explanation) {
                    differ.append("\(label): explanation\n  Swift \(sentence)"
                                  + "\n  JS    \(card.explanation)")
                }
            }
        }
        let cards = dump.plans.map(\.questions.count).reduce(0, +)
        #expect(differ.isEmpty, "\(differ.count) differences over \(cards) cards, first \(differ.prefix(3))")
    }
}
