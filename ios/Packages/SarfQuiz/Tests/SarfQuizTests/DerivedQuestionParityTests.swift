// The three derived-noun questions about every verb of two standard plans, and where they give up, are the JS's (Fixtures/derived-questions.json).

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The derived-noun questions match the JS")
struct DerivedQuestionParityTests {
    /// derived-questions.json as `web-prototype/tools/dump-derived-questions.mjs`
    /// writes it. Used by: the tests below.
    private struct Dump: Decodable {
        let rootsHash: String
        let plans: [DumpedPlanVerbs]
        let widestPoolGiveUps: DumpedGiveUps
        let questions: [DumpedLine]
    }

    /// One plan and the verbs its pool draws from, in pool order. Used by: Dump.
    private struct DumpedPlanVerbs: Decodable {
        let name: String
        let plan: DumpedPlan
        let verbs: [DumpedVerb]
    }

    /// The widest derived-noun plan, and the verbs of its pool that some JS maker
    /// makes no question about, for one noun type or at all, in pool order.
    /// Used by: Dump.
    private struct DumpedGiveUps: Decodable {
        let plan: DumpedPlan
        let verbs: [DumpedVerb]
    }

    /// A root and one of its forms, under the JS's names. Used by: DumpedPlanVerbs, DumpedGiveUps, DumpedLine.
    private struct DumpedVerb: Decodable, Hashable {
        let root: String
        let formId: VerbForm
    }

    /// What the JS maker of one kind makes when it picks this noun type: nil when
    /// it makes none. A nil noun type is a verb the maker refuses before picking.
    /// Used by: Dump.
    private struct DumpedLine: Decodable {
        let root: String
        let formId: VerbForm
        let category: QuestionCategory
        let derivedKind: DerivedNounType?
        let question: DumpedQuestion?

        var verb: DumpedVerb { DumpedVerb(root: root, formId: formId) }
    }

    /// The JS question, with the wrong options found over its 200 draws. Used by: DumpedLine.
    private struct DumpedQuestion: Decodable {
        let identity: DumpedIdentity
        let prompt: DumpedPrompt
        let correct: [String]
        let wrongCount: Int
        let wrongInEveryDraw: [String]
        let wrongInAnyDraw: [String]
        let meaning: String?
        let explanation: String
    }

    /// The JS word spec. The chart fields are read only to check they are null.
    /// Used by: DumpedQuestion.
    private struct DumpedIdentity: Decodable {
        let rootKey: String
        let formId: VerbForm
        let verbType: VerbType
        let bab: Bab?
        let tense: String?
        let voice: String?
        let mood: String?
        let slot: String?
        let derivedKind: DerivedNounType
    }

    /// The JS prompt: `verb` and its pills for pick-the-derivative, `text` for the
    /// other two. Used by: DumpedQuestion.
    private struct DumpedPrompt: Decodable {
        let kind: String
        let ask: String
        let verb: String?
        let text: String?
        let gloss: String
        let chips: [DumpedChip]?
    }

    /// One pill on the pick-the-derivative card. Used by: DumpedPrompt.
    private struct DumpedChip: Decodable, Equatable {
        let en: String
        let ar: String
    }

    /// The one field read from golden-corpus.json. Used by: theDumpIsOfTheBundledLexicon.
    private struct CorpusHash: Decodable {
        let rootsHash: String
    }

    /// How many seeds each verb's maker is run with. A verb has at most three
    /// nouns, so each is asked about some 200 times, as the JS was.
    private static let seeds: Range<UInt64> = 0..<600

