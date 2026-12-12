// Every number the stats segment shows, worked out once from one read of history, off the main actor.

import Foundation
import SarfCore
import SarfQuiz

extension StatsModel {
    // CHOICE: the map, the pronoun chart and the common mistakes count from the reset's
    // date, as the weak spots do: all four say where the student is weak now.
    /// Every number the segment shows, counted from one snapshot of history.
    ///
    ///     sessionCount 41 · questionCount 934 · overallAccuracy 1,826 of 2,341 rows
    ///     weakSpots     voice · VII 12 of 31 · mood · II 21 of 40
    ///     map           every kind of question in every form: voice · VII 12 of 31 · …
    ///     doerBySlot    هُمَا 14 of 20 · أَنْتُمَا 9 of 17 · …
    ///     mistakes      voice picked {malum} wanted {majhul} 14, last on يُنْصَرُ · … (answers from the reset on)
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
        /// The date the common mistakes, weak spots, the map and the pronoun chart
        /// count from; nil when they were never reset.
        let countedFrom: Date?
        let weakSpots: GroupedAccuracy<WeakSpotAccuracy>
        /// Every kind of question in every form, for the map.
        let map: CategoryInFormAccuracy
        /// The doer rows by pronoun, for the pronoun chart.
        let doerBySlot: DoerAccuracyBySlot
        /// Every mistake in the latest questions with one, given at or after
        /// `countedFrom`, most often first.
        let mistakes: ConfusionPairs
        /// How many questions with a mistake `mistakes` was read from: the ones
        /// counted, so its unreadable count describes the same set.
        let mistakeQuestionsRead: Int
        /// The calendar the reset's date is said in.
        let calendar: Calendar

        /// Counts everything from `snapshot`. Call it off the main actor: it walks
        /// every row several times.
        ///
        /// Used by: StatsModel.reload(), through figures(from:countedFrom:).
        init(snapshot: StatsSnapshot, countedFrom: Date?) {
            let rows = snapshot.verdictRows
            sessionCount = snapshot.sessionStarts.count
            questionCount = snapshot.questionCount
            overallAccuracy = StatsService.overallAccuracy(of: rows)
            self.countedFrom = countedFrom
            weakSpots = Self.weakSpots(of: rows, countingFrom: countedFrom)
            map = CategoryInFormAccuracy(of: rows, answeredSince: countedFrom)
            doerBySlot = DoerAccuracyBySlot(of: rows, answeredSince: countedFrom)
            (mistakes, mistakeQuestionsRead) = Self.mistakes(in: snapshot.latestMistakeReadings, countingFrom: countedFrom)
            calendar = snapshot.calendar
        }

        /// The same figures, the common mistakes, weak spots, map and pronoun chart
        /// counted again from `date`, after a reset.
        ///
        ///     reset at 21:40   →   everything from answers given at or after 21:40: none yet
        ///
        /// Used by: StatsModel.confirmResetWeakSpots().
        func counting(from date: Date, in snapshot: StatsSnapshot) -> Figures {
            let (mistakes, mistakeQuestionsRead) = Self.mistakes(in: snapshot.latestMistakeReadings, countingFrom: date)
            return Figures(copying: self, countedFrom: date,
                           weakSpots: Self.weakSpots(of: snapshot.verdictRows, countingFrom: date),
                           map: CategoryInFormAccuracy(of: snapshot.verdictRows, answeredSince: date),
                           doerBySlot: DoerAccuracyBySlot(of: snapshot.verdictRows, answeredSince: date),
                           mistakes: mistakes, mistakeQuestionsRead: mistakeQuestionsRead)
        }

        /// The mistakes in the questions answered at or after `date`, counted, and how
        /// many questions that was. With no date every question counts.
        ///
        /// Used by: init, counting(from:in:).
        private static func mistakes(in readings: [SavedAnswerReading], countingFrom date: Date?) -> (ConfusionPairs, Int) {
            guard let date else { return (StatsService.confusionPairs(in: readings), readings.count) }
            let counted = readings.filter { $0.answeredAt >= date }
            return (StatsService.confusionPairs(in: counted), counted.count)
        }

        /// The weakest spots, from the answers given at or after `date`.
        ///
        /// Used by: init, counting(from:in:).
        private static func weakSpots(of rows: [VerdictRow], countingFrom date: Date?) -> GroupedAccuracy<WeakSpotAccuracy> {
            StatsService.weakSpots(of: rows, upTo: StatsModel.weakSpotCount,
                                   minimumAnswers: StatsModel.weakSpotMinimumAnswers, answeredSince: date)
        }

        /// A copy of `figures` counted from another date.
        ///
        /// Used by: counting(from:in:); StatsWordingTests, which give a copy its own mistakes.
        init(copying figures: Figures, countedFrom: Date?, weakSpots: GroupedAccuracy<WeakSpotAccuracy>,
                     map: CategoryInFormAccuracy, doerBySlot: DoerAccuracyBySlot,
                     mistakes: ConfusionPairs, mistakeQuestionsRead: Int) {
            sessionCount = figures.sessionCount
            questionCount = figures.questionCount
            overallAccuracy = figures.overallAccuracy
            self.countedFrom = countedFrom
            self.weakSpots = weakSpots
            self.map = map
            self.doerBySlot = doerBySlot
            self.mistakes = mistakes
            self.mistakeQuestionsRead = mistakeQuestionsRead
            calendar = figures.calendar
        }
    }
}
