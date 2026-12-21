// The debug launch switch that starts the app on a chosen coverage, for screenshots and launch tests.

#if DEBUG
import SarfQuiz

/// What `AWZAN_COVERAGE` asks a debug launch for: a level's starting point, or no
/// coverage at all. With the switch set, nothing is read from or saved to the device.
///
///     SIMCTL_CHILD_AWZAN_COVERAGE=beginner xcrun simctl launch "Awzan Agents" com.awzan.Awzan
///     beginner, intermediate, advanced    that level's starting point
///     none                                never asked
///
/// Any other value stops the app.
///
/// Used by: AwzanApp.
enum LaunchCoverage {
    static let switchName = "AWZAN_COVERAGE"
    /// The value that asks for no coverage.
    static let noneName = "none"

    /// A store in memory when the switch is set, so the launch neither reads nor
    /// changes what the device has saved; nil when it is not set.
    ///
    /// Used by: AwzanApp, before the app model loads.
    static func storage(environment: [String: String]) -> (any CoverageStorage)? {
        environment[switchName] == nil ? nil : CoverageStorageInMemory()
    }

    /// Sets the level's starting point the switch names; `none` and no switch set nothing.
    ///
    /// Used by: AwzanApp, once the app model has loaded.
    @MainActor static func seed(_ model: AppModel, environment: [String: String]) {
        guard let name = environment[switchName], name != noneName else { return }
        guard let level = StudentLevel(rawValue: name) else {
            fatalError("\(switchName)=\(name) is not \(noneName) or one of \(StudentLevel.allCases.map(\.rawValue))")
        }
        model.coverage.set(Coverage.startingPoint(for: level), startingLevel: level)
        // The model decided at launch, before this coverage was set, that the questions were due.
        model.coverageVisit = nil
    }
}
#endif
