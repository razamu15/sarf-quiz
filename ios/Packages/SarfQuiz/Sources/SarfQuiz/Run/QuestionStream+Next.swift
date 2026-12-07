// Drawing a session's next question: one not asked lately, with a parse row dropped when no word fits them all.

extension QuestionStream {
    /// A stream that has asked nothing and dropped nothing.
    ///
    /// Used by: QuizRun's drawing start; the tests that draw a quiz as smoke.mjs
    /// does (the three builders' smoke tests, QuestionStreamSmokeTests, TipLookupSweepTests).
    init(random: some RandomSource) {
        self.init(droppedForSession: [], recentQuestions: [], random: random)
    }

    // CHOICE: the doer style is handed in by the run, which holds its session's, so
    // the stream keeps no second copy of it.
    /// The next question from the pool that is not one of the last 30, or nil
    /// when the pool is dry. A parse card asks the doer as `doerQuestionStyle`
    /// says. It may drop a parse row for the session.
    ///
    ///     first-open pool   →   تَنْصُرُ, then كَتَبْنَا, …   no card showing a word one of the 30 before showed
    ///     no word fits Voice and the doer together   →   250 draws find none, Voice is dropped, and drawing goes on
    ///
    /// Used by: QuizRun's drawing start (a set length), QuizRun.check() (an endless run's next);
    /// the tests that draw a quiz as smoke.mjs does (the three builders' smoke tests,
    /// QuestionStreamSmokeTests, TipLookupSweepTests).
    mutating func next(from pool: WordPool, doerQuestionStyle: DoerQuestionStyle) -> Question? {
        var failures = 0
        // Whether every failure so far found no question at all, and none was a repeat.
        var everyFailureFoundNoQuestion = true
        while failures < Self.failuresBeforeGivingUp {
            let relevance = Relevance(of: pool, droppedForSession: droppedForSession,
                                      doerQuestionStyle: doerQuestionStyle)
            guard let question = QuestionDispatch.question(from: pool, asking: relevance, using: &random) else {
                failures += 1
                continue
            }
            let recent = RecentQuestion(question)
            if recentQuestions.contains(recent) {
                failures += 1
                everyFailureFoundNoQuestion = false
                continue
            }
            recentQuestions.append(recent)
            if recentQuestions.count > Self.recentQuestionLimit { recentQuestions.removeFirst() }
            return question
        }
        // Repeats mean the pool is dry. A draw that kept finding no word may find one asking a row less.
        guard everyFailureFoundNoQuestion, let row = rowToDrop(from: pool, doerQuestionStyle: doerQuestionStyle) else {
            return nil
        }
        droppedForSession.insert(row)
        return next(from: pool, doerQuestionStyle: doerQuestionStyle)
    }

    /// The first live parse row, in card order, whose draw requirement left out
    /// lets a word through. Nil when no one row's does, or the session asks no
    /// parse card.
    ///
    ///     live form · tense · voice · doer, no word with both requirements
    ///       without Voice's: a word   →   voice
    ///
    /// Used by: next(from:doerQuestionStyle:), after 250 draws in a row found no word.
    private mutating func rowToDrop(from pool: WordPool, doerQuestionStyle: DoerQuestionStyle) -> ParseAxis? {
        guard case .parseCard(let live, _) = Relevance(of: pool, droppedForSession: droppedForSession,
                                                       doerQuestionStyle: doerQuestionStyle) else {
            return nil
        }
        for row in live {
            // A row with no requirement narrows no draw, so leaving it out lets no word through.
            guard row.drawRequirement != nil else { continue }
            let othersRequirements = live.filter { $0.axis != row.axis }.compactMap(\.drawRequirement)
            // CHOICE: each probe is one draw, of the pool's 80 tries. A probe that misses
            // by chance moves on to the next row.
            if pool.draw(meeting: othersRequirements, using: &random) != nil { return row.axis }
        }
        return nil
    }
}
