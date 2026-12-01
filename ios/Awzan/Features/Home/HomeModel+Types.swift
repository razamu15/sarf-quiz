// The values Home's model hands its sections: each read of history, the stat strip's numbers, the drill in front, and why a drill can't start.

import SarfQuiz

extension HomeModel {
    /// One read of saved history: what it found, or that it failed. A failed read
    /// leaves its figure out; it never shows as 0.
    ///
    ///     .read(5)    5 · day streak
    ///     .failed     — · day streak
    ///
    /// Used by: HistoryStats, HomeModel's reads, HomeWording (a figure, or none).
    enum HistoryRead<Value: Equatable>: Equatable {
        case read(Value)
        case failed

        /// What `body` returns, or `.failed` if it throws.
        ///
        /// Used by: HomeModel's reads of history.
        init(catching body: () throws -> Value) {
            do {
                self = .read(try body())
            } catch {
                self = .failed
            }
        }
    }

    /// What the stat strip shows, as last read.
    ///
    ///     no answer stored     .noHistory                                   No drills yet
    ///     25 questions today   .numbers(.read(1), .read(25), .read(24 of 25), .read(nil))
    ///
    /// Used by: HomeModel.historyStats, the Home stats section.
    enum HistoryStats: Equatable {
        /// No answer is stored: "No drills yet", and no number anywhere.
        case noHistory
        // CHOICE: a failed accuracy read still draws the numbers, its own left out,
        // since only a read that found no answer can say there is no history.
        /// Some questions, or none known: each number as read. `weakest` reads nil while
        /// no question has enough answers to say; the row is then not drawn.
        case numbers(dayStreak: HistoryRead<Int>, questionsThisWeek: HistoryRead<Int>,
                     accuracy: HistoryRead<Accuracy>, weakest: HistoryRead<CategoryAccuracy?>)
    }

    /// The drill in front, and why it is that one.
    ///
    ///     .lastPlayed(.mutall)   Weak verbs     Pick up where you left off
    ///     .noDrillYet            Sound verbs    Start here
    ///
    /// Used by: HomeModel.heroDrill, the Home hero section, HomeWording (the kicker).
    enum HeroDrill: Equatable {
        /// The drill the latest drill session played, whatever was played since.
        case lastPlayed(DrillPreset)
        /// No Home drill has been played: Sound verbs, the foundation.
        case noDrillYet
        // CHOICE: Sound verbs, as before the first drill, with a kicker that claims
        // neither a first run nor a last drill.
        /// The last drill couldn't be read.
        case lastDrillUnread

        /// The drill the card starts.
        ///
        /// Used by: HomeModel.otherDrills, the Home screen (the card and its Start).
        var drillPreset: DrillPreset {
            switch self {
            case .lastPlayed(let drill):          return drill
            case .noDrillYet, .lastDrillUnread:   return .salim
            }
        }
    }

    /// Why a drill can't start. A drill with none can, or will once its words
    /// are found.
    ///
    /// Used by: HomeModel.cannotStart, the hero and list sections, HomeWording.
    enum CannotStartReason: Equatable {
        /// Its plan admits no word: none of its verb types is playable.
        case noWords
        /// Its words gave no question when it was started.
        case gaveNoQuestion
    }
}
