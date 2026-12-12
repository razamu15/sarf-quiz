// Which derivative it is: a derived noun on the card, and the three noun types to choose from.

import Foundation
// CHOICE: SarfCore is imported @testable, so a test can load its own few roots.
@testable import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Which derivative it is")
struct DerivedKindQuestionTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    /// مُسْتَخْرَج is اِسْتَخْرَجَ's ism mafʿūl, offered beside the other two noun types.
    @Test func mustakhrajIsAnIsmMaful() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("خرج", .x, in: pool)
        let asked = samples.questions(about: verb, in: pool, seeds: 0..<16,
                                      asking: derivedKindQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.wordSpec.derivedNounType == .ismMaful }
        #expect(!asked.isEmpty)
        for question in asked {
            #expect(question.category == .derivedKind)
            #expect(question.wordSpec == WordSpec(root: verb.root, form: .x, position: .derivedNoun(type: .ismMaful)))
            #expect(question.prompt == .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"))
            #expect(question.feedback.readings == ["that which is extracted"])
            expectFeedback(question.feedback, word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                           facts: [.root("خرج"), .formX, .ismMaful])
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(Set(options) == [
                AnswerOption(key: .derivedNounType(.ismFail), wordSpec: nil, isCorrect: false, governingParticle: nil),
                AnswerOption(key: .derivedNounType(.ismMaful), wordSpec: nil, isCorrect: true, governingParticle: nil),
                AnswerOption(key: .derivedNounType(.masdar), wordSpec: nil, isCorrect: false, governingParticle: nil),
            ])
        }
    }

    /// مُشْتَقّ is both the ism fāʿil and the ism mafʿūl of اِشْتَقَّ. Drawn as
    /// either, both are right, one pick answers it, either pick grades right and
    /// the maṣdar wrong, and the feedback names both. Its maṣdar, اِشْتِقَاق,
    /// has one right noun type.
    @Test func mushtaqqIsBothParticiples() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("شقق", .viii, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<24, asking: derivedKindQuestion(about:in:using:))
            .compactMap { $0 }
        let both = made.filter { $0.prompt == .derivedWord(text: "مُشْتَقّ", gloss: "to derive") }
        #expect(Set(both.compactMap(\.wordSpec.derivedNounType)) == [.ismFail, .ismMaful])
        let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)
        for question in both {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(Set(options.filter(\.isCorrect).map(\.key))
                    == [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)])
            #expect(Set(options.map(\.key)) == Set([.ismFail, .ismMaful, .masdar].map(OptionKey.derivedNounType)))
            #expect(grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect)
            #expect(grade(question, .choice(picked: [.derivedNounType(.ismMaful)]), answeredAt: answeredAt).isCorrect)
            #expect(!grade(question, .choice(picked: [.derivedNounType(.masdar)]), answeredAt: answeredAt).isCorrect)
            expectFeedback(question.feedback, word: "مُشْتَقّ", citation: "اِشْتَقَّ يَشْتَقُّ",
                           facts: [.root("شقق"), .formVIII, .ismFail, .ismMaful])
        }
        let masdar = made.filter { $0.wordSpec.derivedNounType == .masdar }
        #expect(!masdar.isEmpty)
        for question in masdar {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.derivedNounType(.masdar)])
            expectFeedback(question.feedback, word: "اِشْتِقَاق", citation: "اِشْتَقَّ يَشْتَقُّ",
                           facts: [.root("شقق"), .formVIII, .masdar])
        }
    }

    /// مَبِيع is the ism mafʿūl and the ism ẓarf of بَاعَ. Drawn as either, both are right.
    @Test func mabiIsTheReceiverAndThePlace() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("بيع", .i, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<24, asking: derivedKindQuestion(about:in:using:))
            .compactMap { $0 }.filter { $0.prompt == .derivedWord(text: "مَبِيع", gloss: "to sell") }
        #expect(Set(made.compactMap(\.wordSpec.derivedNounType)) == [.ismMaful, .ismZarf])
        for question in made {
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.count == 5)
            #expect(Set(options.filter(\.isCorrect).map(\.key))
                    == [.derivedNounType(.ismMaful), .derivedNounType(.ismZarf)])
        }
    }

    /// خَرَجَ takes no object, so it has no ism mafʿūl; the ism mafʿūl is still
    /// offered as a wrong noun type.
    @Test func aNounTypeTheVerbLacksIsStillOffered() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("خرج", .i, in: pool)
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedKindQuestion(about:in:using:))
        for question in made.compactMap({ $0 }) {
            #expect(question.wordSpec.derivedNounType != .ismMaful)
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.contains { $0.key == .derivedNounType(.ismMaful) && !$0.isCorrect })
        }
    }

    /// كَرُمَ with no maṣdar recorded, no object and its ism ẓarf left out has one noun, كَارِم. It is
    /// still asked which derivative it is: only a verb with no noun is not. No
    /// bundled root has one noun, so the test loads its own.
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
        let made = samples.questions(about: verb, in: pool, seeds: 0..<8, asking: derivedKindQuestion(about:in:using:))
        #expect(made.allSatisfy { $0 != nil })
        for question in made.compactMap({ $0 }) {
            #expect(question.prompt == .derivedWord(text: "كَارِم", gloss: "to be noble"))
            let options = try #require(DerivedQuestionSamples.oneTapOptions(of: question))
            #expect(options.filter(\.isCorrect).map(\.key) == [.derivedNounType(.ismFail)])
            #expect(options.count { !$0.isCorrect } == 4)
        }
    }

    /// Every verb in the widest pool, four seeds each: a verb is asked about
    /// exactly when it has a noun; the card shows the noun at the question's word
    /// spec; the options are the noun types its form has, the right ones every type the
    /// verb spells as that noun; and the wrong ones are as many as
    /// `ChoiceRule.derivedKind` allows.
    @Test func everyQuestionHoldsTogether() throws {
        let pool = samples.widestPool
        for verb in pool.candidates {
            let label = Comment(rawValue: "\(verb.root.key) \(verb.form.name)")
            let hasNouns = !pool.conjugation.derivedNouns(of: verb).isEmpty
            for made in samples.questions(about: verb, in: pool, seeds: 0..<4,
                                          asking: derivedKindQuestion(about:in:using:)) {
                #expect((made != nil) == hasNouns, label)
                guard let question = made else { continue }
                let nounType = try #require(question.wordSpec.derivedNounType, label)
                #expect(question.category == .derivedKind, label)
                #expect(question.wordSpec == WordSpec(root: verb.root, form: verb.form,
                                                      position: .derivedNoun(type: nounType)), label)
                let word = try #require(pool.conjugation.derivedNoun(verb.root, form: verb.form, type: nounType), label)
                let gloss = try #require(verb.root.forms[verb.form]?.quizMeaning, label)
                #expect(question.prompt == .derivedWord(text: word, gloss: gloss), label)
                guard case .choice(let selectionRule, let options) = question.response else {
                    Issue.record("not a choice, \(label.rawValue)")
                    continue
                }
                #expect(selectionRule == ChoiceRule.derivedKind.selectionRule, label)
                let offered: [DerivedNounType] = verb.form == .i
                    ? [.ismFail, .ismMaful, .masdar, .ismZarf, .ismAla] : [.ismFail, .ismMaful, .masdar]
                #expect(Set(options.map(\.key)) == Set(offered.map(OptionKey.derivedNounType)), label)
                let spelledAlike = pool.conjugation.derivedNouns(of: verb).filter { $0.word == word }
                #expect(Set(options.filter(\.isCorrect).map(\.key))
                        == Set(spelledAlike.map { OptionKey.derivedNounType($0.derivedNounType) }), label)
                #expect(spelledAlike.contains { $0.derivedNounType == nounType }, label)
                #expect(ChoiceRule.derivedKind.wrongOptionRange.contains(options.count { !$0.isCorrect }), label)
                #expect(options.allSatisfy { $0.wordSpec == nil && $0.governingParticle == nil }, label)
            }
        }
    }

    /// The entry asks about some verb of the pool.
    @Test func theEntryAsksAboutAVerbOfThePool() throws {
        let pool = samples.pool(verbTypes: [.salim], forms: [.i, .ii, .x])
        for seed: UInt64 in 0..<8 {
            var random = SeededRandomSource(seed: seed)
            let question = try #require(derivedKindQuestion(from: pool, using: &random))
            #expect(question.category == .derivedKind)
            #expect(pool.candidates.contains {
                $0.root.key == question.wordSpec.rootKey && $0.form == question.wordSpec.form
            })
        }
    }
}
