// The values Home's model reads and hands its sections: the last drill played, whether any answer is saved, and why a quick quiz can't start.

import SarfQuiz

extension HomeModel {
    /// The drill the latest drill session played, as last read, and so the drill the
    /// Quick practice switch starts on.
    ///
    ///     .played(.mutall)   the switch starts on Weak
    ///     .noDrillYet        the switch starts on Sound
    ///     .unread            the switch starts on Sound
    ///
    /// Used by: HomeModel (reads it, and moves the switch when it changes); HomeModelTests.
    enum LastDrill: Equatable {
        /// The drill the latest drill session played, whatever was played since.
        case played(DrillPreset)
        /// No Home drill has been played.
        case noDrillYet
        /// The last drill couldn't be read.
        case unread

        /// The drill the Quick practice switch starts on.
        ///
        /// Used by: HomeModel.refresh(), when the last drill read is new.
        var quickPracticeDrill: DrillPreset {
            switch self {
            case .played(let drill): return drill
            // Sound verbs, the foundation.
            case .noDrillYet:        return .salim
            // CHOICE: as before the first drill, since the card says nothing about the last one.
            case .unread:            return .salim
            }
        }
    }

    /// Whether any answer is saved, as last read.
    ///
    ///     a fresh install       .noneYet
    ///     one card answered     .atLeastOne
    ///
    /// Used by: HomeModel.destinations (the weak spots row); HomeModelTests.
    enum SavedAnswers: Equatable {
        case atLeastOne
        case noneYet
        /// The count of saved answers couldn't be read.
        case unread
    }

    /// Why a quick quiz can't start. One with none can, or will once its words
    /// are found.
    ///
    /// Used by: HomeModel.cannotStart, the two Quick practice sections, HomeWording.
    enum CannotStartReason: Equatable {
        /// Its plan admits no word: none of its verb types is playable, or what is
        /// covered has no verb in the lexicon.
        case noWords
        /// Its words gave no question when it was started.
        case gaveNoQuestion
    }
}
