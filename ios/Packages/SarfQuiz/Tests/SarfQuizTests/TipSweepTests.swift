// Every builder's questions answered wrong, part right included, as smoke.mjs does: each gets a tip, a right one none.

import SarfCore
import Testing
@testable import SarfQuiz

/// The four plans `smoke.mjs`'s tip sweep drives, one of each quiz type. Every verb type in them is playable
/// under the shipped gate.
///
/// Used by: TipSweepTests.init; TipSweepTests.noTipFollowsEitherParticipleOfMushtaqq, for the derived plan's pool.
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
// not a submission the screen can make. A many-pick row answered part right is
// swept by the two functions after this one, as the smoke sweeps it.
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

/// A parse card's many-pick rows, each answered with its right chips and one wrong chip beside them, the other
/// rows right, each graded. None for a choice or typed question.
///
///     تَنْصُرُ   mood [raf, nasb] · mood [raf, jazm] · mood [raf, mabni] · voice [malum, majhul] · doer …
///
/// Used by: TipSweepTests.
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
/// Used by: TipSweepTests.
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
/// Used by: TipSweepTests.noTipFollowsARightAnswer and
/// TipSweepTests.noTipFollowsEitherParticipleOfMushtaqq.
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

    /// Each wrong answer `smoke.mjs` gives, one wrong chip alone in a row, gets at least one tip, but for the
    /// Voice rows left without one on purpose. The part-right picks are the next two tests.
    @Test func everyWrongAnswerGetsATip() {
        for question in questions {
            for answer in everyWrongAnswer(to: question) where !Self.isAVoiceRowLeftWithoutATip(answer) {
                #expect(!answer.isCorrect)
                #expect(!Tip.shown(for: answer).isEmpty,
                        "no tip for \(question.category) \(question.wordSpec.rootKey) given \(answer.given)")
            }
        }
    }

    /// A many-pick row answered with its right chips and a wrong one beside them gets a tip: تَنْصُرُ picked
    /// marfūʿ and manṣūb.
    @Test func aWrongChipBesideTheRightOnesGetsATip() {
        for question in questions {
            for answer in answersWithAWrongChipBesideTheRightOnes(to: question)
            where !Self.isAVoiceRowLeftWithoutATip(answer) {
                #expect(!answer.isCorrect)
                #expect(!Tip.shown(for: answer).isEmpty,
                        "no tip for \(question.wordSpec.rootKey) given \(answer.given)")
            }
        }
    }

    /// A many-pick row answered with one of its right chips left out gets a tip: يُرْمَى picked marfūʿ alone.
    @Test func aRightChipLeftOutGetsATip() {
        for question in questions {
            for answer in answersWithARightChipLeftOut(to: question) {
                #expect(!answer.isCorrect)
                #expect(!Tip.shown(for: answer).isEmpty,
                        "no tip for \(question.wordSpec.rootKey) given \(answer.given)")
            }
        }
    }

    /// The part-right sweeps reach the iʿrāb rows the part-right tips are for: a marfūʿ word and a mabnī one with
    /// a state beside the right one, and a word both marfūʿ and manṣūb with one of the two left out.
    @Test func thePartRightSweepsReachTheIrabRowsThatNeedTheirOwnTips() {
        let beside = Set(questions.flatMap(answersWithAWrongChipBesideTheRightOnes(to:)).flatMap(Self.irabWanted))
        #expect(beside.isSuperset(of: [[.irabState(.raf)], [.irabState(.mabni)]]))
        let leftOut = Set(questions.flatMap(answersWithARightChipLeftOut(to:)).flatMap(Self.irabWanted))
        #expect(leftOut.contains([.irabState(.raf), .irabState(.nasb)]))
    }

    /// No tip follows a right answer.
    @Test func noTipFollowsARightAnswer() {
        for question in questions {
            for answer in everyRightAnswer(to: question) {
                #expect(answer.isCorrect, "a right \(question.category) answer graded wrong, given \(answer.given)")
                #expect(Tip.shown(for: answer).isEmpty, "a tip after a right \(question.category) answer")
            }
        }
    }

    /// مُشْتَقّ is both the ism fāʿil and the ism mafʿūl of اِشْتَقَّ, and the stream
    /// draws it only now and then, so it is asked here: each participle, picked
    /// alone, is right and gets no tip.
    @Test func noTipFollowsEitherParticipleOfMushtaqq() throws {
        let plan = try #require(sweptPlans.first { $0.quizType == .derived })
        let pool = try RunPools.walked(plan)
        let shaqqa = try #require(pool.candidates.first { $0.root.key == "شقق" && $0.form == .viii })
        let asked = (0..<12 as Range<UInt64>).compactMap { seed -> Question? in
            var random = SeededRandomSource(seed: seed)
            return derivedKindQuestion(about: shaqqa, in: pool, using: &random)
        }.filter { $0.prompt == .derivedWord(text: "مُشْتَقّ", gloss: "to derive") }
        #expect(!asked.isEmpty)
        for question in asked {
            let answers = everyRightAnswer(to: question)
            #expect(answers.count == 2)
            for answer in answers {
                #expect(answer.isCorrect, "given \(answer.given)")
                #expect(Tip.shown(for: answer).isEmpty, "a tip after \(answer.given)")
            }
        }
    }

    /// The tips are a function of the answer: asked twice, they are the same.
    @Test func theTipsAreTheSameAskedTwice() {
        for question in questions {
            let answers = everyWrongAnswer(to: question) + answersWithAWrongChipBesideTheRightOnes(to: question)
                + answersWithARightChipLeftOut(to: question)
            for answer in answers {
                #expect(Tip.shown(for: answer) == Tip.shown(for: answer))
            }
        }
    }

    /// Every category a verdict counts in fires a tip on some real wrong answer.
    @Test func everyCategoryFiresATip() {
        let fired = Set(questions.flatMap(everyWrongAnswer(to:)).flatMap(Tip.shown(for:)).compactMap { tip in
            // Each id is in the table once, so its row gives the tip's category.
            TriggeredTip.all.first { $0.tip == tip }?.category
        })
        // Gender, Person and Number have no tips, and these cards ask the doer by pronoun.
        #expect(fired == Set(JudgementCategory.allCases).subtracting([.gender, .person, .number]))
    }

    /// An answer wrong on its Voice row alone, where the owner left that row without a tip: a defective plural
    /// (رَمَوْا · رُمُوا), which gets neither past tip, and Form VIII's merged doubled past (اُشْتُقَّ), which the
    /// doubled tip doesn't cover.
    ///
    /// Used by: everyWrongAnswerGetsATip(), aWrongChipBesideTheRightOnesGetsATip().
    private static func isAVoiceRowLeftWithoutATip(_ answer: Answer) -> Bool {
        guard Confusion.all(in: answer).map(\.category) == [.voice],
              let signs = PastVoiceSigns(of: answer.question.wordSpec) else { return false }
        switch signs {
        case .defectivePluralNoKasra:                      return true
        case .doubledKasraInShadda:                        return answer.question.wordSpec.form == .viii
        case .dammaFirstKasraBeforeLast, .hollowFirstVowel: return false
        }
    }

    /// The right chips of each wrong iʿrāb row in an answer.
    ///
    /// Used by: thePartRightSweepsReachTheIrabRowsThatNeedTheirOwnTips().
    private static func irabWanted(_ answer: Answer) -> [[OptionKey]] {
        Confusion.all(in: answer).compactMap { confusion in
            guard case .keys(.mood, _, let wanted) = confusion else { return nil }
            return wanted
        }
    }
}
