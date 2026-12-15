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
        guard case .quiz(let run) = page else { preconditionFailure("finish() is for the quiz page") }
        if !run.isEndless, run.answers.count < run.questions.count {
            preconditionFailure("finish() with a question left in a run of a set length")
        }
        run.end(.finished)
        // A session with nothing answered has no Results to show.
        if run.answers.isEmpty {
            closeCover()
        } else {
            page = .results(run)
        }
    }

    /// Ends the run as quit. Results shows the questions answered so far; with
    /// nothing answered the cover closes. The answers given are already saved, and stay.
    ///
    /// Used by: the Quiz screen's ✕ and Quit, once Quit is confirmed or when nothing
    /// was answered.
    public func quit() {
        guard case .quiz(let run) = page else { preconditionFailure("quit() is for the quiz page") }
        run.end(.quit)
        // A session with nothing answered has no Results to show.
        if run.answers.isEmpty {
            closeCover()
        } else {
            page = .results(run)
        }
    }

    /// Closes the cover from Results. The run ended when Results appeared.
    ///
    /// Used by: Results' Done.
    public func close() {
        guard case .results = page else { preconditionFailure("close() is for Results") }
        closeCover()
    }

    // CHOICE: a replay asks the doer as its run did, not as the setting says now:
    // it is the same setup.
    /// Starts a fresh draw from the finished run's pool, saved as a replay, and
    /// shows its questions in this cover. An endless run's replay is endless.
    /// False, with Results still showing, when the pool gives no question, as
    /// `openQuiz` answers.
    ///
    /// Used by: Results' Same setup again.
    public func sameSetupAgain() -> Bool {
        guard case .results(let run) = page else { preconditionFailure("sameSetupAgain() is for Results") }
        guard let replay = starter.start(drawingFrom: run.pool, as: .replay,
                                         doerQuestionStyle: run.doerQuestionStyle) else { return false }
        page = .quiz(replay)
        return true
    }

    // CHOICE: Results hands in the misses it lists, so what counts as a miss is
    // worked out in one place.
    /// Starts a run of `misses`, asked exactly as they were, from the finished
    /// run's pool, and shows its questions in this cover. Stops on no misses.
    ///
    /// Used by: its tests; no screen calls it.
    public func drillAgain(_ misses: [Question]) {
        guard case .results(let run) = page else { preconditionFailure("drillAgain(_:) is for Results") }
        guard !misses.isEmpty else { preconditionFailure("drillAgain(_:) with no misses") }
        page = .quiz(starter.start(asking: misses, from: run.pool, doerQuestionStyle: run.doerQuestionStyle))
    }
}
