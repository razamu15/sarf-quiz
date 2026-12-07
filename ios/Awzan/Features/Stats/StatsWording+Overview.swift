// The stats segment's overview tiles, worded from the figures.

import Foundation
import SarfQuiz

extension StatsModel.Figures {
    /// The three tiles: quizzes, questions and accuracy.
    ///
    ///     41 quizzes · 934 questions · 78% accuracy
    ///     no answer stored                — accuracy, in faint ink
    ///
    /// Used by: the overview section; StatsWordingTests.
    var overviewTiles: [StatTile] {
        let accuracyTile: StatTile
        if let overallAccuracy {
            accuracyTile = StatTile(HomeWording.percent(overallAccuracy), caption: StatsWording.accuracyCaption)
        } else {
            accuracyTile = .absent(StatsWording.noAccuracy, caption: StatsWording.accuracyCaption)
        }
        return [
            StatTile(HomeWording.count(sessionCount), caption: StatsWording.quizzesCaption(sessionCount)),
            StatTile(HomeWording.count(questionCount), caption: StatsWording.questionsCaption(questionCount)),
            accuracyTile,
        ]
    }
}
