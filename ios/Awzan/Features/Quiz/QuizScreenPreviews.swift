// The Quiz screen's previews: a five-question quiz of three of its types.

import SarfCore
import SarfQuiz
import SwiftUI

#if DEBUG
/// A five-question quiz of `quizType` over Practice's first-open verbs, keeping no history.
///
/// Used by: the previews below.
@MainActor private func previewScreen(_ quizType: QuizType) -> some View {
    let lexicon = try! LexiconService.load()
    let conjugation = try! ConjugationService.load()
    var draft = PlanDraft.firstOpen(length: .fixed(5))
    draft.quizType = quizType
    let pool = WordPool(plan: draft.plan(playableTypes: [.salim], covered: nil), lexicon: lexicon, conjugation: conjugation)
    let run = QuizRun.start(drawingFrom: pool, as: .custom, doerQuestionStyle: .pronoun,
                            recorder: NoHistoryRecorder(),
                            random: SystemRandomNumberGenerator(), now: Date.init)!
    return QuizScreen(run: run, finish: {}, quit: {}, lexicon: lexicon, conjugation: conjugation,
                      fullTableLabelling: Settings().fullTableLabelling, doerRowName: .pronoun,
                      showsWhyButtons: true, showsWholeWord: true, guide: nil)
}

#Preview("QuizScreen · Break down the word") { previewScreen(.identify) }

#Preview("QuizScreen · Write the word, Night") {
    previewScreen(.produce).preferredColorScheme(.dark)
}

#Preview("QuizScreen · Match the meaning") { previewScreen(.fromMeaning) }
#endif
