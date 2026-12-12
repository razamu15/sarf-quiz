// A count as the counter will hand it out: its pool, what it asks, how many, the plan it counted, and whether it gives nothing.

import SarfCore
import Testing
@testable import SarfQuiz

/// Practice's first-open plan: sound verbs in forms I, II and X, past and
/// present active marfūʿ, parsed, ten questions.
///
/// Used by: the tests below.
private let firstOpenPlan = QuizPlan(
    quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
    forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

/// The same verbs to write, with no tense ticked: no chart, so no word.
///
/// Used by: the empty-count tests below.
private let noTensePlan = QuizPlan(
    quizType: .produce, tenses: [], voices: [.malum], moods: [.raf],
    forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))

/// What `word-pool.js` finds for the first-open plan, typed out.
///
/// Used by: firstOpenCount, itsPlanKeepsTheLengthPicked, aCountOfOneWordIsNotEmpty.
private let firstOpenCells = ChartCellSummary(
    count: 1400, forms: [.i, .ii, .x], tenses: [.madi, .mudari], moods: [.raf], voices: [.malum],
    pronounSlots: Set(PronounSlot.allCases))

/// What `relevance.js` decides for the first-open pool, typed out.
///
/// Used by: firstOpenCount and the tests below.
private let firstOpenRelevance = Relevance.parseCard(
    live: ParseAxisRule.all.filter { [.form, .tense, .doer].contains($0.axis) },
    retired: [
        RetiredRule(judgementCategory: .mood,
                    reason: .fewerThanTwoAnswers("iʿrāb needs the muḍāriʿ in more than one state")),
        RetiredRule(judgementCategory: .voice, reason: .fewerThanTwoAnswers("only one voice reachable")),
    ])

/// A pool made by hand from the real lexicon and service.
///
/// Used by: the counts below.
private func pool(_ plan: QuizPlan, holding contents: PoolContents) throws -> WordPool {
    WordPool(
        plan: plan,
        candidates: try LexiconService.load().candidates(types: plan.verbTypes, forms: plan.forms),
        contents: contents,
        conjugation: try ConjugationService.load())
}

/// The first-open setup, counted by hand: 1,400 words, three rows live.
///
/// Used by: the tests below.
private func firstOpenCount() throws -> CountedSetup {
    CountedSetup(
        pool: try pool(firstOpenPlan, holding: .chartCells(firstOpenCells)),
        doerQuestionChoice: .pronoun,
        doerQuestionStyle: .pronoun,
        relevance: firstOpenRelevance,
        questionCount: .words(1400))
}

/// The no-tense setup, counted by hand: Write the word is live, but there is no
/// word to write.
///
/// Used by: the empty-count tests below.
private func noTenseCount() throws -> CountedSetup {
    let noCells = ChartCellSummary(count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: [])
    return CountedSetup(
        pool: try pool(noTensePlan, holding: .chartCells(noCells)),
        doerQuestionChoice: .pronoun,
        doerQuestionStyle: .pronoun,
        relevance: .questionKinds(live: QuestionRule.all.filter { $0.category == .produce }, retired: []),
        questionCount: .questions(0))
}

@Suite("Counted setups")
struct CountedSetupTests {
    @Test func aCountKeepsWhatItWasMadeWith() throws {
        let counted = try firstOpenCount()
        #expect(counted.pool.plan == firstOpenPlan)
        #expect(counted.pool.contents == .chartCells(firstOpenCells))
        #expect(counted.relevance == firstOpenRelevance)
        #expect(counted.questionCount == .words(1400))
    }

    /// The plan a count was made from is its pool's, length and all, so the
    /// Practice model can tell a count of an older draft from one of the draft.
    @Test func itsPlanIsItsPools() throws {
        let counted = try firstOpenCount()
        #expect(counted.plan == firstOpenPlan)
        #expect(counted.plan.length == .fixed(10))
    }

    /// A count's plan keeps the length the student picked, so Start and Same
    /// setup again run that length: twenty questions, or endless.
    @Test(arguments: [QuizPlan.Length.fixed(20), .endless])
    func itsPlanKeepsTheLengthPicked(length: QuizPlan.Length) throws {
        let picked = QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: length)
        let counted = CountedSetup(
            pool: try pool(picked, holding: .chartCells(firstOpenCells)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: firstOpenRelevance,
            questionCount: .words(1400))
        #expect(counted.plan == picked)
        #expect(counted.plan.length == length)
    }

