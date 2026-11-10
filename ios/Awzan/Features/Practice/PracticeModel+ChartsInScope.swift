// The charts the Practice draft's tenses, voices and moods add up to, for the chart scope's count.

import SarfCore
import SarfQuiz

extension PracticeModel {
    // CHOICE: read off the draft's plan, made by the draft's one call, and not off
    // the count shown, so the line moves in the frame of the tap, before any
    // recount lands. Making the plan walks nothing.
    /// The charts the draft's tenses, voices and moods admit, as Start's plan would
    /// have them.
    ///
    ///     māḍī, muḍāriʿ · maʿrūf · marfūʿ   →   past active, present active marfūʿ   (2 of 9)
    ///     amr                                →   command                               (1 of 9)
    ///
    /// Used by: the Practice chart scope, for its count.
    var chartsInScope: [ChartShape] {
        draft.plan(playableTypes: playableTypes()).charts
    }
}
