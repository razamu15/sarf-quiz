// Which form it is from: a derived noun on the card, and forms that would write a different noun to choose from.

import Foundation
// CHOICE: SarfCore is imported @testable, so a test can load its own few roots.
@testable import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Which form it is from")
struct DerivedFormQuestionTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    // CHOICE: 96 seeds by default, enough that no one seed's luck decides the check.
    /// The wrong forms one verb's questions about one noun type offer, over these
    /// seeds: some thirty questions about the noun type, so each of eight forms
    /// is all but sure to come up.
    ///
    /// Used by: the example tests below.
    private func wrongFormsOffered(_ rootKey: String, _ form: VerbForm, _ nounType: DerivedNounType,
                                   seeds: Range<UInt64> = 0..<96) throws -> Set<VerbForm> {
        let pool = samples.widestPool
        let verb = try samples.verb(rootKey, form, in: pool)
        let asked = samples.questions(about: verb, in: pool, seeds: seeds,
                                      asking: derivedFormQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.wordSpec.derivedNounType == nounType }
        #expect(!asked.isEmpty)
        var offered = Set<VerbForm>()
        for question in asked {
            for option in try #require(DerivedQuestionSamples.oneTapOptions(of: question)) where !option.isCorrect {
                guard case .form(let wrongForm) = option.key else {
                    Issue.record("a wrong option that is not a form: \(option.key)")
                    continue
                }
                offered.insert(wrongForm)
            }
        }
        return offered
    }

    /// نَاصِر is from Form I. Every other form but IX writes a different ism
    /// fāʿil from نصر, its own or made up, so any of them may be offered.
    @Test func nasirIsFromFormI() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("نصر", .i, in: pool)
        let asked = samples.questions(about: verb, in: pool, seeds: 0..<16,
                                      asking: derivedFormQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.wordSpec.derivedNounType == .ismFail }
        #expect(!asked.isEmpty)
        for question in asked {
            #expect(question.category == .derivedForm)
            #expect(question.prompt == .derivedWord(text: "نَاصِر", gloss: "to help"))
            #expect(question.feedback.readings == ["one who helps"])
            expectFeedback(question.feedback, word: "نَاصِر", citation: "نَصَرَ يَنْصُرُ",
                           facts: [.root("نصر"), .formI, .ismFail])
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect) == [
                AnswerOption(key: .form(.i), wordSpec: nil, isCorrect: true, governingParticle: nil),
            ])
            #expect(options.count { !$0.isCorrect } == 3)
        }
        #expect(try wrongFormsOffered("نصر", .i, .ismFail) == [.ii, .iii, .iv, .v, .vi, .vii, .viii, .x])
    }

    /// مَنْصُور is never asked against VI or VIII, where نصر takes no object, nor
    /// VII, which has no passive: none of them has an ism mafʿūl.
    @Test func mansurIsNeverAskedAgainstAFormWithNoIsmMaful() throws {
        #expect(try wrongFormsOffered("نصر", .i, .ismMaful) == [.ii, .iii, .iv, .v, .x])
    }

    /// حمر has no Form I. Form I is still a wrong form, as if حمر were used in
    /// it, wherever it writes a noun: حَامِر for the ism fāʿil, and no maṣdar,
    /// since a Form I maṣdar is a root's own record.
    @Test func formIIsAWrongFormForARootWithNoFormI() throws {
        #expect(try wrongFormsOffered("حمر", .ii, .ismFail).contains(.i))
        #expect(!(try wrongFormsOffered("حمر", .ii, .masdar).contains(.i)))
    }

    /// كَرُمَ with no maṣdar recorded, no object and its ism ẓarf left out has one noun, كَارِم. It is
    /// still asked which form it is from, against three other forms, its own or
    /// made up: only a verb with no noun is not. No bundled root has one noun, so
    /// the test loads its own.
    @Test func aVerbWithOneNounIsAsked() throws {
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
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedFormQuestion(about:in:using:))
        #expect(made.allSatisfy { $0 != nil })
        for question in made.compactMap({ $0 }) {
            #expect(question.prompt == .derivedWord(text: "كَارِم", gloss: "to be noble"))
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.form(.i)])
            #expect(options.count { !$0.isCorrect } == 3)
        }
    }

    /// فعل used in every form but IX, and taking an object only in Forms I and II:
    /// asked for Form I's ism mafʿūl, مَفْعُول, only Form II writes one, too few
    /// wrong forms to ask with. Its ism fāʿil, which every form writes, is asked.
    /// No bundled root is like it, so the test loads its own.
    @Test func aNounOnlyOneOtherFormWritesIsNotAsked() throws {
        let lexicon = try LexiconService.load(from: Data("""
            {"roots": [{"root": ["ف","ع","ل"], "type": "salim",
                        "forms": {"I": {"bab": "au", "trans": true, "meanings": ["to do"]},
                                  "II": {"trans": true, "meanings": ["to do"]},
                                  "III": {"trans": false, "meanings": ["to do"]},
                                  "IV": {"trans": false, "meanings": ["to do"]},
                                  "V": {"trans": false, "meanings": ["to do"]},
                                  "VI": {"trans": false, "meanings": ["to do"]},
                                  "VII": {"trans": false, "meanings": ["to do"]},
                                  "VIII": {"trans": false, "meanings": ["to do"]},
                                  "X": {"trans": false, "meanings": ["to do"]}}}]}
            """.utf8))
        let pool = samples.pool(of: lexicon, verbTypes: [.salim], forms: Set(VerbForm.allCases))
        let verb = try samples.verb("فعل", .i, in: pool)
        #expect(pool.conjugation.derivedNouns(of: verb).map(\.derivedNounType) == [.ismFail, .ismMaful, .ismZarf])
        #expect(VerbForm.allCases.filter { $0 != .i && pool.conjugation.conjugates($0) }
                    .compactMap { pool.conjugation.derivedNoun(verb.root, asIfInForm: $0, type: .ismMaful) }
                == ["مُفَعَّل"])
        let made = samples.questions(about: verb, in: pool, seeds: 0..<16, asking: derivedFormQuestion(about:in:using:))
        #expect(made.contains { $0 == nil })
        #expect(made.compactMap { $0?.wordSpec.derivedNounType }.allSatisfy { $0 == .ismFail })
        #expect(made.contains { $0 != nil })
    }

    /// فعل with تَفْعِيل recorded as its Form I maṣdar: Form I writes the same
    /// maṣdar as Form II, so asked for Form II's, Form I is never offered, or the
    /// question would have two right answers. No bundled root is like it, so the
    /// test loads its own.
    @Test func aFormThatWritesTheSameNounIsNeverOffered() throws {
        let lexicon = try LexiconService.load(from: Data("""
            {"roots": [{"root": ["ف","ع","ل"], "type": "salim",
                        "forms": {"I": {"bab": "au", "trans": true, "masdar": "تَفْعِيل", "meanings": ["to do"]},
                                  "II": {"trans": true, "meanings": ["to do"]}}}]}
            """.utf8))
        let pool = samples.pool(of: lexicon, verbTypes: [.salim], forms: [.i, .ii])
        let verb = try samples.verb("فعل", .ii, in: pool)
        #expect(pool.conjugation.derivedNoun(verb.root, form: .ii, type: .masdar) == "تَفْعِيل")
        let aboutTheMasdar = samples.questions(about: verb, in: pool, seeds: 0..<48,
                                               asking: derivedFormQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.wordSpec.derivedNounType == .masdar }
        #expect(!aboutTheMasdar.isEmpty)
        for question in aboutTheMasdar {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(!options.contains { $0.key == .form(.i) })
        }
    }

    /// Only Form I has an ism ẓarf, so no other form could be a wrong answer: مَكْتَب is never asked about.
    @Test func anIsmZarfIsNotAsked() throws {
        let pool = samples.widestPool(derivedNounTypes: [.ismZarf])
        let verb = try samples.verb("كتب", .i, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedFormQuestion(about:in:using:))
        #expect(made.allSatisfy { $0 == nil })
    }

    /// Every verb in the widest pool, four seeds each: a verb is asked about
    /// exactly when it has a noun other forms make too, since every one has at least two
    /// forms that write a different one; the card shows the noun at the question's word
    /// spec; the right form is the verb's; each wrong form is another, never IX,
    /// that writes a different noun of the same type; and there are as many as
    /// `ChoiceRule.derivedForm` allows.
    @Test func everyQuestionHoldsTogether() throws {
        let pool = samples.widestPool(derivedNounTypes: [.ismFail, .ismMaful, .masdar])
        for verb in pool.candidates {
            let label = Comment(rawValue: "\(verb.root.key) \(verb.form.name)")
            let hasNouns = !pool.conjugation.derivedNouns(of: verb).isEmpty
            for made in samples.questions(about: verb, in: pool, seeds: 0..<4,
                                          asking: derivedFormQuestion(about:in:using:)) {
                #expect((made != nil) == hasNouns, label)
                guard let question = made else { continue }
                let nounType = try #require(question.wordSpec.derivedNounType, label)
                #expect(question.category == .derivedForm, label)
                #expect(question.wordSpec == WordSpec(root: verb.root, form: verb.form,
                                                      position: .derivedNoun(type: nounType)), label)
                let word = try #require(pool.conjugation.derivedNoun(verb.root, form: verb.form, type: nounType), label)
                let gloss = try #require(verb.root.forms[verb.form]?.quizMeaning, label)
                #expect(question.prompt == .derivedWord(text: word, gloss: gloss), label)
                guard case .choice(let selectionRule, let options) = question.response else {
                    Issue.record("not a choice, \(label.rawValue)")
                    continue
                }
                #expect(selectionRule == ChoiceRule.derivedForm.selectionRule, label)
                #expect(options.filter(\.isCorrect).map(\.key) == [.form(verb.form)], label)
                #expect(options.allSatisfy { $0.wordSpec == nil && $0.governingParticle == nil }, label)
                let wrong = options.filter { !$0.isCorrect }
                #expect(ChoiceRule.derivedForm.wrongOptionRange.contains(wrong.count), label)
                #expect(Set(wrong.map(\.key)).count == wrong.count, label)
                for option in wrong {
                    guard case .form(let wrongForm) = option.key else {
                        Issue.record("a wrong option that is not a form: \(option.key), \(label.rawValue)")
                        continue
                    }
                    #expect(wrongForm != .ix && wrongForm != verb.form, label)
                    let wrongWord = pool.conjugation.derivedNoun(verb.root, asIfInForm: wrongForm, type: nounType)
                    #expect(wrongWord != nil && wrongWord != word, label)
                }
            }
        }
    }

    /// The entry asks about some verb of the pool.
    @Test func theEntryAsksAboutAVerbOfThePool() throws {
        let pool = samples.pool(verbTypes: [.salim], forms: [.i, .ii, .x])
        for seed: UInt64 in 0..<8 {
            var random = SeededRandomSource(seed: seed)
            let question = try #require(derivedFormQuestion(from: pool, using: &random))
            #expect(question.category == .derivedForm)
            #expect(pool.candidates.contains {
                $0.root.key == question.wordSpec.rootKey && $0.form == question.wordSpec.form
            })
        }
    }
}
