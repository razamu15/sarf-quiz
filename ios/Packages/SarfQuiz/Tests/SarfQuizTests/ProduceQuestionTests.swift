// The write-the-word builder: three questions typed out, the entry's draw, and what every question it makes holds.
//
// Expected values are from web-prototype/js/quiz/builders/produce.js, run on the same words.

// CHOICE: testable, so a test can build a root with no English parts; the lexicon has none.
@testable import SarfCore
import Testing
@testable import SarfQuiz

/// A write-the-word plan on sound verbs in forms I, II and X, with these chips.
///
/// Used by: the plans below.
private func soundPlan(tenses: Set<Tense>, voices: Set<Voice>, moods: Set<Mood>,
                       forms: Set<VerbForm> = [.i, .ii, .x]) -> QuizPlan {
    QuizPlan(quizType: .produce, tenses: tenses, voices: voices, moods: moods, forms: forms,
             verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
}

/// Practice's first-open plan: past and present, maʿrūf, marfūʿ. Used by: the tests below.
private let firstOpen = soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf])
/// Every chart there is. Used by: the tests below.
private let everyChart = soundPlan(
    tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm])
/// Form IX alone, which has no words. Used by: the tests below.
private let formIXOnly = soundPlan(tenses: [.madi, .mudari], voices: [.malum], moods: [.raf], forms: [.ix])

