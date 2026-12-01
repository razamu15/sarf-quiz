// The values the stats segment's model hands its sections: where a read of history stands, Drill these now's state, and each section's words ready to draw.

import Foundation
import SarfQuiz

extension StatsModel {
    /// Where the segment stands. Nothing from an earlier read is shown while a new
    /// one runs, so no number is ever stale.
    ///
    ///     loading     Reading your history…
    ///     noHistory   No quizzes yet
    ///     read        the tiles, the trend, the weak spots, the bars and the mistakes
    ///     failed      Your history couldn't be read.
    ///
    /// Used by: StatsModel.load, StatsSegment.
    enum Load: Equatable {
        /// History is being read.
        case loading
        /// No answer is stored: one worded card, and no tile of zeros.
        case noHistory
        /// Every section's numbers, as read.
        case read(Figures)
        /// The read failed.
        case failed
    }

    /// Where Drill these now stands, for the weakest spot. The button is drawn only
    /// while there is a weak spot.
    ///
    ///     canStart        Drill these now
    ///     starting        Drill these now, busy
    ///     cannotDrill     off, with why under it
    ///     gaveNoQuestion  off, with why under it
    ///
    /// Used by: StatsModel.worstSpotDrill, the weak spots section, StatsWording.
    enum WorstSpotDrill: Equatable {
        /// A tap starts it, once its words are found.
        case canStart
        /// A tap is waiting for its words, or putting the quiz up.
        case starting
        /// Its plan or its words can't ask the spot.
        case cannotDrill(WeakSpotCannotDrillReason)
        /// Its words gave no question when it was started.
        case gaveNoQuestion
    }

    /// What a tap on Drill these now came to. Only the keyboard needs the screen to
    /// act: the cover going up, and the button saying why it is off, show themselves.
    ///
    ///     voice · VII, Parse the word        showedItself
    ///     produce · II, no Arabic keyboard   needsArabicKeyboard
    ///
    /// Used by: StatsModel.drillTheWorstSpot(installedKeyboardLanguages:), the Stats
    /// segment, which asks for the keyboard.
    enum DrillTheseNowOutcome: Equatable {
        /// Write the word, with no Arabic keyboard added: nothing starts.
        case needsArabicKeyboard
        /// The cover is up, the button says why it is off, or the tap did nothing.
        case showedItself
    }

    /// A chart of accuracy per day and what a screen reader says for it, or the
    /// words that stand in for a chart with no point.
    ///
    ///     chart    30 days, 12 with answers   "Accuracy on 12 of the last 30 days, from 52% to 91%"
    ///     empty    No answers in the last 30 days.
    ///
    /// Used by: Figures.trendPanel, the trend section.
    enum TrendPanel: Equatable {
        case chart(days: [TrendDay], summary: String)
        case empty(String)
    }

    /// Bars of quizzes per week and what a screen reader says for them, or the
    /// words that stand in for weeks with no quiz.
    ///
    /// Used by: Figures.weekPanel, the trend section.
    enum WeekPanel: Equatable {
        case bars(weeks: [WeekCount], summary: String)
        case empty(String)
    }

    /// One group of bars under the breakdown, worded: its heading, its bars, and
    /// a line when some answers were left out of it.
    ///
    ///     By form   I 86% · II 72% · VII 48%   "3 answers from an older version aren't shown."
    ///
    /// Used by: Figures.barGroups(in:), the breakdown section.
    struct BarGroup: Equatable, Identifiable {
        let id: BreakdownDimension
        let heading: String
        /// Top to bottom. Empty when only `emptyLine` is said.
        let bars: [AccuracyBar]
        /// Why no bar is drawn, when none is.
        let emptyLine: String?
        /// How many answers were left out for holding a value this version doesn't know.
        let unknownValueLine: String?
    }

    /// One of the most common mistakes, worded: its sentence and how often.
    ///
    ///     Voice: picked maʿrūf, was majhūl   9×
    ///
    /// Used by: Figures.mistakeLines, the mistakes section.
    struct MistakeLine: Equatable, Identifiable {
        let id: ConfusionPair
        let phrases: [SaidPhrase]
        let count: String
    }
}
