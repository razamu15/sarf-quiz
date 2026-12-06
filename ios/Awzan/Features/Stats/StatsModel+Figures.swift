// Every number the stats segment shows, worked out once from one read of history, off the main actor.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel {
    // CHOICE: the map and the pronoun chart count from the weak spots' reset, as the
    // weak spots do: all three say where the student is weak now.
    /// Every number the segment shows, counted from one snapshot of history.
    ///
    ///     sessionCount 41 · questionCount 934 · overallAccuracy 1,826 of 2,341 rows
    ///     weakSpots     voice · VII 12 of 31 · mood · II 21 of 40
    ///     map           every kind of question in every form: voice · VII 12 of 31 · …
    ///     doerBySlot    هُمَا 14 of 20 · أَنْتُمَا 9 of 17 · …
    ///     mistakes      voice picked {malum} wanted {majhul} 14, last on يُنْصَرُ · …
    ///
    /// Used by: StatsModel (its Load), the StatsWording extensions that word each section.
    struct Figures: Equatable, Sendable {
        /// Saved sessions with at least one answer: "41 quizzes".
        let sessionCount: Int
        /// Questions answered, one per saved answer: "934 questions". A parse card is
        /// one, though its rows are up to seven in the accuracy.
        let questionCount: Int
        /// Nil with no answer, never 0.
        let overallAccuracy: Accuracy?
        /// The date weak spots, the map and the pronoun chart count from; nil when
        /// they were never reset.
        let weakSpotsCountFrom: Date?
        let weakSpots: GroupedAccuracy<WeakSpotAccuracy>
        /// Every kind of question in every form, for the map.
        let map: CategoryInFormAccuracy
        /// The doer rows by pronoun, for the pronoun chart.
        let doerBySlot: DoerAccuracyBySlot
        /// Every mistake in the latest questions with one, most often first.
        let mistakes: ConfusionPairs
        /// How many questions with a mistake `mistakes` was read from.
        let mistakeQuestionsRead: Int
        /// The calendar the reset's date is said in.
        let calendar: Calendar

        /// Counts everything from `snapshot`. Call it off the main actor: it walks
        /// every row several times.
        ///
        /// Used by: StatsModel.reload(), through figures(from:weakSpotsCountFrom:).
        init(snapshot: StatsSnapshot, weakSpotsCountFrom: Date?) {
            let rows = snapshot.verdictRows
            sessionCount = snapshot.sessionStarts.count
            questionCount = snapshot.questionCount
            overallAccuracy = StatsService.overallAccuracy(of: rows)
            self.weakSpotsCountFrom = weakSpotsCountFrom
            weakSpots = Self.weakSpots(of: rows, countingFrom: weakSpotsCountFrom)
            map = CategoryInFormAccuracy(of: rows, answeredSince: weakSpotsCountFrom)
            doerBySlot = DoerAccuracyBySlot(of: rows, answeredSince: weakSpotsCountFrom)
            mistakes = snapshot.latestMistakes
            mistakeQuestionsRead = snapshot.mistakeQuestionsRead
            calendar = snapshot.calendar
        }

        /// The same figures, the weak spots, the map and the pronoun chart counted
        /// again from `date`, after a reset.
        ///
        ///     reset at 21:40   →   weak spots from rows answered at or after 21:40: none yet
        ///
        /// Used by: StatsModel.confirmResetWeakSpots().
        func countingWeakSpots(from date: Date, in snapshot: StatsSnapshot) -> Figures {
            Figures(copying: self, weakSpotsCountFrom: date,
                    weakSpots: Self.weakSpots(of: snapshot.verdictRows, countingFrom: date),
                    map: CategoryInFormAccuracy(of: snapshot.verdictRows, answeredSince: date),
                    doerBySlot: DoerAccuracyBySlot(of: snapshot.verdictRows, answeredSince: date))
        }

        /// The weakest spots, from the answers given at or after `date`.
        ///
        /// Used by: init, countingWeakSpots(from:in:).
        private static func weakSpots(of rows: [VerdictRow], countingFrom date: Date?) -> GroupedAccuracy<WeakSpotAccuracy> {
            StatsService.weakSpots(of: rows, upTo: StatsModel.weakSpotCount,
                                   minimumAnswers: StatsModel.weakSpotMinimumAnswers, answeredSince: date)
        }

        /// A copy of `figures` with other weak spots, map and pronoun chart.
        ///
        /// Used by: countingWeakSpots(from:in:).
        private init(copying figures: Figures, weakSpotsCountFrom: Date?, weakSpots: GroupedAccuracy<WeakSpotAccuracy>,
                     map: CategoryInFormAccuracy, doerBySlot: DoerAccuracyBySlot) {
            sessionCount = figures.sessionCount
            questionCount = figures.questionCount
            overallAccuracy = figures.overallAccuracy
            self.weakSpotsCountFrom = weakSpotsCountFrom
            self.weakSpots = weakSpots
            self.map = map
            self.doerBySlot = doerBySlot
            mistakes = figures.mistakes
            mistakeQuestionsRead = figures.mistakeQuestionsRead
            calendar = figures.calendar
        }
    }
}
