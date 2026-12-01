// Answering whatever question a Quiz model has on screen, right or wrong, the way a student taps it.

import Testing
@testable import Awzan
import SarfQuiz

/// Answers the question on screen through the model's own intents, so a test can
/// drive a seeded run whose questions it doesn't know in advance.
///
///     QuizModelAnswers.right(model)   every right option or chip, or the accepted word, then Check
///     QuizModelAnswers.wrong(model)   one wrong option; a parse card's first row wrong; a word cut short
///     QuizModelAnswers.taNsuru(model, wrong: [.doer])   تَنْصُرُ with she alone picked
///
/// Used by: QuizModelTests, QuizModelBarTests, QuizModelAnswerAreaTests, QuizModelSheetTests,
/// QuizModelFieldLetGoTests.
@MainActor
enum QuizModelAnswers {
    /// Picks every right option or chip, or types the accepted word, and checks.
    /// A one-pick question is checked by its tap.
    ///
    /// Used by: the tests of a right answer, and of going on to the next question.
    static func right(_ model: QuizModel) {
        switch model.run.currentQuestion.response {
        case .choice(let selectionRule, let options):
            for option in options where option.isCorrect { model.tapOption(option.key) }
            switch selectionRule {
            case .one:  break
            case .many: model.check()
            }
        case .typed(let acceptedWord):
            model.enterText(acceptedWord)
            model.check()
        case .parse(let rows):
            for row in rows {
                for key in row.correctKeys { model.tapChip(key, in: row.axis) }
            }
            model.check()
        }
    }

    /// Answers wrong in one place: the first wrong option alone; on a parse card the
    /// first row's first wrong chip, every other row right; a typed word with its
    /// last character, a mark or a letter, left off.
    ///
    /// Used by: the tests of a wrong answer, and eachQuestionShowsItsOwnCard, for every other question.
    static func wrong(_ model: QuizModel) throws {
        switch model.run.currentQuestion.response {
        case .choice(let selectionRule, let options):
            let wrongOption = try #require(options.first { !$0.isCorrect })
            model.tapOption(wrongOption.key)
            switch selectionRule {
            case .one:  break
            case .many: model.check()
            }
        case .typed(let acceptedWord):
            model.enterText(String(acceptedWord.unicodeScalars.dropLast()))
            model.check()
        case .parse(let rows):
            let firstRow = try #require(rows.first)
            let wrongChip = try #require(firstRow.options.first { !$0.isCorrect })
            model.tapChip(wrongChip.key, in: firstRow.axis)
            for row in rows.dropFirst() {
                for key in row.correctKeys { model.tapChip(key, in: row.axis) }
            }
            model.check()
        }
    }

    /// تَنْصُرُ's five rows picked right, then checked, except the rows in `wrong`:
    /// Tense picked as past, the doer as she alone.
    ///
    /// Used by: QuizModelAnswerAreaTests, QuizModelSheetTests, on QuizModelQuestions.taNsuru().
    static func taNsuru(_ model: QuizModel, wrong: Set<ParseAxis>) {
        model.tapChip(.form(.i), in: .form)
        model.tapChip(wrong.contains(.tense) ? .tense(.madi) : .tense(.mudari), in: .tense)
        model.tapChip(.irabState(.raf), in: .mood)
        model.tapChip(.voice(.malum), in: .voice)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        if !wrong.contains(.doer) { model.tapChip(.pronounSlot(.p2ms), in: .doer) }
        model.check()
    }
}
