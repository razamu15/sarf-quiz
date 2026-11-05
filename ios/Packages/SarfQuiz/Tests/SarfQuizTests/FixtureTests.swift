// The Fixtures folder reaches the test bundle, and asking for a file that is not
// there fails the test.

import Foundation
import Testing

@Suite("Fixtures")
struct FixtureTests {
    /// The folder's README is copied with it, so a dump beside it is read the same way.
    @Test func theFolderIsInTheTestBundle() throws {
        let readme = try Fixture.data(named: "README.md")
        #expect(String(decoding: readme, as: UTF8.self).hasPrefix("# Fixtures\n"))
    }

    /// The failure names the file it looked for, and points at the test that asked.
    @Test func aMissingFixtureFailsTheTest() throws {
        try withKnownIssue {
            _ = try Fixture.data(named: "no-such-dump.json")
        } matching: { issue in
            issue.comments.contains { $0.rawValue.contains("no-such-dump.json") }
                && issue.sourceLocation?.fileName == "FixtureTests.swift"
        }
    }
}
