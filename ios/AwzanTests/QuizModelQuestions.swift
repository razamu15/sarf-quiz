// Questions written out by hand for the Quiz model's tests, so each label, look and sentence can be checked word for word.
//
// The words are real cells and derived nouns of نصر and خرج. The options and the
// feedback are written by hand, as a builder would make them.

import Foundation
import SarfCore
import Testing
// CHOICE: SarfQuiz's internal inits, reached through @testable import, so each
// question is a typed value.
@testable import SarfQuiz

/// One question of each shape the model has to draw, written out so every expected
/// value can be stated exactly.
///
///     taNsuru()        تَنْصُرُ on a parse card: five rows, she and you (m) both right
///     presentOnly()    a card of the present alone: Iʿrāb with no Tense row
///     yansura()        write يَنْصُرَ
///     yastakhriju()    write يَسْتَخْرِجُ, a Form X word in a chart
///     tunsara(.one)    “she will not be helped”, four options, two with a particle
///     whichNoun()      مُسْتَخْرَج, which derivative
///     whichForm()      مُسْتَخْرَج, which form
///
/// Used by: QuizModelAnswerAreaTests, QuizModelSheetTests.
@MainActor
enum QuizModelQuestions {
    // FUTURE FIX, one test word-spec maker: QuizPromptWords.wordSpec and
    // HistoryContainer.wordSpec make a word spec the same way. This one reads the
    // lexicon QuizModelRuns has already loaded.
    /// A word of a root in the bundled lexicon, or the test fails.
    ///
    /// Used by: the questions below.
    static func wordSpec(_ rootKey: String, _ form: VerbForm, _ position: WordPosition) throws -> WordSpec {
        let root = try #require(try QuizModelRuns.lexicon().root(forKey: rootKey), "\(rootKey) is not in the lexicon")
        return WordSpec(root: root, form: form, position: position)
    }

    /// A cell of نصر in Form I.
    ///
    /// Used by: the questions below.
    static func nasara(_ tense: Tense, _ voice: Voice, _ mood: Mood?, _ slot: PronounSlot) throws -> WordSpec {
        let shape = try #require(ChartShape(tense: tense, voice: voice, mood: mood))
        return try wordSpec("نصر", .i, .chartCell(shape: shape, slot: slot))
    }

    /// A chip, a noun type or a form: an option with no word of its own.
    ///
    /// Used by: the questions below.
    static func option(_ key: OptionKey, _ isCorrect: Bool) -> AnswerOption {
        AnswerOption(key: key, wordSpec: nil, isCorrect: isCorrect, governingParticle: nil)
    }

