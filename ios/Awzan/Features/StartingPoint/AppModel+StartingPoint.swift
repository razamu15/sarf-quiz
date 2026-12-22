// How the app puts the coverage questions up, saves their answer and takes them down.

import SarfQuiz

extension AppModel {
    /// Opens the list of what the student has covered, over every tab, to change it.
    ///
    /// Used by: More's What you've covered row, Home's and Practice's ways to the whole
    /// list; CoverageStoreTests, CoverageVisitTests.
    func openCoverageList() {
        coverageVisit = .fromApp
    }

    /// Saves a new starting point and lands on Home, at its root.
    ///
    /// Used by: the list's Start, through makeStartingPointModel(for:); CoverageVisitTests.
    func saveStartingPoint(_ covered: Coverage, level: StudentLevel) {
        coverage.set(covered, startingLevel: level)
        coverageVisit = nil
        selectedTab = .home
        tabStacks.popToRoot(.home)
    }

    // CHOICE: Done leaves the student on the screen they opened the list from.
    /// Saves the changes to what is covered and takes the list down.
    ///
    /// Used by: the list's Done, through makeStartingPointModel(for:); CoverageVisitTests.
    func saveCoverageChanges(_ covered: Coverage) {
        coverage.set(covered)
        coverageVisit = nil
    }

    /// A new model of the coverage questions, as `visit` opens them.
    ///
    /// Used by: the starting point screen; CoverageVisitTests.
    func makeStartingPointModel(for visit: CoverageVisit) -> StartingPointModel {
        StartingPointModel(
            visit: visit, covered: coverage.coverage,
            words: StartingPointWords.make(tables: coverageExamples, lexicon: lexicon, conjugation: conjugation),
            playableTypes: playableTypes,
            start: { self.saveStartingPoint($0, level: $1) },
            done: { self.saveCoverageChanges($0) })
    }
}
