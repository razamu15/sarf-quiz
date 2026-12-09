// A service with one engine the app doesn't use yet, so a test can run it before its group is switched on.

@testable import SarfCore

extension ConjugationService {
    /// The service `load()` builds, except that `engine` answers for `group`.
    /// Every other group is wired as `engineBacking` says: its own engine, the
    /// corpus stand-in reading `corpus`, or nothing.
    ///
    ///     try ConjugationService.withEngine(MudaafConjugator(), for: .mudaaf, corpus: corpus)
    ///
    /// A group with nothing behind it (lafīf) can't take one this way: the
    /// service refuses to build.
    ///
    /// Used by: WithEngineTests, CorpusComparisonTests, CorpusLoaderTests and
    /// StandInTests (to try the stand-in), and each engine's parity test, before
    /// and after its group is switched to `.engine`.
    ///
    /// FUTURE FIX, one engine wiring: the loop below repeats `load`'s wiring, because `load` takes
    /// no engine. If `load` ever wires by more than `engineBacking`, change both,
    /// or let `load` take the engine and drop this loop.
    static func withEngine(_ engine: any VerbTypeConjugator, for group: VerbTypeGroup,
                           corpus: GoldenCorpus) throws -> ConjugationService {
        let standIn = CorpusConjugator(corpus: corpus)
        var conjugators: [VerbTypeGroup: any VerbTypeConjugator] = [:]
        for other in VerbTypeGroup.allCases {
            switch engineBacking(for: other) {
            case .engine:  conjugators[other] = engines[other]
            case .corpus:  conjugators[other] = standIn
            case .unbuilt: break
            }
        }
        conjugators[group] = engine
        return try ConjugationService(conjugators: conjugators)
    }
}
