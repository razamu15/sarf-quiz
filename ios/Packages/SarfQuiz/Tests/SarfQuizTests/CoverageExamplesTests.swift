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

    /// Three verbs of each kind with an engine, from the app's lexicon, in its order. The sound three are not
    /// the common verbs' three.
    @Test func threeVerbsOfEachKind() throws {
        let examples = CoverageExamples.make(lexicon: try LexiconService.load(.importedLexicon),
                                             conjugation: try ConjugationService.load(for: .importedLexicon))
        #expect(examples.words(for: .salim) == ["قَتَلَ", "ظَهَرَ", "سَلِمَ"])
        #expect(examples.words(for: .mudaaf) == ["مَدَّ", "رَدَّ", "ظَلَّ"])
        #expect(examples.words(for: .mithal) == ["وَجَبَ", "وَصَلَ", "وَجَدَ"])
        #expect(examples.words(for: .ajwaf) == ["قَالَ", "نَامَ", "خَافَ"])
        #expect(examples.words(for: .naqis) == ["دَعَا", "بَهَا", "سَمَا"])
        #expect(examples.words(for: .mahmuz).count == 3)
        // No engine conjugates lafīf yet, so it has no words.
        #expect(examples.words(for: .lafif).isEmpty)
    }

    /// Fewer than three verbs of a kind are given as they are, and a kind with none has none.
    @Test func aKindWithFewerVerbsShowsFewer() throws {
        let examples = CoverageExamples.make(lexicon: try CommonVerbLexicon.load(), conjugation: try ConjugationService.load())
        #expect(examples.words(for: .salim) == ["نَصَرَ"])
        #expect(examples.words(for: .ajwaf).isEmpty)
    }
}
