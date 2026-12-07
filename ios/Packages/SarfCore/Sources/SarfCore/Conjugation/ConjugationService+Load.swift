// Building the service the app uses.

import Foundation

extension ConjugationService {
    /// The groups whose own engine is written. Flipping a group to `.engine` in
    /// `engineBacking` needs its entry here too.
    static let engines: [VerbTypeGroup: any VerbTypeConjugator] = [
        .salim: SalimConjugator(),
        .mahmuz: MahmuzConjugator(),
        .mudaaf: MudaafConjugator(),
        .mithal: MithalConjugator(),
        .ajwaf: AjwafConjugator(),
        .naqis: NaqisConjugator(),
    ]

    /// The service for one bundled lexicon, wired the way `engineBacking` says:
    /// each group answers from its own engine or from the corpus, and a group
    /// with neither has no words.
    ///
    /// For the engines' reference set, the corpus is read and must have been
    /// exported from the bundled roots.json. The imported lexicon has no corpus,
    /// so it is never read, and the load fails if any group still answers from one.
    ///
    /// Used by: AppModel (once, after the lexicon, for the same file), the
    /// previews and the tests.
    public static func load(for lexicon: BundledLexicon = .engineReferenceSet) throws -> ConjugationService {
        switch lexicon {
        case .engineReferenceSet:
            return try load(rootsData: bundledData("roots"), corpusData: bundledData("golden-corpus"))
        case .importedLexicon:
            return try wired { group in throw ConjugationError.noCorpusForLexicon(group: group) }
        }
    }

    /// Internal so tests can pass in small files.
    static func load(rootsData: Data, corpusData: Data) throws -> ConjugationService {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: corpusData)
        let actual = contentHash(of: rootsData)
        guard actual == corpus.rootsHash else {
            throw ConjugationError.corpusStale(expected: corpus.rootsHash, actual: actual)
        }
        let standIn = CorpusConjugator(corpus: corpus)
        return try wired { _ in standIn }
    }

    /// The service with each group's engine, `corpusStandIn`'s answer for a group
    /// backed by the corpus, and nothing for an unbuilt one.
    ///
    /// Used by: both loads above.
    private static func wired(
        corpusStandIn: (VerbTypeGroup) throws -> any VerbTypeConjugator
    ) throws -> ConjugationService {
        var conjugators: [VerbTypeGroup: any VerbTypeConjugator] = [:]
        for group in VerbTypeGroup.allCases {
            switch engineBacking(for: group) {
            case .engine:  conjugators[group] = engines[group]
            case .corpus:  conjugators[group] = try corpusStandIn(group)
            case .unbuilt: break
            }
        }
        return try ConjugationService(conjugators: conjugators)
    }

    private static func bundledData(_ name: String) throws -> Data {
        guard let url = Bundle.module.url(forResource: name, withExtension: "json") else {
            throw ConjugationError.resourceMissing("\(name).json")
        }
        return try Data(contentsOf: url)
    }
}