    /// A count's plan is its pool's in every field, not only its length: Write
    /// the word · muḍāriʿ · maʿlūm and majhūl · naṣb and jazm · Form IV ·
    /// ajwaf wāwī · five, which differs from the first-open plan in each. The
    /// 448 cells are what `word-pool.js` finds for it.
    @Test func itsPlanIsItsPoolsInEveryField() throws {
        let unlike = QuizPlan(
            quizType: .produce, tenses: [.mudari], voices: [.malum, .majhul], moods: [.nasb, .jazm],
            forms: [.iv], verbTypes: [.ajwafWaw], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5))
        #expect(unlike.quizType != firstOpenPlan.quizType)
        #expect(unlike.tenses != firstOpenPlan.tenses)
        #expect(unlike.voices != firstOpenPlan.voices)
        #expect(unlike.moods != firstOpenPlan.moods)
        #expect(unlike.forms != firstOpenPlan.forms)
        #expect(unlike.verbTypes != firstOpenPlan.verbTypes)
        #expect(unlike.length != firstOpenPlan.length)

        let cells = ChartCellSummary(
            count: 448, forms: [.iv], tenses: [.mudari], moods: [.nasb, .jazm], voices: [.malum, .majhul],
            pronounSlots: Set(PronounSlot.allCases))
        let counted = CountedSetup(
            pool: try pool(unlike, holding: .chartCells(cells)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .questionKinds(live: QuestionRule.all.filter { $0.category == .produce }, retired: []),
            questionCount: .questions(448))
        #expect(counted.plan == unlike)
    }

