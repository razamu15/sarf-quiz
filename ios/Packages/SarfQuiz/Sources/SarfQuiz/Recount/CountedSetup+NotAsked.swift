// The rows or kinds a counted setup does not ask, each with the one answer its pool always gives.

extension CountedSetup {
    /// Each retired row or kind, in relevance's order, with the value every word
    /// answers it with, or none when the pool has no word that has the fact.
    ///
    ///     sound verbs · I, II, X · madi, mudari · malum · raf, parsed
    ///       mood    always marfūʿ, for the muḍāriʿ only
    ///       voice   always maʿrūf
    ///
    /// Used by: the app's "This setup asks" block.
    public var notAskedKinds: [NotAskedKind] {
        relevance.retired.map { retired in
            NotAskedKind(retiredRule: retired, answer: answer(to: retired))
        }
    }

    /// The answer the pool gives the retired rule's fact.
    private func answer(to retired: RetiredRule) -> NotAskedAnswer {
        // CHOICE: a stop. Only a quiz run drops a row, and a count drops none.
        guard case .fewerThanTwoAnswers = retired.reason else {
            preconditionFailure("a count drops no row, so \(retired.judgementCategory) can't be dropped for a session")
        }
        switch (liveRule(of: retired), pool.contents) {
        case (.whileChartCellsVary(let fact, _), .chartCells(let cells)):
            return Self.answer(fact.values(in: cells), holdsFor: fact.scope(in: cells))
        case (.whileDerivedNounsVary(let fact, _), .derivedNouns(let nouns)):
            return Self.answer(fact.values(in: nouns), holdsFor: .everyWord)
        case (.always, _):
            preconditionFailure("\(retired.judgementCategory) is always asked, so it can't be retired")
        case (.whileChartCellsVary, .derivedNouns), (.whileDerivedNounsVary, .chartCells):
            preconditionFailure("\(retired.judgementCategory) counts a fact its pool doesn't hold")
        }
    }

    /// The rule relevance read for a retired category: the parse row for this
    /// count's doer style, or the kind of question.
    private func liveRule(of retired: RetiredRule) -> LiveRule {
        let category = retired.judgementCategory
        let rule: LiveRule? = switch relevance {
        case .parseCard:
            ParseAxisRule.rows(for: doerQuestionStyle).first { $0.judgementCategory == category }?.liveRule
        case .questionKinds:
            QuestionRule.all.first { $0.category.quizType == plan.quizType && $0.judgementCategory == category }?
                .liveRule
        }
        guard let rule else {
            preconditionFailure("relevance retired \(category), which no rule of this setup asks")
        }
        return rule
    }

    /// One value names the answer; none means no word has the fact. A retired rule
    /// can't have two, since two would make it live.
    private static func answer(_ values: [PoolFactValue], holdsFor scope: AnswerScope) -> NotAskedAnswer {
        switch values.count {
        case 0: return .noAnswerInPool
        case 1: return .always(values[0], holdsFor: scope)
        default: preconditionFailure("a retired rule's fact takes \(values.count) values, so it would be live")
        }
    }
}
