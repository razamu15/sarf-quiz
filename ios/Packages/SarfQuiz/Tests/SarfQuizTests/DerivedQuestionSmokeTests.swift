// The derived-noun questions' assertions from web-prototype/test/smoke.mjs, ported as they are.
//
// Each check keeps its smoke.mjs message. Where the JS reads an option's English or Arabic label, this reads its
// key: an option saves no label, and a word option's key is the Arabic word itself.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("The derived-noun questions, as smoke.mjs checks them")
struct DerivedQuestionSmokeTests {
    private let samples: DerivedQuestionSamples

    init() throws {
        samples = try DerivedQuestionSamples()
    }

    /// A quiz of `count` questions from the pool the JS's `poolOf` makes, as the
    /// quiz stream deals them from a seeded source, as smoke.mjs's `buildQuiz`
    /// takes them; fewer if the pool runs dry.
    ///
    /// Used by: the tests below.
    private func buildQuiz(forms: Set<VerbForm>, verbTypes: Set<VerbType>, count: Int, seed: UInt64) -> [Question] {
        let pool = samples.pool(verbTypes: verbTypes, forms: forms)
        var stream = QuestionStream(random: SeededRandomSource(seed: seed))
        return (0..<count).compactMap { _ in stream.next(from: pool) }
    }

    /// The same rule fixes quiz type 3: one form ticked, and "which form is this
    /// derivative from?" already has its answer.
    @Test func aSingleFormQuizNeverAsksWhichForm() throws {
        let qs = buildQuiz(forms: [.i], verbTypes: [.salim], count: 20, seed: 1)
        #expect(qs.count == 20)
        #expect(qs.allSatisfy { $0.category != .derivedForm }, "a single-form derived quiz never asks which form")
    }

