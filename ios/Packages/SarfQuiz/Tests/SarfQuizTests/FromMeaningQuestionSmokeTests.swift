// The match-the-meaning assertions from web-prototype/test/smoke.mjs, ported as they are.
//
// Each check keeps its smoke.mjs message. An option's `ar` is its particle and word; its `valueKey` is its key.
//
// CHOICE: smoke.mjs builds a quiz through the question stream; here the builder's entry is called as many times, with
// a seeded source, so the stream's repeat rule plays no part and "delivers the requested count" checks that each call
// makes a question.
//
// FUTURE FIX, the particle's containment: smoke.mjs also checks that no parse card and no write-the-word question
// shows a particle. Those two checks port with the parse and produce builders.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Match the meaning, as smoke.mjs checks it")
struct FromMeaningQuestionSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// `count` questions from the meaning plan with these charts on sound verbs,
    /// each from the builder's entry; nil in place of a draw that made none.
    ///
    /// Used by: the tests below.
    private func buildQuiz(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>, forms: Set<VerbForm>,
                           count: Int) -> [Question?] {
        let pool = WordPool(plan: QuizPlan(quizType: .fromMeaning, tenses: tenses, voices: voices, moods: moods,
                                           forms: forms, verbTypes: [.salim], length: .fixed(count)),
                            lexicon: lexicon, conjugation: conjugation)
        var random = SeededRandomSource(seed: 60)
        return (0..<count).map { _ in fromMeaningQuestion(from: pool, using: &random) }
    }

    /// The options of a choice question. Used by: the tests below.
    private func options(_ question: Question) -> [AnswerOption] {
        guard case .choice(_, let options) = question.response else { return [] }
        return options
    }

    /// An option as the JS shows it: the particle, a space and the word, or the
    /// bare word. Used by: the tests below.
    private func ar(_ option: AnswerOption) -> String {
        guard case .word(let word) = option.key else { return "" }
        return option.governingParticle.map { "\($0) \(word)" } ?? word
    }

    /// An option's bare word. Used by: the tests below.
    private func valueKey(_ option: AnswerOption) -> String? {
        guard case .word(let word) = option.key else { return nil }
        return word
    }

    /// The cell a word spec names, its root from the lexicon. Used by: the tests below.
    private func cell(_ wordSpec: WordSpec) throws -> (spec: ConjugationSpec, slot: PronounSlot) {
        let root = try #require(lexicon.root(forKey: wordSpec.rootKey))
        return (ConjugationSpec(root: root, form: wordSpec.form, shape: try #require(wordSpec.shape)),
                try #require(wordSpec.slot))
    }

    /// The word the question's word spec names: the JS's `wordOf`. Used by: the tests below.
    private func wordOf(_ question: Question) throws -> String {
        let (spec, slot) = try cell(question.wordSpec)
        return try #require(conjugation.conjugate(spec, slot: slot))
    }

    /// The reading of every cell of the root, in every form it is used in and
    /// every chart, that writes this word. Used by: the tests below.
    private func readings(_ root: Root, _ word: String) -> [String] {
        var out: [String] = []
        for form in root.recordedForms {
            for shape in ChartShape.all {
                let spec = ConjugationSpec(root: root, form: form, shape: shape)
                for slot in shape.tense.slots where conjugation.conjugate(spec, slot: slot) == word {
                    if let reading = MeaningService.verbMeaning(spec, slot: slot) { out.append(reading) }
                }
            }
        }
        return out
    }

    /// Every mood selected on purpose: the plan that breaks if the mood collapse
    /// is missing.
    @Test func everyMoodSelected() throws {
        let built = buildQuiz(tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
                              forms: [.i, .ii, .iv], count: 60)
        let qs = built.compactMap { $0 }
        #expect(qs.count == 60, "fromMeaning quiz delivers the requested count")
        #expect(qs.allSatisfy { question in
            guard case .choice = question.response else { return false }
            return question.quizType == .fromMeaning
        }, "fromMeaning questions are multiple choice and carry their own quizType")
        #expect(qs.allSatisfy { question in
            guard case .meaning(let reading) = question.prompt else { return false }
            return !reading.isEmpty
        }, "every fromMeaning question states the meaning it is asking about")
        #expect(qs.allSatisfy { question in
            guard case .choice(let selectionRule, let options) = question.response else { return false }
            return options.filter(\.isCorrect).count == 1 && selectionRule == .one
        }, "fromMeaning has exactly one right answer")
        #expect(try qs.allSatisfy { question in
            options(question).first(where: \.isCorrect).flatMap(valueKey) == (try wordOf(question))
        }, "the correct option is the word the identity names")
        #expect(qs.allSatisfy { question in
            options(question).allSatisfy { valueKey($0).map { !$0.contains(" ") } ?? false }
        }, "every valueKey is the bare word — the particle never reaches history")
        #expect(qs.allSatisfy { question in
            guard case .meaning = question.prompt else { return false }
            return true
        }, "the meaning card structurally cannot show the answer")
        // An option has no English field; a word key is its own label.
        #expect(qs.allSatisfy { question in options(question).allSatisfy { valueKey($0) != nil } },
                "fromMeaning options carry no English — it would restate the prompt")
        #expect(qs.allSatisfy { (3...4).contains(options($0).count) }, "fromMeaning offers three or four options")

        #expect(qs.allSatisfy { question in
            let options = options(question)
            return Set(options.map(ar)).count == options.count && Set(options.map(\.key)).count == options.count
        }, "fromMeaning options are distinct words — no duplicate button")

        let governed = qs.filter { $0.wordSpec.mood != nil && $0.wordSpec.mood != .raf }
        #expect(!governed.isEmpty, "the sample contains governed-muḍāriʿ answers at all")
        #expect(try governed.allSatisfy { question in
            let mood = try #require(question.wordSpec.mood)
            let particle = try #require(MeaningService.particle(forcing: mood))
            let word = try wordOf(question)
            return options(question).first(where: \.isCorrect).map(ar) == "\(particle.arabic) \(word)"
        }, "a governed answer is shown WITH its particle, not bare")
        #expect(qs.allSatisfy { question in
            options(question).allSatisfy { option in
                let bare = ar(option) == valueKey(option)
                let word = valueKey(option) ?? ""
                let voiced = GoverningParticle.allCases.contains { ar(option) == "\($0.arabic) \(word)" }
                return bare || voiced
            }
        }, "every option is either the bare word or that word behind one particle")

        #expect(qs.contains { question in options(question).contains { $0.governingParticle != nil } },
                "fromMeaning is the one type that does show them")

        #expect(try qs.allSatisfy { question in
            let root = try #require(lexicon.root(forKey: question.wordSpec.rootKey))
            guard case .meaning(let reading) = question.prompt else { return false }
            return options(question).filter { !$0.isCorrect }
                .allSatisfy { !readings(root, valueKey($0) ?? "").contains(reading) }
        }, "no distractor can legitimately mean the prompt")

        #expect(try qs.allSatisfy { question in
            let root = try #require(lexicon.root(forKey: question.wordSpec.rootKey))
            return options(question).allSatisfy { !readings(root, valueKey($0) ?? "").isEmpty }
        }, "every distractor is a real conjugation of the same root")

        #expect(try qs.allSatisfy { question in
            let (spec, slot) = try cell(question.wordSpec)
            return question.prompt == .meaning(reading: try #require(MeaningService.verbMeaning(spec, slot: slot)))
        }, "the prompt is the engine's meaning for the answer cell")
    }

    /// Now that iʿrāb is expressible, all three states really do get asked.
    @Test func allThreeMudariStatesAreAsked() {
        let qs = buildQuiz(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb, .jazm], forms: [.i], count: 90)
            .compactMap { $0 }
        #expect(Set(qs.compactMap(\.wordSpec.mood)).count == 3, "fromMeaning now draws all three muḍāriʿ states")
    }
}
