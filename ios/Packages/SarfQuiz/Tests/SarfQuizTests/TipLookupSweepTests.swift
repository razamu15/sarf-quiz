// Every builder's questions answered right and wrong, part right included, as smoke.mjs does, and their tips looked up.

import SarfCore
import Testing
@testable import SarfQuiz

/// The four plans `smoke.mjs`'s tip sweep drives, one of each quiz type. Every verb type in them is playable
/// under the shipped gate.
///
/// Used by: TipLookupSweepTests.init.
private let sweptPlans: [QuizPlan] = [
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
             moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .iv, .viii, .x],
             verbTypes: [.salim, .mudaaf, .ajwafWaw, .naqisYa, .mithalWaw], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
             forms: [.i, .ii, .iv, .viii, .x], verbTypes: [.salim, .mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .produce, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
             forms: [.i, .iv], verbTypes: [.salim, .naqisYa], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
    QuizPlan(quizType: .fromMeaning, tenses: [.madi, .mudari], voices: [.malum, .majhul],
             moods: [.raf, .nasb, .jazm], forms: [.i, .ii], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)),
]

// CHOICE: the wrong ways are smoke.mjs's: each wrong chip alone in one row, the
// other rows right; each wrong option alone; one wrong word typed. A blank row is
// not a submission the screen can make. A many-pick row answered part right is
// swept by the two functions after this one, as the smoke sweeps it.
/// Every wrong answer one question can be given, the way `smoke.mjs` gives them,
/// each graded.
///
///     تَنْصُرُ   form [III], the rest right · … · doer [he], the rest right
///     a choice    each wrong option alone
///     typed       خطأ
///
/// Used by: TipLookupSweepTests.
private func everyWrongAnswer(to question: Question) -> [Answer] {
    let answeredAt = QuizRunSamples.nineThirty
    switch question.response {
    case .parse(let rows):
        let right = rightPicks(for: rows)
        return rows.flatMap { row in
            row.options.filter { !$0.isCorrect }.map { option in
                var picked = right
                picked[row.axis] = [option.key]
                return grade(question, .parse(picked: picked), answeredAt: answeredAt)
            }
        }
    case .choice(_, let options):
        return options.filter { !$0.isCorrect }.map { option in
            grade(question, .choice(picked: [option.key]), answeredAt: answeredAt)
        }
    case .typed:
        return [grade(question, .typed(text: "خطأ"), answeredAt: answeredAt)]
    }
}

/// A parse card's many-pick rows, each answered with its right chips and one wrong chip beside them, the other
/// rows right, each graded. None for a choice or typed question.
///
///     تَنْصُرُ   mood [raf, nasb] · mood [raf, jazm] · mood [raf, mabni] · voice [malum, majhul] · doer …
///
/// Used by: TipLookupSweepTests.
private func answersWithAWrongChipBesideTheRightOnes(to question: Question) -> [Answer] {
    guard case .parse(let rows) = question.response else { return [] }
    let right = rightPicks(for: rows)
    return rows.filter { $0.selectionRule == .many }.flatMap { row in
        row.options.filter { !$0.isCorrect }.map { option in
            var picked = right
            picked[row.axis, default: []].insert(option.key)
            return grade(question, .parse(picked: picked), answeredAt: QuizRunSamples.nineThirty)
        }
    }
}

/// A parse card's many-pick rows with several right chips, each answered with one of them left out, the other
/// rows right, each graded. None for a choice or typed question.
///
///     يُرْمَى   mood [nasb] · mood [raf]
///
/// Used by: TipLookupSweepTests.
private func answersWithARightChipLeftOut(to question: Question) -> [Answer] {
    guard case .parse(let rows) = question.response else { return [] }
    let right = rightPicks(for: rows)
    return rows.filter { $0.selectionRule == .many && $0.correctKeys.count > 1 }.flatMap { row in
        row.correctKeys.map { key in
            var picked = right
            picked[row.axis]?.remove(key)
            return grade(question, .parse(picked: picked), answeredAt: QuizRunSamples.nineThirty)
        }
    }
}

// CHOICE: a one-pick choice is answered right once per right option, so each of
// مُشْتَقّ's two participles is swept, not only the first.
/// Every way the question can be answered right, each graded: a one-pick choice
/// by each right option alone, tick boxes by every right option at once, every
/// row's right chips, or the accepted word.
///
///     مُشْتَقّ   [ism fāʿil] · [ism mafʿūl]
///
/// Used by: TipLookupSweepTests.noTipFollowsARightAnswer.
private func everyRightAnswer(to question: Question) -> [Answer] {
    let answeredAt = QuizRunSamples.nineThirty
    switch question.response {
    case .parse(let rows):
        return [grade(question, .parse(picked: rightPicks(for: rows)), answeredAt: answeredAt)]
    case .choice(.one, let options):
        return options.filter(\.isCorrect).map { option in
            grade(question, .choice(picked: [option.key]), answeredAt: answeredAt)
        }
    case .choice(.many, let options):
        return [grade(question, .choice(picked: Set(options.filter(\.isCorrect).map(\.key))), answeredAt: answeredAt)]
    case .typed(let acceptedWord):
        return [grade(question, .typed(text: acceptedWord), answeredAt: answeredAt)]
    }
}

@Suite("The tip lookup on a real stream's answers")
struct TipLookupSweepTests {
    /// Up to 300 questions from a seeded stream of each plan, as `smoke.mjs` draws them.
    private let questions: [Question]

    init() throws {
        var questions: [Question] = []
        for plan in sweptPlans {
            let pool = try RunPools.walked(plan)
            var stream = QuestionStream(random: SeededRandomSource(seed: 31))
            var drawn: [Question] = []
            while drawn.count < 300, let question = stream.next(from: pool) { drawn.append(question) }
            questions += drawn
        }
        self.questions = questions
    }

    /// The sweep drives a real stream: every builder asks, and well over 500 wrong answers are given.
    @Test func theSweepDrivesARealStream() {
        #expect(Set(questions.map(\.category)) == Set(QuestionCategory.allCases))
        #expect(questions.flatMap(everyWrongAnswer(to:)).count > 500)
    }

    /// Every wrong answer is graded wrong, and its tips are the same asked twice. Every row's table is read on a
    /// real miss here, so a table asking the wrong test of a verdict stops this test.
    @Test func everyWrongAnswersTipsAreTheSameAskedTwice() {
        for question in questions {
            let answers = everyWrongAnswer(to: question) + answersWithAWrongChipBesideTheRightOnes(to: question)
                + answersWithARightChipLeftOut(to: question)
            for answer in answers {
                #expect(!answer.isCorrect, "a wrong \(question.category) answer graded right, given \(answer.given)")
                #expect(Tip.forEachMissedRow(of: answer) == Tip.forEachMissedRow(of: answer))
            }
        }
    }

    /// Every right answer is graded right and gets no tip.
    @Test func noTipFollowsARightAnswer() {
        for question in questions {
            for answer in everyRightAnswer(to: question) {
                #expect(answer.isCorrect, "a right \(question.category) answer graded wrong, given \(answer.given)")
                #expect(Tip.forEachMissedRow(of: answer).isEmpty, "a tip after a right \(question.category) answer")
            }
        }
    }
}