    /// تَنْصُرُ on a parse card: Form I · present · marfūʿ · active · she, or you (m).
    /// Its five rows in card order; the doer row has two right chips.
    ///
    /// Used by: QuizModelAnswerAreaTests, QuizModelSheetTests.
    static func taNsuru() throws -> Question {
        Question(
            category: .parse,
            wordSpec: try nasara(.mudari, .malum, .raf, .p3fs),
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .form, selectionRule: .one, options: [
                    option(.form(.i), true), option(.form(.iii), false), option(.form(.viii), false),
                ]),
                AxisRow(axis: .tense, selectionRule: .one, options: [
                    option(.tense(.madi), false), option(.tense(.mudari), true), option(.tense(.amr), false),
                ]),
                AxisRow(axis: .mood, selectionRule: .many, options: [
                    option(.irabState(.raf), true), option(.irabState(.nasb), false),
                    option(.irabState(.jazm), false), option(.irabState(.mabni), false),
                ]),
                AxisRow(axis: .voice, selectionRule: .many, options: [
                    option(.voice(.malum), true), option(.voice(.majhul), false),
                ]),
                AxisRow(axis: .doer, selectionRule: .many, options: [
                    option(.pronounSlot(.p3ms), false), option(.pronounSlot(.p3fs), true),
                    option(.pronounSlot(.p2ms), true), option(.pronounSlot(.p2fs), false),
                ]),
            ]),
            feedback: Feedback(
                readings: ["she helps / will help", "you (m) help / will help"],
                word: "تَنْصُرُ", citation: "نَصَرَ يَنْصُرُ",
                facts: [.formI, .present, .maruf, .marfu, .she, .fathaDamma],
                notes: ["One written form, several readings: who the doer can be."]))
    }

    /// يَنْصُرَ on a card of the present alone: Form, Iʿrāb and the doer, with no Tense
    /// row and its doer row dropped for the session.
    ///
    /// Used by: QuizModelAnswerAreaTests (Iʿrāb stands on its own), QuizModelSheetTests (the drawn
    /// cell alone is outlined).
    static func presentOnly() throws -> Question {
        Question(
            category: .parse,
            wordSpec: try nasara(.mudari, .malum, .nasb, .p3ms),
            prompt: .word(text: "يَنْصُرَ", gloss: "to help"),
            response: .parse(rows: [
                AxisRow(axis: .form, selectionRule: .one, options: [
                    option(.form(.i), true), option(.form(.x), false),
                ]),
                AxisRow(axis: .mood, selectionRule: .many, options: [
                    option(.irabState(.raf), false), option(.irabState(.nasb), true),
                    option(.irabState(.mabni), false),
                ]),
            ]),
            feedback: Feedback(readings: ["he will not help"],
                               word: "يَنْصُرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .present, .maruf, .mansub, .he], notes: []))
    }

    /// Write يَنْصُرَ: Form I, present active manṣūb, he.
    ///
    /// Used by: QuizModelAnswerAreaTests (the answer field), QuizModelSheetTests (the typed miss).
    static func yansura() throws -> Question {
        Question(
            category: .produce,
            wordSpec: try nasara(.mudari, .malum, .nasb, .p3ms),
            prompt: .spec(gloss: "to help"),
            response: .typed(acceptedWord: "يَنْصُرَ"),
            feedback: Feedback(readings: ["he will not help"], word: "يَنْصُرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .meaning("to help")], notes: []))
    }

    /// Write يَسْتَخْرِجُ: Form X of خرج, present active marfūʿ, he.
    ///
    /// Used by: QuizModelSheetTests (the chart's label names its form).
    static func yastakhriju() throws -> Question {
        let shape = try #require(ChartShape(tense: .mudari, voice: .malum, mood: .raf))
        return Question(
            category: .produce,
            wordSpec: try wordSpec("خرج", .x, .chartCell(shape: shape, slot: .p3ms)),
            prompt: .spec(gloss: "to extract"),
            response: .typed(acceptedWord: "يَسْتَخْرِجُ"),
            feedback: Feedback(readings: ["he extracts / will extract"],
                               word: "يَسْتَخْرِجُ", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .meaning("to extract")], notes: []))
    }

    /// “she will not be helped”: لَنْ تُنْصَرَ, among three near misses, two of the
    /// four with a particle. `selectionRule` lets a test ask it as a checklist.
    ///
    /// Used by: QuizModelAnswerAreaTests, QuizModelSheetTests.
    static func tunsara(_ selectionRule: SelectionRule) throws -> Question {
        let drawn = try nasara(.mudari, .majhul, .nasb, .p3fs)
        return Question(
            category: .fromMeaning,
            wordSpec: drawn,
            prompt: .meaning(reading: "she will not be helped"),
            response: .choice(selectionRule: selectionRule, options: [
                AnswerOption(key: .word("تَنْصُرْ"), wordSpec: try nasara(.mudari, .malum, .jazm, .p3fs),
                             isCorrect: false, governingParticle: "لَمْ"),
                AnswerOption(key: .word("نُصِرَتْ"), wordSpec: try nasara(.madi, .majhul, nil, .p3fs),
                             isCorrect: false, governingParticle: nil),
                AnswerOption(key: .word("تُنْصَرَ"), wordSpec: drawn, isCorrect: true, governingParticle: "لَنْ"),
                AnswerOption(key: .word("تُنْصَرُ"), wordSpec: try nasara(.mudari, .majhul, .raf, .p3fs),
                             isCorrect: false, governingParticle: nil),
            ]),
            feedback: Feedback(readings: ["she will not be helped"],
                               word: "تُنْصَرَ", citation: "نَصَرَ يَنْصُرُ",
                               facts: [.formI, .present, FeedbackFact(.voice, arabic: "مَجْهُول", english: "majhūl"), .mansub, .she],
                               notes: ["As in لَنْ تُنْصَرَ — لَنْ negates the future."]))
    }

    /// مُسْتَخْرَج, which derivative it is: ism mafʿūl.
    ///
    /// Used by: QuizModelAnswerAreaTests, QuizModelSheetTests.
    static func whichNoun() throws -> Question {
        Question(
            category: .derivedKind,
            wordSpec: try wordSpec("خرج", .x, .derivedNoun(type: .ismMaful)),
            prompt: .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                option(.derivedNounType(.ismFail), false), option(.derivedNounType(.ismMaful), true),
                option(.derivedNounType(.masdar), false),
            ]),
            feedback: Feedback(readings: [], word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
    }

    /// مُسْتَخْرَج, which form it is from: Form X.
    ///
    /// Used by: QuizModelAnswerAreaTests.
    static func whichForm() throws -> Question {
        Question(
            category: .derivedForm,
            wordSpec: try wordSpec("خرج", .x, .derivedNoun(type: .ismMaful)),
            prompt: .derivedWord(text: "مُسْتَخْرَج", gloss: "to extract"),
            response: .choice(selectionRule: .one, options: [
                option(.form(.ii), false), option(.form(.x), true), option(.form(.iv), false),
            ]),
            feedback: Feedback(readings: [], word: "مُسْتَخْرَج", citation: "اِسْتَخْرَجَ يَسْتَخْرِجُ",
                               facts: [.formX, .ismMaful], notes: []))
    }
}
