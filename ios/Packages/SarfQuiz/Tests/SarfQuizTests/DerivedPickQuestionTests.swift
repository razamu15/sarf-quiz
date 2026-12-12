// Pick the derivative: the verb and the noun wanted on the card, the noun among up to three near misses.

import Foundation
// CHOICE: SarfCore is imported @testable, so a test can load its own few roots
// and hand the maker a verb in a form the pool never offers.
@testable import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Pick the derivative")
struct DerivedPickQuestionTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    /// اِسْتَخْرَجَ asked for its ism fāʿil: مُسْتَخْرِج, beside its own other two
    /// nouns and the ism fāʿil of one of خرج's other forms.
    @Test func istakhrajaItsIsmFail() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("خرج", .x, in: pool)
        let asked = samples.questions(about: verb, in: pool, seeds: 0..<32,
                                      asking: derivedPickQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.wordSpec.derivedNounType == .ismFail }
        #expect(!asked.isEmpty)
        let root = verb.root
        for question in asked {
            #expect(question.category == .derivedPick)
            #expect(question.wordSpec == WordSpec(root: root, form: .x, position: .derivedNoun(type: .ismFail)))
            #expect(question.prompt == .derivedRequest(verb: "اِسْتَخْرَجَ", gloss: "to extract"))
            #expect(question.ask == "Which is the doer noun (ism fāʿil) of this verb?")
            #expect(question.feedback.readings == ["one who extracts"])
            expectFeedback(question.feedback, word: "مُسْتَخْرِج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                           facts: [.root("خرج"), .formX, .ismFail])
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.word("مُسْتَخْرِج")])
            let wrong = options.filter { !$0.isCorrect }
            #expect(wrong.count == 3)
            #expect(wrong.contains(AnswerOption(
                key: .word("مُسْتَخْرَج"),
                wordSpec: WordSpec(root: root, form: .x, position: .derivedNoun(type: .ismMaful)),
                isCorrect: false, governingParticle: nil)))
            #expect(wrong.contains(AnswerOption(
                key: .word("اِسْتِخْرَاج"),
                wordSpec: WordSpec(root: root, form: .x, position: .derivedNoun(type: .masdar)),
                isCorrect: false, governingParticle: nil)))
            let fromOtherForms: [OptionKey: VerbForm] = [
                .word("خَارِج"): .i, .word("مُخَرِّج"): .ii, .word("مُخْرِج"): .iv, .word("مُتَخَرِّج"): .v,
            ]
            let third = try #require(wrong.first { fromOtherForms[$0.key] != nil })
            #expect(third.wordSpec == WordSpec(root: root, form: try #require(fromOtherForms[third.key]),
                                               position: .derivedNoun(type: .ismFail)))
        }
    }

    /// مُمَاسّ is both the ism fāʿil and the ism mafʿūl of مَاسَّ. Asked for either,
    /// it is never a wrong word too, and the other forms' nouns of that type fill
    /// in (مَاسّ and مُتَمَاسّ; مَمْسُوس). Asked for the maṣdar, it is offered once,
    /// as the first of the two, the ism fāʿil.
    @Test func mumassIsTwoOfItsVerbsNouns() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("مسس", .iii, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<24, asking: derivedPickQuestion(about:in:using:))
            .compactMap { $0 }
        let mumass = OptionKey.word("مُمَاسّ")
        for question in made {
            let nounType = try #require(question.wordSpec.derivedNounType)
            let wrong = try #require(DerivedQuestionSamples.oneTapOptions(of: question)).filter { !$0.isCorrect }
            switch nounType {
            case .ismFail:
                #expect(Set(wrong.map(\.key)) == [.word("مُمَاسَّة"), .word("مَاسّ"), .word("مُتَمَاسّ")])
            case .ismMaful:
                #expect(Set(wrong.map(\.key)) == [.word("مُمَاسَّة"), .word("مَمْسُوس")])
            case .masdar:
                #expect(wrong.filter { $0.key == mumass }.map(\.wordSpec) == [
                    WordSpec(root: verb.root, form: .iii, position: .derivedNoun(type: .ismFail)),
                ])
            case .ismZarf, .ismAla:
                Issue.record("Form III has no \(nounType)")
            }
        }
        #expect(Set(made.compactMap(\.wordSpec.derivedNounType)) == [.ismFail, .ismMaful, .masdar])
    }

    /// صَامَ is used in Form I alone and takes no object: its ism fāʿil, maṣdar and ism ẓarf
    /// are each asked against the other two.
    @Test func samaIsAskedWithItsThreeNouns() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("صوم", .i, in: pool)
        #expect(pool.conjugation.derivedNouns(of: verb).map(\.word) == ["صَائِم", "صَوْم", "مَصَام"])
        let made = samples.questions(about: verb, in: pool, seeds: 0..<16, asking: derivedPickQuestion(about:in:using:))
        #expect(made.allSatisfy { $0.flatMap(DerivedQuestionSamples.oneTapOptions(of:))?.count == 3 })
    }

    /// كَرُمَ with no maṣdar recorded, no object and its ism ẓarf left out has one noun, كَارِم: nothing
    /// to choose between, though Forms II and IV would give two wrong words. No
    /// bundled root has one noun, so the test loads its own.
    @Test func aVerbWithOneNounIsNotAsked() throws {
        let samples = try DerivedQuestionSamples(conjugation: .withTheWebPrototypesNouns())
        let lexicon = try LexiconService.load(from: Data("""
            {"roots": [{"root": ["ك","ر","م"], "type": "salim",
                        "forms": {"I": {"bab": "uu", "trans": false, "meanings": ["to be noble"]},
                                  "II": {"trans": true, "meanings": ["to honour"]},
                                  "IV": {"trans": true, "meanings": ["to honor"]}}}]}
            """.utf8))
        let pool = samples.pool(of: lexicon, verbTypes: [.salim], forms: [.i, .ii, .iv])
        let verb = try samples.verb("كرم", .i, in: pool)
        #expect(pool.conjugation.derivedNouns(of: verb) == [DerivedNoun(derivedNounType: .ismFail, word: "كَارِم")])
        #expect([VerbForm.ii, .iv].compactMap { pool.conjugation.derivedNoun(verb.root, form: $0, type: .ismFail) }
                == ["مُكَرِّم", "مُكْرِم"])
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedPickQuestion(about:in:using:))
        #expect(made.allSatisfy { $0 == nil })
    }

    // FUTURE FIX, lafīf engine: ولي has none only while lafīf has no
    // engine. When it gets one, this test needs another verb with no nouns.
    /// A lafīf verb has no nouns yet, so nothing to choose between.
    @Test func aVerbWithNoNounsIsNotAsked() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("ولي", .i)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedPickQuestion(about:in:using:))
        #expect(made.allSatisfy { $0 == nil })
    }

    /// Every verb in the widest pool, four seeds each: the right word is the noun
    /// at the question's word spec; each wrong word is another noun of the same
    /// root, written as its own word spec says, either the verb's own of another
    /// type or the same type from another form; every word is offered once; and
    /// there are as many wrong words as `ChoiceRule.derivedPick` allows.
    @Test func everyQuestionHoldsTogether() throws {
        let pool = samples.widestPool
        for verb in pool.candidates {
            for question in samples.questions(about: verb, in: pool, seeds: 0..<4,
                                              asking: derivedPickQuestion(about:in:using:)).compactMap({ $0 }) {
                let label = Comment(rawValue: "\(verb.root.key) \(verb.form.name)")
                let nounType = try #require(question.wordSpec.derivedNounType, label)
                #expect(question.category == .derivedPick, label)
                #expect(question.wordSpec == WordSpec(root: verb.root, form: verb.form,
                                                      position: .derivedNoun(type: nounType)), label)
                guard case .choice(let selectionRule, let options) = question.response else {
                    Issue.record("not a choice, \(label.rawValue)")
                    continue
                }
                #expect(selectionRule == ChoiceRule.derivedPick.selectionRule, label)
                let right = options.filter(\.isCorrect)
                #expect(right.count == 1, label)
                let rightWord = pool.conjugation.derivedNoun(verb.root, form: verb.form, type: nounType)
                #expect(right.first?.key == rightWord.map(OptionKey.word), label)
                #expect(right.first?.wordSpec == question.wordSpec, label)
                #expect(Set(options.map(\.key)).count == options.count, label)
                #expect(options.allSatisfy { $0.governingParticle == nil }, label)
                let wrong = options.filter { !$0.isCorrect }
                #expect(ChoiceRule.derivedPick.wrongOptionRange.contains(wrong.count), label)
                for option in wrong {
                    let spec = try #require(option.wordSpec, label)
                    let type = try #require(spec.derivedNounType, label)
                    #expect(spec.rootKey == verb.root.key, label)
                    #expect((spec.form == verb.form) != (type == nounType), label)
                    let word = pool.conjugation.derivedNoun(try samples.root(of: spec), form: spec.form, type: type)
                    #expect(option.key == word.map(OptionKey.word), label)
                }
            }
        }
    }

    /// The card's verb is the past he-form, and the gloss and readings are the
    /// verb's own: the citation's first word, its form's gloss, the noun's English.
    @Test func theCardShowsThePastHeForm() throws {
        let pool = samples.widestPool
        for verb in pool.candidates {
            for question in samples.questions(about: verb, in: pool, seeds: 0..<2,
                                              asking: derivedPickQuestion(about:in:using:)).compactMap({ $0 }) {
                let label = Comment(rawValue: "\(verb.root.key) \(verb.form.name)")
                let citation = try #require(pool.conjugation.citation(verb.root, form: verb.form), label)
                let gloss = try #require(verb.root.forms[verb.form]?.quizMeaning, label)
                let pastHeForm = String(try #require(citation.split(separator: " ").first, label))
                #expect(question.prompt == .derivedRequest(verb: pastHeForm, gloss: gloss), label)
                #expect(!gloss.isEmpty, label)
                let nounType = try #require(question.wordSpec.derivedNounType, label)
                let reading = MeaningService.derivedNounMeaning(verb.root, form: verb.form, type: nounType)
                #expect(question.feedback.readings == (reading.map { [$0] } ?? []), label)
            }
        }
    }

    // The iOS simulator has no exit tests, so this runs only under `swift test` on the Mac.
    #if os(macOS)
    /// اِحْمَرَّ has a name, built from Form IX's stems, but no chart to give its
    /// past he-form, so asking about it stops the app. The pool never offers Form IX.
    @Test func aVerbWithANameAndNoPastHeFormStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let samples = try DerivedQuestionSamples()
            let pool = samples.widestPool
            let root = try samples.verb("حمر", .ii, in: pool).root
            var random = SeededRandomSource(seed: 0)
            _ = derivedPickQuestion(about: RootInForm(root: root, form: .ix), in: pool, using: &random)
        }
        #expect(standardError(result).contains("حمر in Form IX has a name but no past he-form"))
    }
    #endif

    /// The entry asks about some verb of the pool.
    @Test func theEntryAsksAboutAVerbOfThePool() throws {
        let pool = samples.pool(verbTypes: [.salim], forms: [.i, .ii, .x])
        for seed: UInt64 in 0..<8 {
            var random = SeededRandomSource(seed: seed)
            let question = try #require(derivedPickQuestion(from: pool, using: &random))
            #expect(question.category == .derivedPick)
            #expect(pool.candidates.contains {
                $0.root.key == question.wordSpec.rootKey && $0.form == question.wordSpec.form
            })
        }
    }
}
