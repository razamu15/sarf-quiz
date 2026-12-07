// Answers built by hand, one for each kind of question, and a finished run made of them, for the Results model's tests.
//
// The words are real cells and derived nouns of نصر and خرج. The options and the
// feedback are written by hand: they stand in for what the builders and grade() make.

import Foundation
import SarfCore
import Testing
// CHOICE: SarfQuiz's internal inits, reached through @testable import, so a test
// names each answer's word, options and verdicts outright.
@testable import SarfQuiz

/// 21:30:00 UTC on 4 Nov 2026, when every hand-built answer was given.
private let nineThirty = Date(timeIntervalSince1970: 1_793_827_800)

/// Questions of every kind, answered right or wrong, and a finished run that
/// holds them.
///
/// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsWordingTests,
/// ResultsStreakTests, ResultsSaidTests.
@MainActor
enum ResultsAnswers {
    /// A word of a root in the bundled lexicon, or the test fails.
    ///
    /// Used by: the questions below.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) throws -> WordSpec {
        let root = try #require(try LexiconService.load().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return WordSpec(root: root, form: form, position: position)
    }

    /// An option with no word of its own: a chip, a noun type or a form.
    ///
    /// Used by: the questions below, ResultsMissTests.
    static func chip(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, wordSpec: nil, isCorrect: isCorrect, governingParticle: nil)
    }

    /// A word option, with the word it was made from, as the builders keep it, and the
    /// particle a meaning option prints before it.
    ///
    /// Used by: the questions below, ResultsMissTests.
    static func wordOption(_ word: String, _ isCorrect: Bool, particle: String? = nil,
                           madeFrom wordSpec: WordSpec) -> AnswerOption {
        AnswerOption(key: .word(word), wordSpec: wordSpec, isCorrect: isCorrect, governingParticle: particle)
    }

    /// يَنْصُرُ in one mood: Form I, present active, he.
    ///
    /// Used by: meaningCard(governed:), ResultsMissTests.
    static func yansuru(_ mood: Mood) throws -> WordSpec {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
        return try wordSpec("نصر", .i, .chartCell(shape: shape, slot: .p3ms))
    }

    /// One derived noun of اِسْتَخْرَجَ.
    ///
    /// Used by: pickTheDoerNounCard().
    static func istakhraja(_ type: DerivedNounType) throws -> WordSpec {
        try wordSpec("خرج", .x, .derivedNoun(type: type))
    }

    // MARK: Questions

    /// A parse card for a word of نصر, in Form I unless `form` says another, with
    /// a tense row and a doer row. The doer row offers he, she, you (m) and you
    /// (f), then any other right slot.
    ///
    ///     تَنْصُرُ   tense: past · present ✓ · command   doer: he · she ✓ · you (m) ✓ · you (f)
    ///
    /// Used by: taNsuruCard(), ResultsVocabularyTests.
    static func parseCard(_ text: String, form: VerbForm = .i, shape: ChartShape, slot: PronounSlot,
                          readings: [String], rightTense: Tense, rightSlots: Set<PronounSlot>) throws -> Question {
        let offeredSlots: [PronounSlot] = [.p3ms, .p3fs, .p2ms, .p2fs]
        let doerChips = offeredSlots + PronounSlot.allCases.filter { rightSlots.contains($0) && !offeredSlots.contains($0) }
        return Question(
            category: .parse,
            wordSpec: try wordSpec("نصر", form, .chartCell(shape: shape, slot: slot)),
            prompt: .word(text: text, gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .tense, selectionRule: .one, options: Tense.allCases.map {
                    chip(.tense($0), $0 == rightTense)
                }),
                AxisRow(axis: .doer, selectionRule: .many, options: doerChips.map {
                    chip(.pronounSlot($0), rightSlots.contains($0))
                }),
            ]),
            feedback: Feedback(readings: readings, word: text, citation: "نَصَرَ يَنْصُرُ", facts: [], notes: []))
    }

    /// تَنْصُرُ on a parse card: present, she or you (m), read both ways.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsWordingTests,
    /// ResultsStreakTests, ResultsSaidTests.
    static func taNsuruCard() throws -> Question {
        try parseCard("تَنْصُرُ", shape: .mudariMalumRaf, slot: .p3fs,
                      readings: ["she helps / will help", "you (m) help / will help"],
                      rightTense: .mudari, rightSlots: [.p3fs, .p2ms])
    }

    /// مُسْتَخْرَج, which derivative it is: the ism mafʿūl.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsSaidTests.
    static func whichNounCard(readings: [String] = ["extracted"]) throws -> Question {
        Question(
            category: .derivedKind,
            wordSpec: try wordSpec("خرج", .x, .derivedNoun(type: .ismMaful)),
            prompt: .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                chip(.derivedNounType(.ismFail), false), chip(.derivedNounType(.ismMaful), true),
                chip(.derivedNounType(.masdar), false),
            ]),
            feedback: Feedback(readings: readings, word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
    }

    /// The ism fāʿil of اِسْتَخْرَجَ, picked from three words.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests.
    static func pickTheDoerNounCard() throws -> Question {
        Question(
            category: .derivedPick,
            wordSpec: try wordSpec("خرج", .x, .derivedNoun(type: .ismFail)),
            prompt: .derivedRequest(verb: "اِسْتَخْرَجَ", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                wordOption("مُسْتَخْرَج", false, madeFrom: try istakhraja(.ismMaful)),
                wordOption("مُسْتَخْرِج", true, madeFrom: try istakhraja(.ismFail)),
                wordOption("اِسْتِخْرَاج", false, madeFrom: try istakhraja(.masdar)),
            ]),
            feedback: Feedback(readings: ["one who extracts"], word: "مُسْتَخْرِج",
                               citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ", facts: [.formX, .ismFail], notes: []))
    }

    /// مُسْتَخْرَج, which form it is from: Form X.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsSaidTests.
    static func whichFormCard() throws -> Question {
        Question(
            category: .derivedForm,
            wordSpec: try wordSpec("خرج", .x, .derivedNoun(type: .ismMaful)),
            prompt: .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                chip(.form(.iv), false), chip(.form(.x), true), chip(.form(.i), false),
            ]),
            feedback: Feedback(readings: ["extracted"], word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
    }

    /// "he did not help": the right verb behind لَمْ, or with `governed` false,
    /// "he helps", whose right verb stands bare.
    ///
    /// Used by: ResultsMissTests, ResultsVocabularyTests, ResultsSaidTests.
    static func meaningCard(governed: Bool = true) throws -> Question {
        let mood: Mood = governed ? .jazm : .raf
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: mood))
        let reading = governed ? "he did not help" : "he helps / will help"
        let lam = wordOption("يَنْصُرْ", governed, particle: "لَمْ", madeFrom: try yansuru(.jazm))
        let lan = wordOption("يَنْصُرَ", false, particle: "لَنْ", madeFrom: try yansuru(.nasb))
        let bare = wordOption("يَنْصُرُ", !governed, madeFrom: try yansuru(.raf))
        let options = governed ? [lam, lan, bare] : [bare, lan, lam]
        return Question(
            category: .fromMeaning,
            wordSpec: try wordSpec("نصر", .i, .chartCell(shape: shape, slot: .p3ms)),
            prompt: .meaning(reading: reading),
            response: .choice(selectionRule: .one, options: options),
            feedback: Feedback(readings: [reading], word: "نَصَرَ", citation: "نَصَرَ يَنْصُرُ", facts: [.formI], notes: []))
    }

    /// Write يَنْصُرَ: Form I, present active manṣūb, he.
    ///
    /// Used by: written(right:).
    static func writeCard() throws -> Question {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb))
        return Question(
            category: .produce,
            wordSpec: try wordSpec("نصر", .i, .chartCell(shape: shape, slot: .p3ms)),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "يَنْصُرَ"),
            feedback: Feedback(readings: ["he will not help"], word: "يَنْصُرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .meaning("to help")], notes: []))
    }

    // MARK: Answers

    /// A parse card answered with the rows in `wrong` wrong. A right row picked
    /// its right chips. A wrong tense picked past; a wrong doer only she.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsWordingTests,
    /// ResultsStreakTests, ResultsSaidTests.
    static func parse(_ question: Question, wrong: Set<ParseAxis> = []) -> Answer {
        guard case .parse(let rows) = question.response else { preconditionFailure("a parse card has rows") }
        let judgements = rows.map { row in
            let isCorrect = !wrong.contains(row.axis)
            let picked: [OptionKey]
            switch (isCorrect, row.axis) {
            case (true, _):       picked = row.correctKeys
            case (false, .doer):  picked = [.pronounSlot(.p3fs)]
            case (false, _):      picked = [.tense(.madi)]
            }
            return AxisJudgement(axis: row.axis, picked: picked, isCorrect: isCorrect)
        }
        return Answer(question: question, given: .parse(rows: judgements), isCorrect: wrong.isEmpty,
                      answeredAt: nineThirty)
    }

    /// A choice question answered with `picked`, judged by whether it is the
    /// right option.
    ///
    /// Used by: choice(_:right:), ResultsMissTests, ResultsSaidTests.
    static func choice(_ question: Question, picked: OptionKey) -> Answer {
        guard case .choice(_, let options) = question.response else { preconditionFailure("a choice question") }
        let isCorrect = options.first { $0.key == picked }?.isCorrect == true
        return Answer(question: question, given: .choice(picked: [picked]), isCorrect: isCorrect,
                      answeredAt: nineThirty)
    }

    /// A choice question answered right, or with its first wrong option.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests.
    static func choice(_ question: Question, right: Bool) throws -> Answer {
        guard case .choice(_, let options) = question.response else { preconditionFailure("a choice question") }
        let picked = try #require(options.first { $0.isCorrect == right })
        return choice(question, picked: picked.key)
    }

    /// Write يَنْصُرَ answered right, or as يَنْصُرُ, whose last vowel is wrong.
    ///
    /// Used by: ResultsMissTests, ResultsSaidTests.
    static func written(right: Bool) throws -> Answer {
        let given: GivenAnswer = right ? .typed(text: "يَنْصُرَ", divergeAt: nil) : .typed(text: "يَنْصُرُ", divergeAt: 3)
        return Answer(question: try writeCard(), given: given, isCorrect: right, answeredAt: nineThirty)
    }

    /// Write يَنْصُرَ answered as `typed`, which first differs from it at `divergeAt`.
    ///
    /// Used by: ResultsMissCardTests, ResultsMissTests.
    static func written(as typed: String, divergeAt: Int) throws -> Answer {
        Answer(question: try writeCard(), given: .typed(text: typed, divergeAt: divergeAt), isCorrect: false,
               answeredAt: nineThirty)
    }

    // MARK: A finished run

    /// A run that asked `answers`' questions, answered them, and ended. Its pool
    /// is a small one of `quizType`'s: Results reads only its plan's quiz type.
    ///
    /// Used by: ResultsMissTests, ResultsByQuestionTests, ResultsVocabularyTests, ResultsWordingTests,
    /// ResultsStreakTests, ResultsSaidTests.
    static func finishedRun(of answers: [Answer], quizType: QuizType,
                            as sessionKind: SessionKind = .custom) throws -> QuizRun {
        let last = try #require(answers.last, "a hand-built run has an answer")
        let plan = QuizPlan(quizType: quizType, tenses: [.madi], voices: [.malum], moods: [.raf],
                            forms: [.i], verbTypes: [.salim], length: .fixed(answers.count))
        let pool = WordPool(plan: plan, lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
        return QuizRun(sessionKind: sessionKind, pool: pool, source: .given, questions: answers.map(\.question),
                       currentIndex: answers.count - 1, submission: Submission(blankFor: last.question.response),
                       answers: answers, endedAt: nineThirty, recorder: NoHistoryRecorder(), now: { nineThirty })
    }
}
