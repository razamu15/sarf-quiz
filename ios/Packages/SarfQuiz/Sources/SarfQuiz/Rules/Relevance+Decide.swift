// Deciding what a pool is worth asking: each rule of the session's registry, live or retired, and why.

extension Relevance {
    /// What this pool is worth asking: its parse rows or kinds of question, live
    /// or retired. A row in `droppedForSession` is retired with noWordFitsEveryRow.
    /// Only a live row of a parse session can be dropped; dropping any other stops.
    ///
    ///     sound verbs · I, II, X · madi, mudari · malum, majhul · raf, parsed
    ///       nothing dropped   live form · tense · voice · doer    retired mood, with its sentence
    ///       voice dropped     live form · tense · doer            retired mood, then voice noWordFitsEveryRow
    ///       the doer asked by gender, person and number
    ///                         live form · tense · voice · gender · person · number
    ///
    /// A parse session reads the parse rows its doer style asks; any other reads
    /// the kinds of its own quiz type, and its doer style plays no part. Both
    /// list what they retire in the registry's order.
    ///
    /// Used by: the live recount (the setup bar), the question count, the quiz
    /// run's stream (dispatch, and the row it drops).
    public init(of pool: WordPool, droppedForSession: Set<ParseAxis>, doerQuestionStyle: DoerQuestionStyle) {
        self.init(of: pool, droppedForSession: droppedForSession,
                  parseAxisRules: ParseAxisRule.rows(for: doerQuestionStyle), questionRules: QuestionRule.all)
    }

    // CHOICE: the registries are handed in here, so a test can hand relevance a
    // wrong row. The public init always reads the two fixed tables.
    /// The same, read from the registries handed in.
    ///
    /// Used by: the public init above; the tests, to hand it a row its pool can't count.
    init(of pool: WordPool, droppedForSession: Set<ParseAxis>,
         parseAxisRules: [ParseAxisRule], questionRules: [QuestionRule]) {
        // The quiz type says which words its walk counts. A pool made by hand can
        // disagree, and that is a mistake in the code, not the student's.
        switch (pool.plan.quizType, pool.contents) {
        case (.identify, .chartCells), (.produce, .chartCells), (.fromMeaning, .chartCells),
             (.derived, .derivedNouns):
            break
        case (.identify, .derivedNouns), (.produce, .derivedNouns), (.fromMeaning, .derivedNouns):
            preconditionFailure("the pool holds derived nouns, but its plan's quiz type is \(pool.plan.quizType)")
        case (.derived, .chartCells):
            preconditionFailure("the pool holds chart cells, but its plan's quiz type is derived")
        }

        switch pool.plan.quizType {
        case .identify:
            var live: [ParseAxisRule] = []
            var retired: [RetiredRule] = []
            for rule in parseAxisRules {
                if let reason = Self.retirementReason(of: rule.liveRule, in: pool.contents) {
                    // CHOICE: the run drops only a row the card asks, so dropping one
                    // the pool retires is a mistake in the run, and it stops.
                    guard !droppedForSession.contains(rule.axis) else {
                        preconditionFailure("the \(rule.axis) row was dropped for the session, but the pool never asks it")
                    }
                    retired.append(RetiredRule(judgementCategory: rule.judgementCategory, reason: reason))
                } else if droppedForSession.contains(rule.axis) {
                    retired.append(RetiredRule(judgementCategory: rule.judgementCategory, reason: .noWordFitsEveryRow))
                } else {
                    live.append(rule)
                }
            }
            self = .parseCard(live: live, retired: retired)

        case .produce, .derived, .fromMeaning:
            // CHOICE: only a parse card has rows, so a row dropped from any other
            // session is a mistake in the run, and it stops.
            guard droppedForSession.isEmpty else {
                preconditionFailure("rows were dropped from a \(pool.plan.quizType) session, which has no parse card")
            }
            var live: [QuestionRule] = []
            var retired: [RetiredRule] = []
            for rule in questionRules where rule.category.quizType == pool.plan.quizType {
                if let reason = Self.retirementReason(of: rule.liveRule, in: pool.contents) {
                    retired.append(RetiredRule(judgementCategory: rule.judgementCategory, reason: reason))
                } else {
                    live.append(rule)
                }
            }
            self = .questionKinds(live: live, retired: retired)
        }
    }

    /// Why the pool retires a rule: the rule's own sentence, when the fact it
    /// counts takes fewer than two values. Nil when the pool asks it.
    ///
    ///     whileChartCellsVary(.voices, "only one voice reachable"), every cell maʿlūm   →  that sentence
    ///     always                                                                         →  nil
    ///
    /// Used by: the init above, for a parse row and a kind of question alike.
    private static func retirementReason(of liveRule: LiveRule, in contents: PoolContents) -> RetirementReason? {
        switch liveRule {
        case .always:
            return nil
        case .whileChartCellsVary(_, let reason), .whileDerivedNounsVary(_, let reason):
            return liveRule.isLive(in: contents) ? nil : .fewerThanTwoAnswers(reason)
        }
    }
}
