// Home's stat strip: the three numbers and the weakest question, or "No drills yet".

import SarfQuiz
import SwiftUI

/// The stat strip, from the numbers as last read. A number whose read failed is
/// a dash; the weakest row is drawn only when a question has enough answers.
/// Nothing in it takes a tap.
///
/// Used by: the Home screen.
struct HomeStatsSection: View {
    let historyStats: HomeModel.HistoryStats

    var body: some View {
        switch historyStats {
        case .noHistory:
            StatStrip(noHistory: HomeWording.noDrillsYet, explanation: HomeWording.noDrillsYetExplanation)
        case .numbers(let dayStreak, let answersThisWeek, let accuracy, let weakest):
            StatStrip(streak: StatFigure(dayStreak.figure, label: HomeWording.dayStreakLabel),
                      thisWeek: StatFigure(answersThisWeek.figure, label: HomeWording.thisWeekLabel),
                      accuracy: StatFigure(accuracy.figure, label: HomeWording.accuracyLabel),
                      weakest: Self.weakestQuestion(weakest))
        }
    }

    // CHOICE: a failed read of the weakest question draws no row, as too few
    // answers does; the row has no figure to leave out.
    /// The weakest row: the question's label, its accuracy in words, and the same
    /// accuracy for the meter. Nil when no question has enough answers, or the read failed.
    ///
    ///     mood, 23 of 40   Iʿrāb · 58% of 40 answers · 0.575
    ///
    /// Used by: body; HomeStatsSectionTests.
    static func weakestQuestion(_ weakest: HomeModel.HistoryRead<CategoryAccuracy?>) -> WeakestQuestion? {
        guard case .read(let found?) = weakest else { return nil }
        return WeakestQuestion(heading: HomeWording.weakestHeading,
                               question: found.judgementCategory.label,
                               accuracyText: HomeWording.weakestAccuracyText(found.accuracy),
                               accuracy: Double(found.accuracy.correct) / Double(found.accuracy.answered))
    }
}
