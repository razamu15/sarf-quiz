// The values the stats segment's model hands its sections: where a read of history stands, Drill these now's state, and each section's words ready to draw.

import Foundation
import SarfQuiz

extension StatsModel {
    /// Where the segment stands. Nothing from an earlier read is shown while a new
    /// one runs, so no number is ever stale.
    ///
    ///     loading     Reading your history…
    ///     noHistory   No quizzes yet
    ///     read        the tiles, the mistakes, the map and the pronoun chart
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

    /// One of the most common mistakes, worded as its card.
    ///
    ///     voice picked {malum} wanted {majhul}   VOICE  maʿrūf → majhūl  14×
    ///
    /// Used by: Figures.mistakeCards, the mistakes section.
    struct MistakeCardEntry: Equatable, Identifiable {
        let id: ConfusionPair
        let content: MistakeCard.Content
    }
}
