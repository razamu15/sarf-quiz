// Each Home drill's plan against the JS's (Fixtures/drill-plans.json), for four lists of playable types, and the words its pool holds.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Drill plans match the JS")
struct DrillPresetPlanParityTests {
    /// drill-plans.json as `web-prototype/tools/dump-drill-plans.mjs` writes it.
    ///
    /// Used by: the tests below.
    private struct Dump: Decodable {
        let rootsHash: String
        let wordsPerDrill: Int
        let cases: [DumpedCase]
    }

    /// One list of playable types, the gate it came from (nil for a list written
    /// out), and every drill planned for it.
    ///
    /// Used by: Dump.
    private struct DumpedCase: Decodable {
        let name: String
        let gate: DumpedGate?
        let playableTypes: [VerbType]
        let drills: [DumpedDrill]
    }

    /// A gate under the JS's names. Used by: DumpedCase.
    private struct DumpedGate: Decodable {
        let mahmuz: Bool
        let lafif: Bool
    }

    /// One drill: its id, its plan as the JS's `planOf` makes it, whether Home
    /// would offer it, and how many cells its pool holds.
    ///
    /// Used by: DumpedCase.
    private struct DumpedDrill: Decodable {
        let preset: String
        let plan: DumpedPlan
        let available: Bool
        let cells: Int
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let conjugation: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "drill-plans.json"))
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
    }

    /// The Swift drill a dumped one names.
    ///
    /// Used by: the tests below.
    private func drill(_ dumped: DumpedDrill) throws -> DrillPreset {
        try #require(DrillPreset(rawValue: dumped.preset), "no Swift drill \(dumped.preset)")
    }

    /// The dump was made from the lexicon this package reads. Checked first, so an
    /// edited lexicon fails here and not as a dozen wrong counts.
    @Test func theDumpIsOfTheBundledLexicon() throws {
        #expect(dump.rootsHash == (try BundledCorpus.rootsHash()),
                "stale: regenerate with node web-prototype/tools/dump-drill-plans.mjs")
    }

    /// Every list plans every drill, in the order Swift declares them, so a drill
    /// Swift has and the dump lacks can't pass unseen.
    @Test func everyListPlansEveryDrill() {
        #expect(dump.cases.count == 4)
        for dumped in dump.cases {
            #expect(dumped.drills.map(\.preset) == DrillPreset.allCases.map(\.rawValue), "\(dumped.name)")
        }
    }

    /// The JS plays the types Swift plays under each gate, so the lists mean the same in both.
    @Test func eachGateGivesTheTypesSwiftPlays() throws {
        let gated = dump.cases.compactMap { dumped in dumped.gate.map { (dumped, $0) } }
        #expect(gated.count == 2)
        for (dumped, gate) in gated {
            let swiftPlays = lexicon.availableTypes(gate: ContentGate(mahmuz: gate.mahmuz, lafif: gate.lafif),
                                                    conjugation: conjugation)
            #expect(Set(dumped.playableTypes) == Set(swiftPlays), "\(dumped.name)")
        }
    }

    // ACCEPTED TRADE-OFF, Mazīd fīhi's majhūl: every JS drill is maʿrūf only, and the
    // app's Mazīd fīhi drill also deals majhūl. The plans are compared with the
    // drill's own voices, and the pools in the JS's voices.
    /// A drill's plan with these voices in place of its own.
    ///
    /// Used by: everyPoolHoldsTheJSWords.
    private func voiced(_ plan: QuizPlan, _ voices: Set<Voice>) -> QuizPlan {
        QuizPlan(quizType: plan.quizType, tenses: plan.tenses, voices: voices, moods: plan.moods, forms: plan.forms,
                 verbTypes: plan.verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: plan.length)
    }

    /// Each drill's plan is the JS's: the same quiz type, charts, forms and verb
    /// types, in the drill's own voices. The JS plan keeps `quizPlan`'s default
    /// count, which its drill never reads; it draws `wordsPerDrill` words, and
    /// Swift's plan says so.
    @Test func everyPlanMatches() throws {
        var mismatches: [String] = []
        for dumped in dump.cases {
            for dumpedDrill in dumped.drills {
                let js = dumpedDrill.plan.quizPlan
                #expect(js.voices == [.malum], "\(dumped.name) · \(dumpedDrill.preset): the JS drill is maʿrūf only")
                let expected = QuizPlan(quizType: js.quizType, tenses: js.tenses,
                                        voices: try drill(dumpedDrill).voices, moods: js.moods,
                                        forms: js.forms, verbTypes: js.verbTypes,
                                        derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(dump.wordsPerDrill))
                let plan = try drill(dumpedDrill).plan(playableTypes: dumped.playableTypes)
                if plan != expected {
                    mismatches.append("\(dumped.name) · \(dumpedDrill.preset): JS \(expected), Swift \(plan)")
                }
            }
        }
        #expect(mismatches.isEmpty, "\(mismatches.count) differ: \(mismatches)")
    }

    /// Each drill's pool, in the JS's voices, holds as many words as the JS's, so
    /// Home offers the drills the JS offers.
    @Test func everyPoolHoldsTheJSWords() throws {
        var mismatches: [String] = []
        for dumped in dump.cases {
            for dumpedDrill in dumped.drills {
                let plan = voiced(try drill(dumpedDrill).plan(playableTypes: dumped.playableTypes),
                                  dumpedDrill.plan.quizPlan.voices)
                let pool = WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
                // The JS pool reads a plan with no verb types as every playable type; this one admits no words.
                let expectedWords = plan.verbTypes.isEmpty ? 0 : dumpedDrill.cells
                let expectedOffered = plan.verbTypes.isEmpty ? false : dumpedDrill.available
                if pool.wordCount != expectedWords || (pool.wordCount > 0) != expectedOffered {
                    mismatches.append("\(dumped.name) · \(dumpedDrill.preset): JS \(dumpedDrill.cells) cells, "
                                      + "Swift \(pool.wordCount)")
                }
            }
        }
        #expect(mismatches.isEmpty, "\(mismatches.count) differ: \(mismatches)")
    }

    /// The one list where a drill keeps no type is in the dump, so the line above
    /// that reads it is reached.
    @Test func oneDrillKeepsNoType() throws {
        let emptied = try dump.cases.flatMap { dumped in
            try dumped.drills.filter { try drill($0).plan(playableTypes: dumped.playableTypes).verbTypes.isEmpty }
                .map { "\(dumped.name) · \($0.preset)" }
        }
        #expect(emptied == ["sālim alone · mutall"])
    }
}
