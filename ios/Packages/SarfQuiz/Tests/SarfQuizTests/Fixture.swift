// Reads the JS dumps in Fixtures/, for the tests that check SarfQuiz against them.

import Foundation
import Testing

/// A file from the `Fixtures` folder, read by its name.
///
///     let pools = try Fixture.data(named: "plan-pools.json")
///
/// A missing file fails the test that asked for it, naming the file.
///
/// Used by: FixtureTests, and every test that checks SarfQuiz against a JS dump.
enum Fixture {
    static func data(named name: String, sourceLocation: SourceLocation = #_sourceLocation) throws -> Data {
        let url = try #require(
            Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Fixtures"),
            "no fixture \(name) in Tests/SarfQuizTests/Fixtures",
            sourceLocation: sourceLocation)
        return try Data(contentsOf: url)
    }
}
