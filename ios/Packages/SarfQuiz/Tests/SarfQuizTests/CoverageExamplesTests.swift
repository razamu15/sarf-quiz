// The words that show each table, and the common verbs, checked against the lexicon that has them.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Coverage examples")
struct CoverageExamplesTests {
    @Test func theWordsOfEachTable() throws {
        let examples = CoverageExamples.make(lexicon: try LexiconService.load(), conjugation: try ConjugationService.load())
        let expected: [CoveredTable: [String]] = [
            .past: ["كَتَبَ", "كَتَبَا", "كَتَبُوا"],
            .present: ["يَكْتُبُ", "يَكْتُبَانِ", "يَكْتُبُونَ"],
            .mansubAndMajzum: ["يَكْتُبَ", "يَكْتُبْ", "يَكْتُبُوا"],
            .command: ["اُكْتُبْ", "اُكْتُبَا", "اُكْتُبُوا"],
            .passivePast: ["كُتِبَ", "كُتِبَا", "كُتِبُوا"],
            .passivePresent: ["يُكْتَبُ", "يُكْتَبَانِ", "يُكْتَبُونَ"],
            .derivedNouns: ["كَاتِب", "مَكْتُوب", "كِتَابَة"],
        ]
        #expect(expected.count == CoveredTable.allCases.count)
        for table in CoveredTable.allCases {
            #expect(examples.words(for: table) == expected[table], "\(table)")
        }
    }

    /// The app's own lexicon gives the same words.
    @Test func theAppsLexiconGivesThreeWordsOfEachTable() throws {
        let examples = CoverageExamples.make(lexicon: try LexiconService.load(.importedLexicon),
                                             conjugation: try ConjugationService.load(for: .importedLexicon))
        for table in CoveredTable.allCases {
            #expect(examples.words(for: table).count == 3, "\(table)")
        }
        #expect(examples.words(for: .past) == ["كَتَبَ", "كَتَبَا", "كَتَبُوا"])
    }

    /// Only marked verbs, in the lexicon's order; نَصَرَ is not marked here, and nothing stands in for it.
    @Test func theCommonVerbsAreTheMarkedOnes() throws {
        let examples = CoverageExamples.make(lexicon: try CommonVerbLexicon.load(), conjugation: try ConjugationService.load())
        #expect(examples.commonVerbs == ["كَتَبَ", "جَلَسَ"])
    }
}
