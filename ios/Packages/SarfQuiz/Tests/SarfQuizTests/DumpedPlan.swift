// One plan in a JS dump under the Fixtures folder, under the JS's own names, and the QuizPlan it stands for.

import SarfCore
@testable import SarfQuiz

/// A plan as the JS's `quizPlan()` writes it: `types` for verb types, `count`
/// for the length, a number or `"endless"`.
///
///     { "quizType": "identify", "forms": ["I", "II", "X"], "types": ["salim"], "count": 10, … }
///
/// Used by: PoolParityTests, ParseAxisLiveParityTests and RelevanceParityTests (each
/// standard plan's pool); SetupCounterCountTests (each standard plan's count);
/// ProduceQuestionParityTests, FromMeaningQuestionParityTests, DerivedQuestionParityTests
/// and ParseQuestionParityTests (the plan each dumped question was drawn from);
/// DrillPresetPlanParityTests (each drill's plan); PlanDraftParityTests (the Practice
/// draft's plan, on first open and after each tap).
struct DumpedPlan: Decodable {
    let quizType: QuizType
    let tenses: [Tense]
    let voices: [Voice]
    let moods: [Mood]
    let forms: [VerbForm]
    let types: [VerbType]
    let count: QuizPlan.Length

    var quizPlan: QuizPlan {
        QuizPlan(quizType: quizType, tenses: Set(tenses), voices: Set(voices), moods: Set(moods),
                 forms: Set(forms), verbTypes: Set(types), derivedNounTypes: Set(DerivedNounType.inTheWebPrototype), length: count)
    }
}