    /// Type 3: multiple choice, both shapes, Arabic-only options on the pick shape.
    @Test func multipleChoiceBothShapesArabicOnlyOnThePickShape() throws {
        let qs = buildQuiz(forms: [.i, .ii, .x], verbTypes: [.salim], count: 30, seed: 2)
        #expect(qs.count == 30 && qs.allSatisfy { DerivedQuestionSamples.oneTapOptions(of: $0) != nil },
                "derived questions are multiple choice")
        // The three shapes are told apart by CATEGORY now, not by matching prompt
        // prose — the category is the id of the rule that built the question.
        let picks = qs.filter { $0.category == .derivedPick }
        let names = qs.filter { $0.category == .derivedKind }
        #expect(!picks.isEmpty && !names.isEmpty, "derived interleaves both question shapes (3a + 3b)")
        let pickOptions = picks.map { DerivedQuestionSamples.oneTapOptions(of: $0) ?? [] }
        #expect(pickOptions.allSatisfy { options in
            options.allSatisfy { if case .word = $0.key { true } else { false } }
        }, "3a options carry no English — the label would name the answer")
        #expect(pickOptions.allSatisfy { Set($0.map(\.key)).count == $0.count },
                "3a options are distinct — no accidental second right answer")
        #expect(names.allSatisfy { DerivedQuestionSamples.oneTapOptions(of: $0)?.count == 3 },
                "3b asks which derivative out of the three kinds")
        let forms = qs.filter { $0.category == .derivedForm }
        #expect(forms.allSatisfy { DerivedQuestionSamples.oneTapOptions(of: $0)?.count(where: \.isCorrect) == 1 },
                "3b form question has exactly one answer")
        #expect(qs.allSatisfy { $0.wordSpec.derivedNounType != nil && $0.wordSpec.slot == nil },
                "a derived identity names its kind and pins no ṣīghah")
    }

    /// Which derivative, for a noun spelt as both participles. مُشْتَقّ is the ism
    /// fāʿil and the ism mafʿūl of اِشْتَقَّ, so either pick is right. It stays one
    /// pick: tick boxes would tell the student there are two answers.
    @Test func aNounSpeltAsBothParticiples() throws {
        let pool = samples.widestPool
        let verb = try samples.verb("شقق", .viii, in: pool)
        let qs = samples.questions(about: verb, in: pool, seeds: 0..<40, asking: derivedKindQuestion(about:in:using:))
            .compactMap { $0 }
        let both = qs.filter { $0.prompt == .derivedWord(text: "مُشْتَقّ", gloss: "to derive") }
        let masdar = qs.filter { $0.prompt == .derivedWord(text: "اِشْتِقَاق", gloss: "to derive") }
        let participles: Set<OptionKey> = [.derivedNounType(.ismFail), .derivedNounType(.ismMaful)]
        let answeredAt = Date(timeIntervalSince1970: 1_793_784_600)
        #expect(!both.isEmpty && both.allSatisfy { question in
            guard let options = DerivedQuestionSamples.oneTapOptions(of: question) else { return false }
            return Set(options.filter(\.isCorrect).map(\.key)) == participles && options.count == 3
        }, "مُشْتَقّ asks which derivative with both participles right, in one pick")
        #expect(both.allSatisfy { question in
            grade(question, .choice(picked: [.derivedNounType(.ismFail)]), answeredAt: answeredAt).isCorrect
                && grade(question, .choice(picked: [.derivedNounType(.ismMaful)]), answeredAt: answeredAt).isCorrect
                && !grade(question, .choice(picked: [.derivedNounType(.masdar)]), answeredAt: answeredAt).isCorrect
        }, "either participle grades right for مُشْتَقّ, the maṣdar wrong")
        #expect(both.allSatisfy {
            $0.feedback.facts == [.root("شقق"), .formVIII, .formIVerb("شَقَّ يَشُقُّ", "to split / to cleave"), .ismFail, .ismMaful]
        }, "the facts name both participles")
        #expect(!masdar.isEmpty && masdar.allSatisfy {
            DerivedQuestionSamples.oneTapOptions(of: $0)?.filter(\.isCorrect).map(\.key) == [.derivedNounType(.masdar)]
        }, "its maṣdar, اِشْتِقَاق, has one right kind")
    }

    // CHOICE: ⅙ and ½, not a seed's numbers, so each option can be worked out by hand.
    /// The order a derived maker draws its random numbers in: its noun type from
    /// the first, then the forms it picks from, shuffled from the last position
    /// down, then the options. Handed the same numbers, it offers the same
    /// options, which is what a replay of its numbers rests on. Each is handed ⅙,
    /// so it picks the first of three noun types, the ism fāʿil, then ½ for every
    /// shuffle.
    @Test func theOrderAMakerDrawsItsNumbersIn() throws {
        let firstOfThree: UInt32 = 0x2AAA_AAAB
        let half: UInt32 = 0x8000_0001
        let pool = samples.widestPool
        /// Whether the question's right option and wrong options are these.
        func offers(_ question: Question?, _ right: OptionKey, _ wrong: Set<OptionKey>) -> Bool {
            guard let question, let options = DerivedQuestionSamples.oneTapOptions(of: question) else { return false }
            return options.filter(\.isCorrect).map(\.key) == [right]
                && Set(options.filter { !$0.isCorrect }.map(\.key)) == wrong && options.count == wrong.count + 1
        }

        var pickRandom = ReplayedRandomNumbers([firstOfThree] + Array(repeating: half, count: 6))
        let pick = derivedPickQuestion(about: try samples.verb("خرج", .x, in: pool), in: pool, using: &pickRandom)
        #expect(pickRandom.used == 7 && !pickRandom.ranOut
                    && offers(pick, .word("مُسْتَخْرِج"), [.word("مُسْتَخْرَج"), .word("اِسْتِخْرَاج"), .word("خَارِج")]),
                "pick the derivative, handed ½ for each shuffle, offers Form I's خَارِج against مُسْتَخْرِج")

        var formRandom = ReplayedRandomNumbers([firstOfThree] + Array(repeating: half, count: 10))
        let form = derivedFormQuestion(about: try samples.verb("نصر", .i, in: pool), in: pool, using: &formRandom)
        #expect(formRandom.used == 11 && !formRandom.ranOut
                    && offers(form, .form(.i), [.form(.ii), .form(.iii), .form(.vii)]),
                "which form, handed ½ for each shuffle, offers II, III and VII against نَاصِر")
    }
}
