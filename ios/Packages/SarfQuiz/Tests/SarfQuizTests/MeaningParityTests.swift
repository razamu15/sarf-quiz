// Every English reading the JS gives (Fixtures/meanings.json) is the one MeaningService gives, for every word there is.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Meanings match the JS")
struct MeaningParityTests {
    /// meanings.json as `web-prototype/tools/dump-meanings.mjs` writes it.
    private struct Dump: Decodable {
        let verbMeanings: [ChartReadings]
        let derivedNounMeanings: [DerivedNounReadings]
    }

    /// One chart of a root's form: the reading of each slot that has a word.
    private struct ChartReadings: Decodable {
        let root: String
        let form: VerbForm
        let chart: ChartShape
        let meanings: [String: String]
    }

    /// One root's form: the reading of each derived noun it has, null where the JS has none.
    private struct DerivedNounReadings: Decodable {
        let root: String
        let form: VerbForm
        let meanings: [String: String?]
    }

    /// A word of a chart, by its keys.
    private struct Cell: Hashable {
        let rootKey: String
        let form: VerbForm
        let shape: ChartShape
        let slot: PronounSlot
    }

    /// A derived noun, by its keys.
    private struct Noun: Hashable {
        let rootKey: String
        let form: VerbForm
        let type: DerivedNounType
    }

    private let dump: Dump
    private let lexicon: LexiconService
    private let service: ConjugationService

    init() throws {
        dump = try JSONDecoder().decode(Dump.self, from: try Fixture.data(named: "meanings.json"))
        lexicon = try LexiconService.load()
        service = try ConjugationService.load()
    }

    /// Every word the service has, and nothing else, is in the dump. A stale dump
    /// fails here: regenerate it with `node tools/dump-meanings.mjs`.
    @Test func theDumpHasEveryWordAndOnlyWords() throws {
        var dumped = Set<Cell>()
        for entry in dump.verbMeanings {
            for slotKey in entry.meanings.keys {
                let slot = try #require(PronounSlot(rawValue: slotKey), "\(entry.root) \(slotKey)")
                dumped.insert(Cell(rootKey: entry.root, form: entry.form, shape: entry.chart, slot: slot))
            }
        }
        var words = Set<Cell>()
        for root in lexicon.roots {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    let spec = ConjugationSpec(root: root, form: form, shape: shape)
                    for slot in shape.tense.slots where service.conjugate(spec, slot: slot) != nil {
                        words.insert(Cell(rootKey: root.key, form: form, shape: shape, slot: slot))
                    }
                }
            }
        }
        #expect(dumped.count == words.count)
        #expect(dumped == words)
    }

    @Test func everyVerbReadingMatches() throws {
        var mismatches: [String] = []
        for entry in dump.verbMeanings {
            let root = try #require(lexicon.root(forKey: entry.root), "\(entry.root) is not in the lexicon")
            let spec = ConjugationSpec(root: root, form: entry.form, shape: entry.chart)
            for (slotKey, expected) in entry.meanings {
                let slot = try #require(PronounSlot(rawValue: slotKey))
                let actual = MeaningService.verbMeaning(spec, slot: slot)
                if actual != expected {
                    mismatches.append("\(entry.root) \(entry.form.rawValue) \(entry.chart) \(slotKey): "
                        + "JS \"\(expected)\", Swift \(actual.map { "\"\($0)\"" } ?? "nil")")
                }
            }
        }
        #expect(mismatches.count == 0, "\(mismatches.count) differ, first: \(mismatches.prefix(10))")
    }

    /// Every derived noun the service has, and nothing else, is in the dump.
    @Test func theDumpHasEveryDerivedNounAndOnlyThose() throws {
        var dumped = Set<Noun>()
        for entry in dump.derivedNounMeanings {
            for typeKey in entry.meanings.keys {
                let type = try #require(DerivedNounType(rawValue: typeKey), "\(entry.root) \(typeKey)")
                dumped.insert(Noun(rootKey: entry.root, form: entry.form, type: type))
            }
        }
        var nouns = Set<Noun>()
        for root in lexicon.roots {
            for form in root.recordedForms {
                for type in DerivedNounType.inTheWebPrototype where service.derivedNoun(root, form: form, type: type) != nil {
                    nouns.insert(Noun(rootKey: root.key, form: form, type: type))
                }
            }
        }
        #expect(dumped.count == nouns.count)
        #expect(dumped == nouns)
    }

    @Test func everyDerivedNounReadingMatches() throws {
        var mismatches: [String] = []
        for entry in dump.derivedNounMeanings {
            let root = try #require(lexicon.root(forKey: entry.root), "\(entry.root) is not in the lexicon")
            for (typeKey, expected) in entry.meanings {
                let type = try #require(DerivedNounType(rawValue: typeKey))
                let actual = MeaningService.derivedNounMeaning(root, form: entry.form, type: type)
                if actual != expected {
                    mismatches.append("\(entry.root) \(entry.form.rawValue) \(typeKey): "
                        + "JS \(expected.map { "\"\($0)\"" } ?? "null"), Swift \(actual.map { "\"\($0)\"" } ?? "nil")")
                }
            }
        }
        #expect(mismatches.count == 0, "\(mismatches.count) differ, first: \(mismatches.prefix(10))")
    }

    /// A stative's ism mafʿūl has no English on both sides: four in the lexicon today.
    @Test func theDumpKeepsNoReadingAsNull() {
        let unsaid = dump.derivedNounMeanings.flatMap { $0.meanings.values }.filter { $0 == nil }
        #expect(!unsaid.isEmpty)
    }
}
