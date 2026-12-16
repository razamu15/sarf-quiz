// The Quiz model's answers, word for word: each chip's and option's label, each row's place and note, and every look before and after Check.

import SarfCore
import Testing
@testable import Awzan
@testable import SarfQuiz

/// A model over a run that asks only `question`.
///
/// Used by: the tests below.
@MainActor
private func modelAsking(_ question: Question) throws -> QuizModel {
    QuizModel(run: try QuizModelRuns.asking([question]), doerRowName: .pronoun)
}

/// The parse card's rows on screen, or the test fails.
///
/// Used by: the tests below.
@MainActor
private func rows(_ model: QuizModel) throws -> [QuizModel.ShownParseRow] {
    guard case .parse(let rows) = model.answerArea else { throw NotThatMode() }
    return rows
}

/// The choice question's options on screen, or the test fails.
///
/// Used by: the tests below.
@MainActor
private func options(_ model: QuizModel) throws -> [QuizModel.ShownOption] {
    guard case .choice(_, let options) = model.answerArea else { throw NotThatMode() }
    return options
}

/// The answer area was not in the mode the test expected. Used by: rows(_:), options(_:).
private struct NotThatMode: Error {}

@Suite("The Quiz model's answers") @MainActor
struct QuizModelAnswerAreaTests {
    // MARK: The parse card before Check