    /// A count with words in it gives questions, whatever its unit. It keeps its
    /// unit, so the setup bar says questions for derived nouns.
    @Test func aCountWithWordsIsNotEmpty() throws {
        #expect(try firstOpenCount().isEmpty == false)
        let derived = QuizPlan(
            quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let nouns = DerivedNounSummary(
            count: 141, derivedNounTypes: [.ismFail, .ismMaful, .masdar], forms: [.i, .ii, .x])
        let counted = CountedSetup(
            pool: try pool(derived, holding: .derivedNouns(nouns)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .questionKinds(live: QuestionRule.all.filter { $0.category.quizType == .derived },
                                      retired: []),
            questionCount: .questions(423))
        #expect(counted.questionCount == .questions(423))
        #expect(counted.isEmpty == false)
    }

    /// A count of question kinds keeps what it retired, with its sentence, so
    /// the setup bar can say why. Sound verbs in Form I, as derived nouns: the
    /// 63 nouns, two kinds live and 126 questions are what `word-pool.js` and
    /// `relevance.js` find.
    @Test func aCountOfQuestionKindsKeepsWhatItRetired() throws {
        let formI = QuizPlan(
            quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let nouns = DerivedNounSummary(count: 63, derivedNounTypes: [.ismFail, .ismMaful, .masdar], forms: [.i])
        let relevance = Relevance.questionKinds(
            live: QuestionRule.all.filter { [.derivedPick, .derivedKind].contains($0.category) },
            retired: [RetiredRule(judgementCategory: .derivedForm,
                                  reason: .fewerThanTwoAnswers("only one form selected"))])
        let counted = CountedSetup(
            pool: try pool(formI, holding: .derivedNouns(nouns)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: relevance,
            questionCount: .questions(126))
        #expect(counted.relevance == relevance)
        #expect(counted.relevance.retired == [
            RetiredRule(judgementCategory: .derivedForm, reason: .fewerThanTwoAnswers("only one form selected")),
        ])
        #expect(counted.isEmpty == false)
    }

    /// Words, but no kind worth asking, give no question in the questions unit
    /// too. Made by hand: no real setup reaches it.
    @Test func aCountOfNounsThatAsksNothingIsEmpty() throws {
        let formI = QuizPlan(
            quizType: .derived, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let oneKind = DerivedNounSummary(count: 63, derivedNounTypes: [.masdar], forms: [.i])
        let counted = CountedSetup(
            pool: try pool(formI, holding: .derivedNouns(oneKind)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .questionKinds(live: [], retired: [
                RetiredRule(judgementCategory: .derivedKind,
                            reason: .fewerThanTwoAnswers("only one kind of derivative in scope")),
                RetiredRule(judgementCategory: .derivedForm, reason: .fewerThanTwoAnswers("only one form selected")),
            ]),
            questionCount: .questions(0))
        #expect(counted.pool.wordCount == 63)
        #expect(counted.isEmpty)
    }

    /// One question is enough to start. Made by hand: the summary holds one
    /// cell; no real setup counts one.
    @Test func aCountOfOneQuestionIsNotEmpty() throws {
        let oneCell = QuizPlan(
            quizType: .produce, tenses: [.madi], voices: [.malum], moods: [.raf],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let cell = ChartCellSummary(
            count: 1, forms: [.i], tenses: [.madi], moods: [], voices: [.malum], pronounSlots: [.p3ms])
        let counted = CountedSetup(
            pool: try pool(oneCell, holding: .chartCells(cell)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .questionKinds(live: QuestionRule.all.filter { $0.category == .produce }, retired: []),
            questionCount: .questions(1))
        #expect(counted.isEmpty == false)
    }

    /// One word to parse is enough to start too. Made by hand: the first-open
    /// pool, counted as one word; no real setup counts one.
    @Test func aCountOfOneWordIsNotEmpty() throws {
        let counted = CountedSetup(
            pool: try pool(firstOpenPlan, holding: .chartCells(firstOpenCells)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: firstOpenRelevance,
            questionCount: .words(1))
        #expect(counted.isEmpty == false)
    }

    /// Write the word is always live, yet with no word to write the setup gives
    /// nothing: the count decides, not the live kinds.
    @Test func aCountOfNoQuestionsIsEmptyThoughAKindIsLive() throws {
        let counted = try noTenseCount()
        #expect(counted.relevance.liveCategories == [.produce])
        #expect(counted.isEmpty)
    }

    /// Words, but no row worth asking, give no question: the count decides, not
    /// how many words the pool holds. Made by hand: one form, one tense, one
    /// voice and one doer, so every row is retired.
    @Test func aCountOfWordsThatAsksNothingIsEmpty() throws {
        let narrow = QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [.raf],
            forms: [.i], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let oneDoer = ChartCellSummary(
            count: 25, forms: [.i], tenses: [.madi], moods: [], voices: [.malum], pronounSlots: [.p3ms])
        let counted = CountedSetup(
            pool: try pool(narrow, holding: .chartCells(oneDoer)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .parseCard(live: [], retired: [
                RetiredRule(judgementCategory: .form, reason: .fewerThanTwoAnswers("only one form selected")),
                RetiredRule(judgementCategory: .tense, reason: .fewerThanTwoAnswers("only one tense selected")),
                RetiredRule(judgementCategory: .mood,
                            reason: .fewerThanTwoAnswers("iʿrāb needs the muḍāriʿ in more than one state")),
                RetiredRule(judgementCategory: .voice, reason: .fewerThanTwoAnswers("only one voice reachable")),
                RetiredRule(judgementCategory: .doer, reason: .fewerThanTwoAnswers("only one pronoun reachable")),
            ]),
            questionCount: .words(0))
        #expect(counted.pool.wordCount == 25)
        #expect(counted.isEmpty)
    }

    /// No words for a parse session is empty too.
    @Test func aCountOfNoWordsIsEmpty() throws {
        let noCells = ChartCellSummary(count: 0, forms: [], tenses: [], moods: [], voices: [], pronounSlots: [])
        let noTenseParse = QuizPlan(
            quizType: .identify, tenses: [], voices: [.malum], moods: [.raf],
            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10))
        let counted = CountedSetup(
            pool: try pool(noTenseParse, holding: .chartCells(noCells)),
            doerQuestionChoice: .pronoun,
            doerQuestionStyle: .pronoun,
            relevance: .parseCard(live: [], retired: []),
            questionCount: .words(0))
        #expect(counted.isEmpty)
    }

    /// A count is made off the main actor and handed back, so it must be able
    /// to cross from one task to another.
    @Test func aCountComesBackFromAnotherTask() async throws {
        let counted = try firstOpenCount()
        let handedBack = await Task.detached { counted }.value
        #expect(handedBack.plan == firstOpenPlan)
        #expect(handedBack.questionCount == .words(1400))
    }
}
