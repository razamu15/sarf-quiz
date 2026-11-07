// A stop in Sources/SarfQuiz/Rules is a preconditionFailure or a fatalError, never an assertion, which a release build drops.

import Foundation
import Testing

@Suite("A stop in Rules is never an assertion")
struct RulesStopsTests {
    /// Every Swift file in `Sources/SarfQuiz/Rules`, with its text, found from
    /// this file's own path.
    ///
    /// Used by: the test below.
    private static func rulesSources() throws -> [(name: String, text: String)] {
        var packageRoot = URL(fileURLWithPath: #filePath)
        for _ in 0..<3 { packageRoot.deleteLastPathComponent() }
        let rules = packageRoot.appending(path: "Sources/SarfQuiz/Rules")
        let names = try FileManager.default.contentsOfDirectory(atPath: rules.path)
            .filter { $0.hasSuffix(".swift") }
            .sorted()
        return try names.map { name in
            (name, try String(contentsOf: rules.appending(path: name), encoding: .utf8))
        }
    }

    // CHOICE: the source is read, because no test run tells an assertion from a
    // stop: the tests run in debug, where both trap. It reads Rules alone, where
    // relevance's stops and the ones it leans on are.
    /// An exit test passes for an assertion too, so each stop's exit test can't
    /// catch one written in its place.
    @Test func noRuleStopsWithAnAssertion() throws {
        let files = try Self.rulesSources()
        #expect(files.contains { $0.name == "Relevance+Decide.swift" }, "no Rules folder beside this package's tests")
        for file in files {
            #expect(!file.text.contains("assert(") && !file.text.contains("assertionFailure("),
                    "\(file.name) stops with an assertion, which a release build drops")
        }
    }
}
