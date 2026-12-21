// How the app opens the list of what the student has covered.

extension AppModel {
    /// Asks for the list of what the student has covered, to change it.
    ///
    /// Used by: Home's and Practice's ways to the whole list, through RootView; CoverageStoreTests.
    func openCoverageList() {
        coverageVisit = .fromApp
    }
}
