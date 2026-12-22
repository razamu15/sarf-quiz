// The quiz cover's one view: the Quiz screen or Results, as the cover's page says.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: it is handed the lexicon and the conjugation service beside the cover, for
// the Full table peek's model, which the Quiz and Results screens make when the peek
// opens; the stats, which Results reads the streak from; and how the Full table labels
// its rows, the word on the doer's row, whether a parse card's missed rows get Explain buttons and
// whether its answer sheet compares the whole word, read from the settings;
// and how to start a run's callouts, from what the student has seen.
// CHOICE: the two pages cross-fade in 260ms; reduced motion drops it.
/// The quiz cover's one view: the Quiz screen while the run goes on, Results once
/// it has ended. Each run's page has its own identity, so a replay starts with a
/// fresh Quiz screen and model.
///
///     quiz(A)      QuizScreen of A
///     results(A)   Results of A
///     quiz(B)      a new QuizScreen, of the replay B
///
/// Used by: RootView's full-screen cover.
struct QuizCoverScreen: View {
    let cover: QuizCover
    let lexicon: LexiconService
    let conjugation: ConjugationService
    let stats: StatsService
    /// How the Full table labels its rows, from the Full table settings.
    let fullTableLabelling: ParadigmGridLabelling
    /// The word on the doer's row, from the debug page's setting.
    let doerRowName: DoerRowName
    /// Whether a checked parse card's missed rows get Explain buttons, from the settings.
    let showsWhyButtons: Bool
    /// Whether the answer sheet compares the whole word over a parse card's mistakes, from the settings.
    let showsWholeWord: Bool
    /// The callouts for a run's quiz type, the first time it is met; nil when there are none.
    let startGuide: @MainActor (QuizType) -> QuizGuide?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch cover.page {
            case .quiz(let run):
                QuizScreen(run: run, finish: cover.finish, quit: cover.quit,
                           lexicon: lexicon, conjugation: conjugation, fullTableLabelling: fullTableLabelling,
                           doerRowName: doerRowName, showsWhyButtons: showsWhyButtons,
                           showsWholeWord: showsWholeWord, guide: startGuide(run.plan.quizType))
                    .id(ObjectIdentifier(run))
                    .transition(.opacity)
            case .results(let run):
                ResultsScreen(run: run, stats: stats, done: cover.close, sameSetupAgain: cover.sameSetupAgain,
                              lexicon: lexicon, conjugation: conjugation, fullTableLabelling: fullTableLabelling,
                              doerRowName: doerRowName)
                    .id(ObjectIdentifier(run))
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.26), value: isOnResults)
    }

    /// Whether Results is up. Every page change flips it: the quiz only ever gives
    /// way to Results, and Results only to a new run's quiz.
    private var isOnResults: Bool {
        switch cover.page {
        case .quiz:    return false
        case .results: return true
        }
    }
}
