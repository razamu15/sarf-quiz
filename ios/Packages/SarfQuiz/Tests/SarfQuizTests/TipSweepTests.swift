// Every builder's questions, answered wrong as smoke.mjs answers them: each wrong answer gets a tip, no right one does.

import SarfCore
import Testing
@testable import SarfQuiz

/// The four plans `smoke.mjs`'s tip sweep drives, one of each quiz type. Every verb type in them is playable
/// under the shipped gate.
///
/// Used by: TipSweepTests.init.
private let sweptPlans: [QuizPlan] = [
    QuizPlan(quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul],
             moods: [.raf, .nasb, .jazm], forms: [.i, .ii, .iv, .viii, .x],
             verbTypes: [.salim, .mudaaf, .ajwafWaw, .naqisYa, .mithalWaw], length: .fixed(10)),
    QuizPlan(quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
             forms: [.i, .ii, .iv, .viii, .x], verbTypes: [.salim, .mudaaf], length: .fixed(10)),
    QuizPlan(quizType: .produce, tenses: [.madi, .mudari], voices: [.malum, .majhul], moods: [.raf, .nasb, .jazm],
             forms: [.i, .iv], verbTypes: [.salim, .naqisYa], length: .fixed(10)),
    QuizPlan(quizType: .fromMeaning, tenses: [.madi, .mudari], voices: [.malum, .majhul],
             moods: [.raf, .nasb, .jazm], forms: [.i, .ii], verbTypes: [.salim], length: .fixed(10)),
]

// CHOICE: the wrong ways are smoke.mjs's: each wrong chip alone in one row, the
// other rows right; each wrong option alone; one wrong word typed. A blank row is
// not a submission the screen can make, and a many-pick row's partial picks are
// left out, as the smoke leaves them.
/// Every wrong answer one question can be given, the way `smoke.mjs` gives them,
/// each graded.
///
///     تَنْصُرُ   form [III], the rest right · … · doer [he], the rest right
///     a choice    each wrong option alone
///     typed       خطأ
///
/// Used by: TipSweepTests.init.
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

/// The question answered right: every right option, every row's right chips, or the accepted word.
///
/// Used by: TipSweepTests.init.
private func rightAnswer(to question: Question) -> Answer {
    let answeredAt = QuizRunSamples.nineThirty
    switch question.response {
    case .parse(let rows):
        return grade(question, .parse(picked: rightPicks(for: rows)), answeredAt: answeredAt)
    case .choice(_, let options):
        return grade(question, .choice(picked: Set(options.filter(\.isCorrect).map(\.key))), answeredAt: answeredAt)
    case .typed(let acceptedWord):
        return grade(question, .typed(text: acceptedWord), answeredAt: answeredAt)
    }
}

@Suite("Every wrong answer gets a tip")
struct TipSweepTests {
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

    /// Each wrong answer `smoke.mjs` gives gets at least one tip. Part-right picks on a many-pick row are not swept.
    @Test func everyWrongAnswerGetsATip() {
        for question in questions {
            for answer in everyWrongAnswer(to: question) {
                #expect(!answer.isCorrect)
                #expect(!Tip.shown(for: answer).isEmpty,
                        "no tip for \(question.category) \(question.wordSpec.rootKey) given \(answer.given)")
            }
        }
    }

    /// No tip follows a right answer.
    @Test func noTipFollowsARightAnswer() {
        for question in questions {
            let answer = rightAnswer(to: question)
            #expect(answer.isCorrect)
            #expect(Tip.shown(for: answer).isEmpty, "a tip after a right \(question.category) answer")
        }
    }

    /// The tips are a function of the answer: asked twice, they are the same.
    @Test func theTipsAreTheSameAskedTwice() {
        for question in questions {
            for answer in everyWrongAnswer(to: question) {
                #expect(Tip.shown(for: answer) == Tip.shown(for: answer))
            }
        }
    }

    /// Every category a verdict counts in fires a tip on some real wrong answer.
    @Test func everyCategoryFiresATip() {
        let fired = Set(questions.flatMap(everyWrongAnswer(to:)).flatMap(Tip.shown(for:)).map(\.category))
        #expect(fired == Set(JudgementCategory.allCases))
    }
}