    /// Five rows in card order, each with its label, its note on a many-pick row, Iʿrāb under Tense, and each chip
    /// named as the glossary names its key.
    @Test func theParseRowsAsLabelled() throws {
        let rows = try rows(try modelAsking(try QuizModelQuestions.taNsuru()))
        #expect(rows.map(\.label) == ["Form", "Tense", "Iʿrāb", "Voice", "Pronoun"])
        #expect(rows.map(\.note) == [nil, nil, "select all that apply", "select all that apply", "select all that apply"])
        #expect(rows.map(\.level) == [.top, .top, .under, .top, .top])
        #expect(rows.map(\.picking) == [.one, .one, .many, .many, .many])
        #expect(rows.map { $0.chips.map(\.label) } == [
            [ChipLabel(numeral: "I", arabic: "مُجَرَّد"), ChipLabel(numeral: "III", arabic: "فَاعَلَ"),
             ChipLabel(numeral: "VIII", arabic: "اِفْتَعَلَ")],
            [ChipLabel(english: "past", arabic: "مَاضٍ"), ChipLabel(english: "present", arabic: "مُضَارِع"),
             ChipLabel(english: "command", arabic: "أَمْر")],
            [ChipLabel(english: "marfūʿ", arabic: "مَرْفُوع"), ChipLabel(english: "manṣūb", arabic: "مَنْصُوب"),
             ChipLabel(english: "majzūm", arabic: "مَجْزُوم"), ChipLabel(english: "mabnī", arabic: "مَبْنِيّ", note: "no iʿrāb")],
            [ChipLabel(english: "maʿrūf", arabic: "مَعْرُوف"), ChipLabel(english: "majhūl", arabic: "مَجْهُول")],
            [ChipLabel(english: "he", arabic: "هُوَ"), ChipLabel(english: "she", arabic: "هِيَ"),
             ChipLabel(english: "you (m)", arabic: "أَنْتَ"), ChipLabel(english: "you (f)", arabic: "أَنْتِ")],
        ])
        #expect(rows.allSatisfy { $0.isCorrect == nil })
    }

    /// A card of the present alone asks Iʿrāb with no Tense row above it, so Iʿrāb stands on its own.
    @Test func iRabWithNoTenseRowStandsOnItsOwn() throws {
        let rows = try rows(try modelAsking(try QuizModelQuestions.presentOnly()))
        #expect(rows.map(\.axis) == [.form, .mood])
        #expect(rows.map(\.level) == [.top, .top])
    }

    /// A tap shows as picked before Check: a one-pick row's tap replaces, a many-pick row's ticks and unticks.
    @Test func aPickShowsBeforeCheck() throws {
        let model = try modelAsking(try QuizModelQuestions.taNsuru())
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.form(.iii), in: .form)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        model.tapChip(.pronounSlot(.p2ms), in: .doer)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        let rows = try rows(model)
        #expect(rows[0].chips.map(\.state) == [.untouched, .picked, .untouched])
        #expect(rows[4].chips.map(\.state) == [.untouched, .untouched, .picked, .untouched])
        #expect(rows[1].chips.allSatisfy { $0.state == .untouched })
    }

    /// Check waits for a chip in every row, and a row unticked back to nothing makes it wait again.
    @Test func checkWaitsForEveryRow() throws {
        let model = try modelAsking(try QuizModelQuestions.taNsuru())
        #expect(model.checkButton == .disabled)
        model.tapChip(.form(.i), in: .form)
        model.tapChip(.tense(.mudari), in: .tense)
        model.tapChip(.irabState(.raf), in: .mood)
        model.tapChip(.voice(.malum), in: .voice)
        #expect(model.checkButton == .disabled)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        #expect(model.checkButton == .enabled)
        model.tapChip(.pronounSlot(.p3fs), in: .doer)
        #expect(model.checkButton == .disabled)
    }

    // MARK: The parse card after Check

    /// The doer row missed: she picked is correct, you (m) not picked is missed, the others at rest; every other
    /// row's right chip correct; the row's ✕ and the card scrolled to it.
    @Test func theDoerRowMissed() throws {
        let model = try modelAsking(try QuizModelQuestions.taNsuru())
        QuizModelAnswers.taNsuru(model, wrong: [.doer])
        let rows = try rows(model)
        #expect(rows.map(\.isCorrect) == [true, true, true, true, false])
        #expect(rows.map(\.verdict) == [.tick, .tick, .tick, .tick, .cross])
        #expect(rows[0].chips.map(\.state) == [.correct, .rest, .rest])
        #expect(rows[1].chips.map(\.state) == [.rest, .correct, .rest])
        #expect(rows[2].chips.map(\.state) == [.correct, .rest, .rest, .rest])
        #expect(rows[3].chips.map(\.state) == [.correct, .rest])
        #expect(rows[4].chips.map(\.state) == [.rest, .correct, .missed, .rest])
        #expect(model.firstMissedAxis == .doer)
        #expect(model.checkButton == .hidden)
    }

    /// Tense picked as past: past is wrong and present missed, and the card scrolls to Tense, the first missed row.
    @Test func aWrongPickAndAMissInOneRow() throws {
        let model = try modelAsking(try QuizModelQuestions.taNsuru())
        QuizModelAnswers.taNsuru(model, wrong: [.tense, .doer])
        let rows = try rows(model)
        #expect(rows[1].chips.map(\.state) == [.wrong, .missed, .rest])
        #expect(rows.map(\.isCorrect) == [true, false, true, true, false])
        #expect(model.firstMissedAxis == .tense)
    }

    /// Every row right: nothing missed, nothing to scroll to.
    @Test func everyRowRight() throws {
        let model = try modelAsking(try QuizModelQuestions.taNsuru())
        QuizModelAnswers.taNsuru(model, wrong: [])
        #expect(try rows(model).allSatisfy { $0.isCorrect == true })
        #expect(model.firstMissedAxis == nil)
    }

    // MARK: Choice questions

    /// A meaning question's options are Arabic alone, each with its particle, and the question has no Check.
    @Test func meaningOptionsAreArabicWithTheirParticles() throws {
        let model = try modelAsking(try QuizModelQuestions.tunsara(.one))
        let options = try options(model)
        #expect(options.map(\.english) == [nil, nil, nil, nil])
        #expect(options.map(\.arabic) == ["تَنْصُرْ", "نُصِرَتْ", "تُنْصَرَ", "تُنْصَرُ"])
        #expect(options.map(\.governingParticle) == ["لَمْ", nil, "لَنْ", nil])
        #expect(model.checkButton == .hidden)
    }

    /// On a one-pick question the tap answers: no Check, the answer is in, and the looks are graded.
    @Test func oneTapAnswers() throws {
        let model = try modelAsking(try QuizModelQuestions.tunsara(.one))
        model.tapOption(.word("نُصِرَتْ"))
        #expect(model.isChecked)
        #expect(model.run.answers.count == 1)
        #expect(try options(model).map(\.state) == [.rest, .wrong, .missed, .rest])
    }

    /// On a many-pick question a tap ticks and unticks, Check waits for a tick, and Check answers.
    @Test func manyPickIsAChecklist() throws {
        let model = try modelAsking(try QuizModelQuestions.tunsara(.many))
        guard case .choice(let picking, _) = model.answerArea else {
            Issue.record("not a choice")
            return
        }
        #expect(picking == .many)
        #expect(model.checkButton == .disabled)
        model.tapOption(.word("تُنْصَرَ"))
        #expect(!model.isChecked)
        #expect(try options(model).map(\.state) == [.untouched, .untouched, .picked, .untouched])
        #expect(model.checkButton == .enabled)
        model.tapOption(.word("تُنْصَرَ"))
        #expect(model.checkButton == .disabled)
        model.tapOption(.word("تُنْصَرَ"))
        model.check()
        #expect(try options(model).map(\.state) == [.rest, .rest, .correct, .rest])
    }

    /// A which-derivative option names the noun in Latin letters and in Arabic.
    @Test func whichNounOptionsNameTheNoun() throws {
        let options = try options(try modelAsking(try QuizModelQuestions.whichNoun()))
        #expect(options.map(\.english) == ["ism fāʿil", "ism mafʿūl", "maṣdar"])
        #expect(options.map(\.arabic) == ["اسْم فَاعِل", "اسْم مَفْعُول", "مَصْدَر"])
        #expect(options.map(\.governingParticle) == [nil, nil, nil])
    }

    /// A which-form option names the form by its numeral and its bāb.
    @Test func whichFormOptionsNameTheForm() throws {
        let options = try options(try modelAsking(try QuizModelQuestions.whichForm()))
        #expect(options.map(\.english) == ["Form II", "Form X", "Form IV"])
        #expect(options.map(\.arabic) == ["بَابُ التَّفْعِيل", "بَابُ الاسْتِفْعَال", "بَابُ الإِفْعَال"])
    }

    // MARK: A typed answer

    /// The field holds what is typed, as typed; Check waits for more than spaces; once checked it says whether the
    /// word was right.
    @Test func theAnswerFieldAndItsCheck() throws {
        let model = try modelAsking(try QuizModelQuestions.yansura())
        #expect(model.answerArea == .typed(text: "", isCorrect: nil))
        #expect(model.checkButton == .disabled)
        model.enterText("  ")
        #expect(model.checkButton == .disabled)
        model.enterText("يَنْصُرَ ")
        #expect(model.answerArea == .typed(text: "يَنْصُرَ ", isCorrect: nil))
        #expect(model.checkButton == .enabled)
        model.check()
        #expect(model.answerArea == .typed(text: "يَنْصُرَ ", isCorrect: true))
        #expect(model.checkButton == .hidden)
    }
}
