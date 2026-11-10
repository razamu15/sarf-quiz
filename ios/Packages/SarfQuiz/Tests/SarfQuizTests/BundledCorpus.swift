// The roots hash SarfCore's bundled golden-corpus.json carries, for a parity test to tell a stale dump from a wrong answer.

import Foundation
import Testing

// CHOICE: one shared reader of the hash for the parity tests, not a copy inside each test.
/// What the parity tests read of SarfCore's bundled corpus: the hash of the
/// roots.json it was exported from, which a dump writes beside what it dumped.
///
///     try BundledCorpus.rootsHash()   "sha256:893a…"
///
/// Used by: DrillPresetPlanParityTests (the dump is of the bundled lexicon).
///
/// FUTURE FIX, one corpus hash reader: PoolParityTests, ParseQuestionParityTests,
/// DerivedQuestionParityTests and FromMeaningQuestionParityTests each read the hash
/// themselves; they should read this one.
enum BundledCorpus {
    /// The one field read from golden-corpus.json. Used by: rootsHash().
    private struct CorpusHash: Decodable {
        let rootsHash: String
    }

    // ACCEPTED TRADE-OFF: SarfCore makes no hash public, so this reads its bundle
    // from beside this one, where SwiftPM writes every package's resources. A move
    // of SwiftPM's build folder fails here, loudly.
    /// The hash golden-corpus.json carries.
    ///
    /// Used by: DrillPresetPlanParityTests.theDumpIsOfTheBundledLexicon.
    static func rootsHash(sourceLocation: SourceLocation = #_sourceLocation) throws -> String {
        let sarfCoreBundle = try #require(Bundle(url: Bundle.module.bundleURL
            .deletingLastPathComponent().appending(path: "SarfCore_SarfCore.bundle")),
            "SarfCore's resources are not beside this test bundle", sourceLocation: sourceLocation)
        let corpusURL = try #require(sarfCoreBundle.url(forResource: "golden-corpus", withExtension: "json"),
                                     sourceLocation: sourceLocation)
        return try JSONDecoder().decode(CorpusHash.self, from: try Data(contentsOf: corpusURL)).rootsHash
    }
}
