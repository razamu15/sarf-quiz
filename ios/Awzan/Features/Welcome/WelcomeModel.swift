// What the welcome screen shows and does: its example, and its two ways out.

import Observation
import SarfQuiz

// CHOICE: the first drill starts through a Home model of its own, made as Home's is,
// so Start my first drill finds and opens Sound verbs exactly as Home's Start does.
// FUTURE FIX, a drill's start: finding a drill's words and opening it belongs to
// HomeModel, which the welcome borrows. A drill starter both own would be its home.
/// The welcome screen's example and its two buttons. Start my first drill opens the
/// Sound verbs drill; Look around first lands on Home. Either saves the welcome as
/// left, through the app model, once it has done its work.
///
///     model.appear()                  // starts finding Sound verbs' words
///     model.cannotStartFirstDrill     nil, or why Start is off
///     await model.startFirstDrill()   // the quiz cover is up; the welcome is down
///     model.lookAroundFirst()         // Home; the welcome is down
///
/// Used by: the welcome screen (keeps one in its state), AppModel.makeWelcomeModel();
/// WelcomeModelTests.
@MainActor @Observable
final class WelcomeModel {
    /// The drill Start my first drill opens.
    static let firstDrill = DrillPreset.salim

    /// What the three steps show.
    let example: WelcomeExample

    @ObservationIgnored private let drills: HomeModel
    @ObservationIgnored private let lookAround: @MainActor () -> Void

    /// - Parameters:
    ///   - example: what the steps show.
    ///   - drills: finds the first drill's words and opens it; its `openQuiz` takes the
    ///     welcome down once the quiz is up.
    ///   - lookAround: takes the welcome down onto Home.
    init(example: WelcomeExample, drills: HomeModel, lookAround: @escaping @MainActor () -> Void) {
        self.example = example
        self.drills = drills
        self.lookAround = lookAround
    }

    /// Why Start my first drill is off; nil when it can start, or before its words are
    /// found.
    ///
    /// Used by: the welcome screen, to turn Start off with the reason under it.
    var cannotStartFirstDrill: HomeModel.CannotStartReason? {
        drills.cannotStart[Self.firstDrill]
    }

    /// Starts finding the first drill's words, so Start knows soon whether it can.
    ///
    /// Used by: the welcome screen, as it appears.
    func appear() {
        drills.findWords(of: Self.firstDrill)
    }

    /// Opens the first drill once its words are found. One that can't start says why
    /// in `cannotStartFirstDrill`, and the welcome stays up.
    ///
    /// Used by: the welcome screen's Start my first drill.
    func startFirstDrill() async {
        await drills.start(Self.firstDrill)
    }

    /// Takes the welcome down onto Home.
    ///
    /// Used by: the welcome screen's Look around first.
    func lookAroundFirst() {
        lookAround()
    }
}
