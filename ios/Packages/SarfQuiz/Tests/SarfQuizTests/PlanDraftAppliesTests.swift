// Which chart rows can apply to a Practice draft: voice while a tense other than the amr is ticked, iʿrāb with the muḍāriʿ, the chart scope for every type but Derived nouns.
//
// The rules are practice-classic.js's: `hasVoiced` (:68), `hasMudari` (:77), and the derived check (:56).
// SarfQuiz is imported without @testable, so these read the rules as the app does.

import SarfCore
import SarfQuiz
import Testing

struct PlanDraftAppliesTests {
    /// The first-open draft, ten questions, with only these tenses ticked.
    ///
    /// Used by: the tests below.
    private static func firstOpen(ticking tenses: Set<Tense>) -> PlanDraft {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        for tense in Tense.allCases where draft.tenses.contains(tense) != tenses.contains(tense) {
            draft.toggle(tense)
        }
        return draft
    }

    @Test func onFirstOpenEveryChartRowApplies() {
        let draft = PlanDraft.firstOpen(length: .fixed(10))
        #expect(draft.voiceApplies)
        #expect(draft.moodApplies)
        #expect(draft.chartAxesApply)
    }

    /// Every choice of tenses, from one tense to all three, and none.
    private static let tenseChoices: [Set<Tense>] = [
        [.madi], [.mudari], [.amr], [.madi, .amr], [.mudari, .amr], [.madi, .mudari, .amr], [],
    ]

    /// Voice applies while any tense but the amr is ticked.
    @Test(arguments: zip(tenseChoices, [true, true, false, true, true, true, false]))
    func voiceAppliesWhileATenseOtherThanTheAmrIsTicked(tenses: Set<Tense>, applies: Bool) {
        let draft = Self.firstOpen(ticking: tenses)
        #expect(draft.tenses == tenses)
        #expect(draft.voiceApplies == applies)
    }

    /// Iʿrāb applies only with the muḍāriʿ.
    @Test(arguments: zip(tenseChoices, [false, true, false, false, true, true, false]))
    func moodAppliesOnlyWithTheMudari(tenses: Set<Tense>, applies: Bool) {
        let draft = Self.firstOpen(ticking: tenses)
        #expect(draft.tenses == tenses)
        #expect(draft.moodApplies == applies)
    }

    /// Unticking the muḍāriʿ stops the iʿrāb row applying, and keeps its choice.
    @Test func theMoodsAreKeptWhileTheyDontApply() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Mood.jazm)
        draft.toggle(Tense.mudari)
        #expect(!draft.moodApplies)
        #expect(draft.moods == [.raf, .jazm])
    }

    /// Derived nouns have no chart; every other type is drawn from charts.
    @Test(arguments: [
        (QuizType.identify, true),
        (.produce, true),
        (.derived, false),
        (.fromMeaning, true),
    ])
    func theChartAxesApplyToEveryTypeButDerivedNouns(quizType: QuizType, applies: Bool) {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = quizType
        #expect(draft.chartAxesApply == applies)
    }
}
