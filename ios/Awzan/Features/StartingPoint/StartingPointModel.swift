// What the coverage questions show and do: the level picked, the list being ticked, and saving it.

import Observation
import SarfCore
import SarfQuiz

/// The level question and the list after it. Nothing is saved until the list's own button.
///
///     first launch    level question ⇄ list → Start: Home
///     from the app    list → Done
///                     list → Choose a different starting point → level question → list → Start
///
/// Used by: the starting point screen (keeps one in its state),
/// AppModel.makeStartingPointModel(for:); StartingPointModelTests.
@MainActor @Observable
final class StartingPointModel {
    /// The words the cards and rows show.
    let words: StartingPointWords

    private(set) var step: StartingPointStep
    /// The level picked on the question; nil until one is.
    private(set) var pickedLevel: StudentLevel?
    /// The list of what is saved, kept with its ticks while the student looks at another
    /// starting point; nil when there was no coverage to open on.
    private var savedCoverageList: CoverageList?

    @ObservationIgnored private let playableTypes: [VerbType]
    @ObservationIgnored private let start: @MainActor (Coverage, StudentLevel) -> Void
    @ObservationIgnored private let done: @MainActor (Coverage) -> Void

    // CHOICE: opened from the app with no coverage saved, as on a screenshot launch, it asks
    // the level first: there is nothing to fill a list with.
    /// - Parameters:
    ///   - covered: what is saved; nil when the student was never asked.
    ///   - playableTypes: the engine types that can be drilled now.
    ///   - start: saves a new starting point and its level, and lands on Home.
    ///   - done: saves the changes to what was covered.
    init(visit: CoverageVisit, covered: Coverage?, words: StartingPointWords, playableTypes: [VerbType],
         start: @escaping @MainActor (Coverage, StudentLevel) -> Void,
         done: @escaping @MainActor (Coverage) -> Void) {
        self.words = words
        self.playableTypes = playableTypes
        self.start = start
        self.done = done
        switch (visit, covered) {
        case (.fromApp, let covered?):
            step = .list(CoverageList(changing: covered, playableTypes: playableTypes))
        case (.fromApp, nil), (.firstLaunch, _):
            step = .levelQuestion
        }
    }

    // MARK: The level question

    /// Used by: the level cards.
    func pick(_ level: StudentLevel) {
        pickedLevel = level
    }

    /// Shows the list filled with the picked level's starting point.
    ///
    /// Used by: Continue, which is off until a level is picked.
    func continueToList() {
        guard let pickedLevel else { return }
        step = .list(CoverageList(startingAt: pickedLevel, playableTypes: playableTypes))
    }

    // MARK: The list

    /// Changes the list on screen.
    ///
    ///     change { $0.toggle(CoverageListChart.command) }
    ///
    /// Used by: every tick and chevron of the list.
    func change(_ change: (inout CoverageList) -> Void) {
        guard case .list(var list) = step else { return }
        change(&list)
        step = .list(list)
    }

    // CHOICE: this is the intermediate starting point, so that is the level Start saves.
    /// Swaps the beginner's list for the intermediate one, with its own starting point.
    ///
    /// Used by: the beginner list's I've covered more.
    func coverMore() {
        pick(.intermediate)
        continueToList()
    }

    /// Shows the level question, keeping the list to come back to.
    ///
    /// Used by: the foot of the list opened from the app.
    func chooseDifferentStartingPoint() {
        guard case .list(let list) = step else { return }
        savedCoverageList = list
        pickedLevel = nil
        step = .levelQuestion
    }

    /// Whether Back shows: on a list the level question filled in, and on the question when
    /// the student came to it from the list of what is saved.
    ///
    /// Used by: the starting point screen, goBack().
    var canGoBack: Bool {
        switch step {
        case .levelQuestion: savedCoverageList != nil
        case .list(let list):
            switch list.purpose {
            case .startingPoint: true
            case .savedCoverage: false
            }
        }
    }

    /// From a new list to the level question, its level still picked, and from there to the
    /// list of what is saved.
    ///
    /// Used by: Back.
    func goBack() {
        guard canGoBack else { return }
        switch step {
        case .list:
            step = .levelQuestion
        case .levelQuestion:
            guard let savedCoverageList else { return }
            step = .list(savedCoverageList)
            self.savedCoverageList = nil
        }
    }

    /// Saves the list and takes the questions down. Does nothing while the list has a gap.
    ///
    /// Used by: the list's Start and Done.
    func finish() {
        guard case .list(let list) = step, list.gap == nil else { return }
        switch list.purpose {
        case .startingPoint(let level): start(list.coverage, level)
        case .savedCoverage:            done(list.coverage)
        }
    }
}
