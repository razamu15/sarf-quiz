// Every pool and rule value is safe to hand to another thread: the pool and relevance are made off the main one.

import Testing
@testable import SarfQuiz

@Suite("Sendable pool and rule values")
struct SendableTests {
    /// The pool is made off the main thread, so all of it must be able to go
    /// there and back.
    @Test func everyPoolValueCanBeHandedToAnotherThread() {
        requireSendable(WordPool.self)
        requireSendable(PoolContents.self)
        requireSendable(ChartCellSummary.self)
        requireSendable(DerivedNounSummary.self)
        requireSendable(DrawnWord.self)
        requireSendable(DrawRequirement.self)
        requireSendable(DerivedNoun.self)
    }

    /// Relevance is decided off the main thread with the pool, so every part of
    /// its answer must be able to come back.
    @Test func everyRuleValueCanBeHandedToAnotherThread() {
        requireSendable(ParseAxisRule.self)
        requireSendable(QuestionRule.self)
        requireSendable(LiveRule.self)
        requireSendable(Relevance.self)
        requireSendable(RetiredRule.self)
        requireSendable(RetirementReason.self)
        requireSendable(QuestionCount.self)
    }

    /// A weak spot's drill is walked off the main thread, so it and its parts must be able to come back.
    @Test func aWeakSpotsDrillCanBeHandedToAnotherThread() {
        requireSendable(JudgementCategoryInForm.self)
        requireSendable(WeakSpotDrillPlan.self)
        requireSendable(WeakSpotDrill.self)
        requireSendable(WeakSpotCannotDrillReason.self)
    }
}
