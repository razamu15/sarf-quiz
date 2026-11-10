// Home's drill in front: its card, its two pills and its Start.

import SarfQuiz
import SwiftUI

/// The drill in front as a card: the kicker saying why it is in front, its name
/// both ways, its line, how many words and what kind of question, and Start.
/// Start is off, with the reason under it, when the drill can't start.
///
/// Used by: the Home screen.
struct HomeHeroSection: View {
    let heroDrill: HomeModel.HeroDrill
    /// The drill's plan, which the pills read.
    let plan: QuizPlan
    let cannotStart: HomeModel.CannotStartReason?
    let start: () -> Void

    var body: some View {
        let drill = heroDrill.drillPreset
        DrillCard(kicker: heroDrill.kicker, title: drill.term.english, arabic: drill.term.arabic,
                  description: drill.summary, length: plan.length.drillPill, quizType: plan.quizType.term.english,
                  startLabel: HomeWording.start, startDisabledReason: cannotStart?.explanation, start: start)
    }
}
