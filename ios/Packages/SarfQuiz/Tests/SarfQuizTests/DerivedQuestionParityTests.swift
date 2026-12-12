// The three derived-noun questions about every verb of two standard plans, and where they give up, are the JS's (Fixtures/derived-questions.json), handed the JS's random numbers.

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
        let entries: [DumpedEntryDraw]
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

    /// One draw of a kind's entry from a plan's pool: the numbers it used, and
    /// the question it made with its options, nil when it made none. Used by: Dump.
    private struct DumpedEntryDraw: Decodable {
        let plan: String
        let category: QuestionCategory
        let random: [UInt32]
        let question: DumpedQuestion?
        let options: [String]?
    }

    /// What the JS maker of one kind makes when it picks this noun type, nil when
    /// it makes none, and its draws. A nil noun type is a verb the maker refuses
    /// before picking. Used by: Dump.
    private struct DumpedLine: Decodable {
        let root: String
        let formId: VerbForm
        let category: QuestionCategory
        let derivedKind: DerivedNounType?
        let question: DumpedQuestion?
        let draws: [DumpedDraw]

        var verb: DumpedVerb { DumpedVerb(root: root, formId: formId) }
    }

    /// One draw of a line: the numbers the maker used, and the options it
    /// offered in its shuffled order, nil when it made none. Used by: DumpedLine.
    private struct DumpedDraw: Decodable {
        let random: [UInt32]
        let options: [String]?
    }

    /// What a JS question says that no draw changes. Used by: DumpedLine, DumpedEntryDraw.
    private struct DumpedQuestion: Decodable {
        let identity: DumpedIdentity
        let prompt: DumpedPrompt
        let correct: [String]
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

    private let dump: Dump
    private let samples: DerivedQuestionSamples

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "derived-questions.json"))
        samples = try DerivedQuestionSamples(conjugation: .withTheWebPrototypesNouns())
    }

    /// The dump was made from the lexicon this package reads. Checked first, so
    /// an edited lexicon fails here and not as a page of wrong questions.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        #expect(dump.rootsHash == (try BundledCorpus.rootsHash()),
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
    /// every form, and in its order, but for the verbs with no nouns.
    @Test func theGiveUpsAreOfTheWidestPool() throws {
        let pool = samples.widestPool(derivedNounTypes: Set(DerivedNounType.inTheWebPrototype))
        #expect(dump.widestPoolGiveUps.plan.quizPlan == pool.plan)
        let poolVerbs = pool.candidates.map { DumpedVerb(root: $0.root.key, formId: $0.form) }
        let givenUp = Set(dump.widestPoolGiveUps.verbs)
        let inThePool = Set(poolVerbs)
        #expect(poolVerbs.filter(givenUp.contains) == dump.widestPoolGiveUps.verbs.filter(inThePool.contains))
        // The prototype draws a verb with no nouns and gives up on it. Here it is never in the pool.
        for verb in givenUp.subtracting(inThePool) {
            #expect(samples.conjugation.derivedNouns(of: try samples.verb(verb.root, verb.formId)).isEmpty,
                    "\(verb.root) \(verb.formId.rawValue)")
        }
    }

    /// Every verb of the widest pool the JS never gives up on gets a question from
    /// each of the three makers, on every seed. Where the JS does give up, the
    /// give-up's lines are replayed in eachDrawIsTheJSsQuestion.
    @Test func aMakerGivesUpOnlyWhereTheJSDoes() {
        let pool = samples.widestPool(derivedNounTypes: Set(DerivedNounType.inTheWebPrototype))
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
    /// for a verb the JS refuses outright. A noun type's line has four draws; a
    /// refusal's one draw used no numbers.
    @Test func everyVerbKindAndNounTypeHasALine() throws {
        let pool = samples.widestPool(derivedNounTypes: Set(DerivedNounType.inTheWebPrototype))
        var verbs: [DumpedVerb] = []
        for verb in dump.plans.flatMap(\.verbs) + dump.widestPoolGiveUps.verbs where !verbs.contains(verb) {
            verbs.append(verb)
        }
        #expect(verbs.count == 107)
        for verb in verbs {
            let candidate = try samples.verb(verb.root, verb.formId)
            let nounTypes = pool.conjugation.derivedNouns(of: candidate).map(\.derivedNounType)
            for category in [QuestionCategory.derivedPick, .derivedKind, .derivedForm] {
                let lines = dump.questions.filter { $0.verb == verb && $0.category == category }
                let label = Comment(rawValue: "\(verb.root) \(verb.formId.name) \(category)")
                if lines.map(\.derivedKind) == [nil] {
                    #expect(lines.flatMap(\.draws).map(\.random) == [[]], label)
                    continue
                }
                #expect(lines.map(\.derivedKind) == nounTypes, label)
                #expect(lines.allSatisfy { $0.draws.count == 4 }, label)
            }
        }
    }

    /// Every draw of every line, replayed: the Swift maker, handed the numbers
    /// the JS maker used, uses every one of them and no more, and makes the JS's
    /// question, about the same noun type, with the very same options; or none
    /// where the JS made none.
    @Test func eachDrawIsTheJSsQuestion() throws {
        let pool = samples.widestPool(derivedNounTypes: Set(DerivedNounType.inTheWebPrototype))
        for line in dump.questions {
            let verb = try samples.verb(line.root, line.formId)
            for (index, draw) in line.draws.enumerated() {
                let label = Comment(rawValue: "\(line.root) \(line.formId.rawValue) \(line.category) "
                    + "\(line.derivedKind.map(\.rawValue) ?? "refused") #\(index)")
                var random = ReplayedRandomNumbers(draw.random)
                let question = maker(of: line.category)(verb, pool, &random)
                expectEveryNumberUsed(random, shufflesMoreOptions: line.category == .derivedKind && line.formId == .i, label)
                guard let js = line.question, let jsOptions = draw.options else {
                    #expect(question == nil, Comment(rawValue: "\(label.rawValue): the JS makes none"))
                    continue
                }
                let made = try #require(question, Comment(rawValue: "\(label.rawValue): the JS makes one"))
                #expect(made.wordSpec.derivedNounType == line.derivedKind, label)
                try expectSameQuestion(made, as: js, offering: jsOptions, label: label)
            }
        }
    }

    // CHOICE: the entries are replayed as well as the makers, so the verb each
    // picks, and every verb it tries before one can carry the question, is the JS's.
    /// Every entry draw, replayed: each kind's entry, handed the numbers the JS's
    /// used, from the same plan's pool, uses every one of them and asks the JS's
    /// question with the very same options.
    @Test func eachEntryDrawIsTheJSsQuestion() throws {
        #expect(dump.entries.count == 120)
        for (index, draw) in dump.entries.enumerated() {
            let label = Comment(rawValue: "\(draw.plan) \(draw.category) #\(index)")
            let dumped = try #require(dump.plans.first { $0.name == draw.plan }, label)
            let pool = WordPool(plan: dumped.plan.quizPlan, lexicon: samples.lexicon, conjugation: samples.conjugation)
            var random = ReplayedRandomNumbers(draw.random)
            let question = entry(of: draw.category)(pool, &random)
            expectEveryNumberUsed(
                random, shufflesMoreOptions: draw.category == .derivedKind && draw.question?.identity.formId == .i, label)
            let js = try #require(draw.question, Comment(rawValue: "\(label.rawValue): a plan's entry made none"))
            let jsOptions = try #require(draw.options, label)
            let made = try #require(question, Comment(rawValue: "\(label.rawValue): the JS makes one"))
            try expectSameQuestion(made, as: js, offering: jsOptions, label: label)
        }
    }

    /// The Swift maker of a kind of question. Used by: eachDrawIsTheJSsQuestion, aMakerGivesUpOnlyWhereTheJSDoes.
    private func maker<Source: RandomSource>(of category: QuestionCategory)
        -> (RootInForm, WordPool, inout Source) -> Question? {
        switch category {
        case .derivedPick: return derivedPickQuestion(about:in:using:)
        case .derivedKind: return derivedKindQuestion(about:in:using:)
        case .derivedForm: return derivedFormQuestion(about:in:using:)
        case .parse, .produce, .fromMeaning: preconditionFailure("the dump holds derived-noun questions only")
        }
    }

    /// The Swift entry of a kind of question. Used by: eachEntryDrawIsTheJSsQuestion.
    private func entry(of category: QuestionCategory)
        -> (WordPool, inout ReplayedRandomNumbers) -> Question? {
        switch category {
        case .derivedPick: return derivedPickQuestion(from:using:)
        case .derivedKind: return derivedKindQuestion(from:using:)
        case .derivedForm: return derivedFormQuestion(from:using:)
        case .parse, .produce, .fromMeaning: preconditionFailure("the dump holds derived-noun questions only")
        }
    }

    // CHOICE: none left over too, not only none past the end, so a maker that
    // skips a shuffle fails here.
    /// Swift took exactly the numbers the JS did: none past the end, none left over.
    ///
    /// `shufflesMoreOptions` is true for "Which derivative" about a Form I noun: its last shuffle has
    /// five options to the JS's three, so it may ask for more.
    ///
    /// Used by: eachDrawIsTheJSsQuestion, eachEntryDrawIsTheJSsQuestion.
    private func expectEveryNumberUsed(_ random: ReplayedRandomNumbers, shufflesMoreOptions: Bool, _ label: Comment,
                                       sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(!random.ranOut || shufflesMoreOptions, "\(label.rawValue): Swift asked for more numbers than the JS used",
                sourceLocation: sourceLocation)
        #expect(random.used == random.numbers.count,
                "\(label.rawValue): Swift used \(random.used) of the JS's \(random.numbers.count) numbers",
                sourceLocation: sourceLocation)
    }

    /// An option's key as the JS writes its value key: the word, the noun type's
    /// id or the form's id. Used by: expectSameQuestion.
    private func valueKey(of key: OptionKey) -> String? {
        switch key {
        case .word(let word):                       return word
        case .derivedNounType(let derivedNounType): return derivedNounType.rawValue
        case .form(let form):                       return form.rawValue
        case .tense, .irabState, .voice, .pronounSlot, .grammaticalGender, .grammaticalPerson, .grammaticalNumber:
            return nil
        }
    }

    /// One Swift question against the JS's, made with the same numbers: its word
    /// spec, card, right answers, readings and explanation, and the options it
    /// offered. The options are compared as a set: the last shuffle, which only
    /// orders them, is the one thing the two don't share.
    ///
    /// Used by: eachDrawIsTheJSsQuestion, eachEntryDrawIsTheJSsQuestion.
    private func expectSameQuestion(_ question: Question, as js: DumpedQuestion, offering jsOptions: [String],
                                    label: Comment) throws {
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
        // "Which derivative" offers a Form I noun two kinds the prototype doesn't have.
        let offered = try options.filter { ![.derivedNounType(.ismZarf), .derivedNounType(.ismAla)].contains($0.key) }
            .map { try #require(valueKey(of: $0.key), label) }
        // CHOICE: as a set, with the count, since the last shuffle is not the JS's.
        #expect(Set(offered) == Set(jsOptions) && offered.count == jsOptions.count, label)
        // As sets: a noun spelt as both participles has two right options.
        #expect(Set(options.filter(\.isCorrect).map { valueKey(of: $0.key) }) == Set(js.correct), label)

        // The JS says "no reading" with null or an empty string; Swift with no readings.
        let jsReadings = js.meaning.map { $0.isEmpty ? [] : [$0] } ?? []
        #expect(question.feedback.readings == jsReadings, label)
        #expect(question.feedback.sentence(for: question.category) == js.explanation, label)
    }
}