@Suite("Write the word")
struct ProduceQuestionTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The pool the walk makes for this plan. Used by: the tests below.
    private func pool(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The word the service writes for this cell, as a drawn word. Used by: the tests below.
    private func drawn(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice, _ mood: Mood?,
                       _ slot: PronounSlot) throws -> DrawnWord {
        let root = try #require(lexicon.root(forKey: key), "\(key) is not in the lexicon")
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        let spec = ConjugationSpec(root: root, form: form, shape: shape)
        let word = try #require(conjugation.conjugate(spec, slot: slot), "\(key) \(form.rawValue) has no such word")
        return DrawnWord(conjugationSpec: spec, slot: slot, word: word)
    }

    /// The cell a question's word spec names, as the service would conjugate it.
    ///
    /// Used by: everyQuestionIsAboutTheWordItAccepts.
    private func cell(of wordSpec: WordSpec) throws -> (spec: ConjugationSpec, slot: PronounSlot) {
        let root = try #require(lexicon.root(forKey: wordSpec.rootKey))
        let shape = try #require(wordSpec.shape, "a write-the-word question is about a chart cell")
        return (ConjugationSpec(root: root, form: wordSpec.form, shape: shape), try #require(wordSpec.slot))
    }

    // MARK: Three questions, written out

    /// تَنْصُرُ: the card's gloss, the engine's word as the one answer, and the
    /// sheet's reading, facts and notes.
    @Test func theQuestionAboutTansuru() throws {
        let drawn = try drawn("نصر", .i, .mudari, .malum, .raf, .p3fs)
        let root = try #require(lexicon.root(forKey: "نصر"))
        #expect(produceQuestion(about: drawn, in: pool(firstOpen)) == Question(
            category: .produce,
            wordSpec: WordSpec(root: root, form: .i, position: .chartCell(shape: .mudariMalumRaf, slot: .p3fs)),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "تَنْصُرُ"),
            feedback: Feedback(readings: ["she helps / will help"], word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.root("نصر"), .formI, .meaning("to help")], notes: [])))
    }

    /// يَنْصُرَ is read through its particle, but the word to write is the bare
    /// verb: the mood is named on a pill.
    @Test func aMansubWordIsReadThroughItsParticleAndWrittenBare() throws {
        let drawn = try drawn("نصر", .i, .mudari, .malum, .nasb, .p3ms)
        let question = produceQuestion(about: drawn, in: pool(everyChart))
        #expect(question.response == .typed(acceptedWord: "يَنْصُرَ"))
        #expect(question.feedback == Feedback(readings: ["he will not help"], word: "يَنْصُرَ",
                                              citation: "نَصَرَ يَنْصُرُ", facts: [.root("نصر"), .formI, .meaning("to help")],
                                              notes: []))
    }

    /// A verb with no English parts has no reading, so the sheet lists none,
    /// never an empty one. No lexicon verb lacks them, so this نصر is built here.
    /// Its facts are from produce.js; its empty readings are EnglishVerb's, not the JS's.
    @Test func aWordWithNoEnglishReadingHasNoneOnTheSheet() throws {
        let nasr = try #require(lexicon.root(forKey: "نصر"))
        let formI = try #require(nasr.forms[.i])
        let withoutEnglish = Root(radicals: nasr.radicals, verbType: nasr.verbType, forms: [.i: RootForm(
            bab: formI.bab, isTransitive: formI.isTransitive, masdar: formI.masdar, faaDrops: formI.faaDrops,
            meanings: formI.meanings, english: nil)])
        let spec = ConjugationSpec(root: withoutEnglish, form: .i, shape: .mudariMalumRaf)
        let word = try #require(conjugation.conjugate(spec, slot: .p3fs))
        try #require(MeaningService.verbMeaning(spec, slot: .p3fs) == nil, "نصر I without English still has a reading")
        let question = produceQuestion(about: DrawnWord(conjugationSpec: spec, slot: .p3fs, word: word),
                                       in: pool(firstOpen))
        #expect(question.feedback == Feedback(readings: [], word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                                              facts: [.root("نصر"), .formI, .meaning("to help")], notes: []))
    }

    // MARK: The entry

    /// The entry draws a word with no requirement and asks about it, moving the
    /// caller's source as the draw does, so the next call asks about the next word.
    @Test func theEntryAsksAboutTheWordItDraws() throws {
        let pool = pool(everyChart)
        for seed in UInt64(0)..<200 {
            var entrySource = SeededRandomSource(seed: seed)
            var drawSource = SeededRandomSource(seed: seed)
            let drawn = try #require(pool.draw(meeting: [], using: &drawSource))
            #expect(produceQuestion(from: pool, using: &entrySource) == produceQuestion(about: drawn, in: pool))
            #expect(entrySource.next() == drawSource.next(), "seed \(seed): the entry left the source elsewhere")
        }
    }

    /// The entry says nil only when the draw finds no word: Form IX has none.
    @Test func theEntryIsNilOnlyWhenTheDrawFindsNoWord() {
        let empty = pool(formIXOnly)
        var random = SeededRandomSource(seed: 0)
        #expect(empty.draw(meeting: [], using: &random) == nil)
        #expect(produceQuestion(from: empty, using: &random) == nil)

        for plan in [firstOpen, everyChart] {
            let pool = pool(plan)
            var random = SeededRandomSource(seed: 1)
            for _ in 0..<200 {
                #expect(produceQuestion(from: pool, using: &random) != nil)
            }
        }
    }

    // MARK: Every question it makes

    /// The accepted word is what the service writes at the question's word spec,
    /// and the readings are that cell's.
    @Test func everyQuestionIsAboutTheWordItAccepts() throws {
        for plan in [firstOpen, everyChart] {
            let pool = pool(plan)
            var random = SeededRandomSource(seed: 2)
            for _ in 0..<200 {
                let question = try #require(produceQuestion(from: pool, using: &random))
                let (spec, slot) = try cell(of: question.wordSpec)
                let word = try #require(conjugation.conjugate(spec, slot: slot))
                #expect(question.category == .produce)
                #expect(question.response == .typed(acceptedWord: word))
                #expect(question.feedback.readings == [try #require(MeaningService.verbMeaning(spec, slot: slot))],
                        "\(word)")
            }
        }
    }

    /// The card's gloss is the form's own, and the sentence names the word, the
    /// verb's citation and that gloss.
    @Test func everyQuestionSaysTheFormsGlossAndCitation() throws {
        for plan in [firstOpen, everyChart] {
            let pool = pool(plan)
            var random = SeededRandomSource(seed: 3)
            for _ in 0..<200 {
                let drawn = try #require(pool.draw(meeting: [], using: &random))
                let spec = drawn.conjugationSpec
                let gloss = try #require(spec.root.forms[spec.form]).quizMeaning
                let citation = try #require(conjugation.citation(spec.root, form: spec.form))
                let question = produceQuestion(about: drawn, in: pool)
                #expect(question.prompt == .spec(gloss: gloss))
                // The root and form facts are rootAndFormFacts's, which RootAndFormFactsTests checks.
                expectFeedback(question.feedback, word: drawn.word, citation: citation,
                               facts: rootAndFormFacts(of: spec.root, in: spec.form)
                                   + [.meaning(gloss)])
            }
        }
    }

    /// The maker stops on a verb with no citation and shows the form's meaning as
    /// it is, so every verb a word can be drawn from must have a citation and a
    /// meaning that isn't blank: every verb type, every form that conjugates.
    @Test func everyVerbAWordCanBeDrawnFromHasAMeaningAndACitation() {
        let verbs = lexicon.candidates(types: Set(VerbType.allCases), forms: Set(VerbForm.allCases))
            .filter { conjugation.conjugates($0.form) }
        var drawable = 0
        for verb in verbs {
            let hasAWord = ChartShape.all.contains { shape in
                let spec = ConjugationSpec(root: verb.root, form: verb.form, shape: shape)
                return shape.tense.slots.contains { conjugation.conjugate(spec, slot: $0) != nil }
            }
            guard hasAWord else { continue }
            drawable += 1
            // Blank: empty, or only spaces, which the card would show as nothing.
            #expect(verb.root.forms[verb.form]?.quizMeaning.allSatisfy(\.isWhitespace) == false,
                    "\(verb.root.key) \(verb.form.rawValue) has a blank meaning")
            #expect(conjugation.citation(verb.root, form: verb.form) != nil, "\(verb.root.key) \(verb.form.rawValue)")
        }
        // 573 of the lexicon's 626 verbs, as in the JS: lafīf has no engine, and
        // ضرب, ءخذ and دعو write no Form VIII.
        #expect(drawable > 500)
    }
}
