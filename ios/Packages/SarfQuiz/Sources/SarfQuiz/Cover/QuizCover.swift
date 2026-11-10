// One showing of the quiz cover over the tabs, from Start to Done: the page it shows, and every way it moves on.

import Observation

// CHOICE: one object for each showing, from Start to Done. Its identity is what
// keeps the cover up while a replay swaps the run inside it.
// CHOICE: it stores no tab to go back to. Nothing can change the tab while it is
// up, so the tab under it is the one the quiz started from.
/// The full-screen cover a quiz plays in, over the tabs and with no tab bar. It
/// shows a run's questions, then that run's Results; a replay puts a new run in
/// it without closing it.
///
///     page   quiz(ten parse cards)            after Start
///            results(the same run)            after See results
///            quiz(ten new cards, a replay)    after Same setup again
///
/// It is the one caller of the run's end(), so a run has ended whenever Results
/// shows it or the cover closes. The tab under it never changes while it is up,
/// so Done lands on the tab the quiz was started from.
///
/// Used by: AppModel (holds the one on screen), RootView (presents it), the
/// cover's screen, the Quiz and Results screens (their buttons call it).
@MainActor @Observable
public final class QuizCover: Identifiable {
    /// What the cover shows now. Only the cover's own intents change it.
    public private(set) var page: QuizCoverPage

    /// What every run the cover starts is handed. Same setup again and Drill
    /// these again start theirs with it.
    let starter: QuizRunStarter

    // CHOICE: the app model hands in how to take the cover down, so the cover's
    // intents end the run and close it in one call, and nothing else can close it.
    /// Takes the cover off the screen: the app model sets its cover to nil.
    private let closeCover: @MainActor () -> Void

    /// A cover showing the questions of `run`, which has just started.
    ///
    /// Used by: AppModel.openQuiz, and the tests.
    public convenience init(run: QuizRun, starter: QuizRunStarter, closeCover: @escaping @MainActor () -> Void) {
        self.init(page: .quiz(run), starter: starter, closeCover: closeCover)
    }

    // CHOICE: internal. The app opens every cover on its quiz; a test opens one
    // on either page.
    /// A cover showing `page`.
    ///
    /// Used by: the init above, the tests (a cover already on Results).
    init(page: QuizCoverPage, starter: QuizRunStarter, closeCover: @escaping @MainActor () -> Void) {
        self.page = page
        self.starter = starter
        self.closeCover = closeCover
    }

    /// The run on the page: going on, or ended and shown in Results.
    ///
    /// Used by: the cover's screen, the Quiz and Results screens.
    public var run: QuizRun { page.run }
}

// What the Quiz and Results screens' buttons do. Each is for one page, and stops
// the app if called on the other.
extension QuizCover {
    /// Ends the run. Results shows it if anything was answered; with nothing
    /// answered the cover closes, and nothing was saved. Stops if a run of a set
    /// length still has a question left: only an endless run ends early.
    ///
    /// Used by: the Quiz screen (See results on the last question, End quiz).
    public func finish() {
        preconditionFailure("written in S4.12–4.13")
    }

    /// Ends the run and closes the cover, without Results. The answers given
    /// are already saved, and stay.
    ///
    /// Used by: the Quiz screen's ✕, once Quit is confirmed or when nothing was
    /// answered.
    public func quit() {
        preconditionFailure("written in S4.12–4.13")
    }

    /// Closes the cover from Results. The run ended when Results appeared.
    ///
    /// Used by: Results' Done.
    public func close() {
        preconditionFailure("written in S4.12–4.13")
    }

    /// Starts a fresh draw from the finished run's pool, saved as a replay, and
    /// shows its questions in this cover. An endless run's replay is endless.
    /// False, with Results still showing, when the pool gives no question, as
    /// `openQuiz` answers.
    ///
    /// Used by: Results' Same setup again.
    public func sameSetupAgain() -> Bool {
        preconditionFailure("written in S4.12–4.13")
    }

    // CHOICE: Results hands in the misses it lists, so what counts as a miss is
    // worked out in one place.
    /// Starts a run of `misses`, asked exactly as they were, from the finished
    /// run's pool, and shows its questions in this cover. Stops on no misses.
    ///
    /// Used by: Results' Drill these N again.
    public func drillAgain(_ misses: [Question]) {
        preconditionFailure("written in S4.12–4.13")
    }
}