    private let dump: Dump
    private let samples: DerivedQuestionSamples

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "derived-questions.json"))
        samples = try DerivedQuestionSamples()
    }

    /// The dump was made from the lexicon this package reads. Checked first, so
    /// an edited lexicon fails here and not as a page of wrong questions.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        // ACCEPTED TRADE-OFF: SarfCore makes no hash public, so this reads its
        // bundle from beside this one, where SwiftPM writes every package's
        // resources. A move of SwiftPM's build folder fails here, loudly.
        let sarfCoreBundle = try #require(Bundle(url: Bundle.module.bundleURL
            .deletingLastPathComponent().appending(path: "SarfCore_SarfCore.bundle")),
            "SarfCore's resources are not beside this test bundle")
        let corpusURL = try #require(sarfCoreBundle.url(forResource: "golden-corpus", withExtension: "json"))
        let corpus = try JSONDecoder().decode(CorpusHash.self, from: try Data(contentsOf: corpusURL))
        #expect(dump.rootsHash == corpus.rootsHash,
                "stale: regenerate with node web-prototype/tools/dump-derived-questions.mjs")
    }

    /// The first-open plan and the widest standard plan, as derived-noun quizzes:
    /// each pool draws from the JS's verbs, in the same order.
    @Test func eachPlansPoolDrawsFromTheJSsVerbs() {
        #expect(dump.plans.map(\.name) == ["first open", "every tense, both voices, all moods"])
        for dumped in dump.plans {
            #expect(dumped.plan.quizType == .derived, Comment(rawValue: dumped.name))
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: samples.lexicon, conjugation: samples.conjugation)
            #expect(pool.candidates.map { DumpedVerb(root: $0.root.key, formId: $0.form) } == dumped.verbs,
                    Comment(rawValue: dumped.name))
        }
    }

    /// The give-ups are of the widest pool this package makes, every verb type in
    /// every form, and in its order.
    @Test func theGiveUpsAreOfTheWidestPool() throws {
        let pool = samples.widestPool
        #expect(dump.widestPoolGiveUps.plan.quizPlan == pool.plan)
        let poolVerbs = pool.candidates.map { DumpedVerb(root: $0.root.key, formId: $0.form) }
        let givenUp = Set(dump.widestPoolGiveUps.verbs)
        #expect(poolVerbs.filter(givenUp.contains) == dump.widestPoolGiveUps.verbs)
    }

    /// Every verb of the widest pool the JS never gives up on gets a question from
    /// each of the three makers, on every seed. Where the JS does give up, the
    /// give-up's lines are compared in everyQuestionIsTheJSs.
    @Test func aMakerGivesUpOnlyWhereTheJSDoes() {
        let pool = samples.widestPool
        let givenUp = Set(dump.widestPoolGiveUps.verbs)
        for verb in pool.candidates where !givenUp.contains(DumpedVerb(root: verb.root.key, formId: verb.form)) {
            for category in [QuestionCategory.derivedPick, .derivedKind, .derivedForm] {
                let made = samples.questions(about: verb, in: pool, seeds: 0..<4, asking: maker(of: category))
                #expect(made.allSatisfy { $0 != nil },
                        Comment(rawValue: "\(verb.root.key) \(verb.form.name) \(category): the JS always asks"))
            }
        }
    }

    /// The dump has a line for every verb of the two plans and of the give-ups,
    /// every kind, and every noun type the verb has here, or one line with none
    /// for a verb the JS refuses outright.
    @Test func everyVerbKindAndNounTypeHasALine() throws {
        let pool = samples.widestPool
        var verbs: [DumpedVerb] = []
        for verb in dump.plans.flatMap(\.verbs) + dump.widestPoolGiveUps.verbs where !verbs.contains(verb) {
            verbs.append(verb)
        }
        for verb in verbs {
            let candidate = try samples.verb(verb.root, verb.formId, in: pool)
            let nounTypes = pool.conjugation.derivedNouns(of: candidate).map(\.derivedNounType)
            for category in [QuestionCategory.derivedPick, .derivedKind, .derivedForm] {
                let lines = dump.questions.filter { $0.verb == verb && $0.category == category }
                let label = Comment(rawValue: "\(verb.root) \(verb.formId.name) \(category)")
                if lines.map(\.derivedKind) == [nil] { continue }
                #expect(lines.map(\.derivedKind) == nounTypes, label)
            }
        }
    }

    /// For every line: each question the Swift maker makes about that noun type is
    /// the JS's, its word spec, card, right answer, readings and explanation; its
    /// wrong options are among the JS's, include every one the JS always offers,
    /// and are as many. Over 600 seeds, the Swift maker offers every wrong option
    /// the JS did, asks about every noun type the JS can, and none it can't.
    @Test func everyQuestionIsTheJSs() throws {
        let pool = samples.widestPool
        let lines = Dictionary(grouping: dump.questions) { "\($0.root) \($0.formId.rawValue) \($0.category)" }
        for (key, verbLines) in lines {
            let first = try #require(verbLines.first)
            let verb = try samples.verb(first.root, first.formId, in: pool)
            let made = samples.questions(about: verb, in: pool, seeds: Self.seeds, asking: maker(of: first.category))
            if verbLines.map(\.derivedKind) == [nil] {
                #expect(made.allSatisfy { $0 == nil }, Comment(rawValue: "\(key): the JS refuses this verb"))
                continue
            }
            var wrongOffered: [DerivedNounType: Set<String>] = [:]
            for question in made.compactMap({ $0 }) {
                let nounType = try #require(question.wordSpec.derivedNounType)
                let label = Comment(rawValue: "\(key) \(nounType)")
                let line = try #require(verbLines.first { $0.derivedKind == nounType }, label)
                let js = try #require(line.question, Comment(rawValue: "\(label.rawValue): the JS makes none"))
                try expectSameQuestion(question, as: js, label: label)
                let wrong = try wrongValueKeys(of: question)
                wrongOffered[nounType, default: []].formUnion(wrong)
            }
            for line in verbLines {
                let nounType = try #require(line.derivedKind)
                let label = Comment(rawValue: "\(key) \(nounType)")
                if let js = line.question {
                    #expect(wrongOffered[nounType] == Set(js.wrongInAnyDraw), label)
                } else {
                    #expect(wrongOffered[nounType] == nil, Comment(rawValue: "\(label.rawValue): the JS makes none"))
                }
            }
        }
    }

    /// The Swift maker of a kind of question. Used by: everyQuestionIsTheJSs, aMakerGivesUpOnlyWhereTheJSDoes.
    private func maker(of category: QuestionCategory)
        -> (RootInForm, WordPool, inout SeededRandomSource) -> Question? {
        switch category {
        case .derivedPick: return derivedPickQuestion(about:in:using:)
        case .derivedKind: return derivedKindQuestion(about:in:using:)
        case .derivedForm: return derivedFormQuestion(about:in:using:)
        case .parse, .produce, .fromMeaning: preconditionFailure("the dump holds derived-noun questions only")
        }
    }

    /// An option's key as the JS writes its value key: the word, the noun type's
    /// id or the form's id. Used by: the checks below.
    private func valueKey(of key: OptionKey) -> String? {
        switch key {
        case .word(let word):                       return word
        case .derivedNounType(let derivedNounType): return derivedNounType.rawValue
        case .form(let form):                       return form.rawValue
        case .tense, .irabState, .voice, .pronounSlot: return nil
        }
    }

    /// The value keys of a question's wrong options. Used by: everyQuestionIsTheJSs, expectSameQuestion.
    private func wrongValueKeys(of question: Question) throws -> Set<String> {
        let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
        return Set(try options.filter { !$0.isCorrect }.map { try #require(valueKey(of: $0.key)) })
    }

    /// One Swift question against the JS's for the same verb, kind and noun type.
    ///
    /// Used by: everyQuestionIsTheJSs.
    private func expectSameQuestion(_ question: Question, as js: DumpedQuestion, label: Comment) throws {
        let spec = question.wordSpec
        #expect(spec.rootKey == js.identity.rootKey && spec.form == js.identity.formId, label)
        #expect(spec.verbType == js.identity.verbType && spec.bab == js.identity.bab, label)
        #expect(spec.derivedNounType == js.identity.derivedKind && spec.slot == nil && spec.shape == nil, label)
        #expect([js.identity.tense, js.identity.voice, js.identity.mood, js.identity.slot] == [nil, nil, nil, nil],
                label)

        #expect(question.ask == js.prompt.ask, label)
        switch question.prompt {
        case .derivedRequest(let verb, let gloss):
            #expect(js.prompt.kind == "derivedRequest" && verb == js.prompt.verb && gloss == js.prompt.gloss, label)
            // The card's pills are read off the word spec: its form and its noun type.
            let nounType = try #require(spec.derivedNounType, label)
            #expect(js.prompt.chips == [
                DumpedChip(en: spec.form.name, ar: ""),
                DumpedChip(en: "\(nounType.translation) (\(nounType.term.english))", ar: nounType.term.arabic),
            ], label)
        case .derivedWord(let text, let gloss):
            #expect(js.prompt.kind == "derivedWord" && text == js.prompt.text && gloss == js.prompt.gloss, label)
        case .word, .spec, .meaning:
            Issue.record("a derived-noun question shows \(question.prompt), \(label.rawValue)")
        }

        let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question), label)
        // As sets: a noun spelt as both participles has two right options.
        #expect(Set(options.filter(\.isCorrect).map { valueKey(of: $0.key) }) == Set(js.correct), label)
        let wrong = try wrongValueKeys(of: question)
        #expect(wrong.count == js.wrongCount, label)
        #expect(wrong.isSuperset(of: js.wrongInEveryDraw) && wrong.isSubset(of: js.wrongInAnyDraw), label)

        // The JS says "no reading" with null or an empty string; Swift with no readings.
        let jsReadings = js.meaning.map { $0.isEmpty ? [] : [$0] } ?? []
        #expect(question.feedback.readings == jsReadings, label)
        #expect(question.feedback.explanation == js.explanation, label)
    }
}
