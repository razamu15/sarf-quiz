// A word's identity, made from real roots, read one fact at a time, and saved
// and read back.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private func lexicon() throws -> LexiconService { try LexiconService.load() }

private func root(_ key: String) throws -> Root {
    try #require(try lexicon().root(forKey: key), "\(key) is not in the lexicon")
}

private let pastActive3mp = WordPosition.chartCell(shape: .madiMalum, slot: .p3mp)

private func json(_ value: some Encodable) throws -> String {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    return String(decoding: try encoder.encode(value), as: UTF8.self)
}

@Suite("Word specs")
struct WordSpecTests {
    @Test func aChartCellKeepsItsRootFormTypeAndBab() throws {
        let spec = WordSpec(root: try root("كتب"), form: .i, position: pastActive3mp)
        #expect(spec.rootKey == "كتب")
        #expect(spec.form == .i)
        #expect(spec.verbType == .salim)
        #expect(spec.bab == .au)
        #expect(spec.position == pastActive3mp)
    }

    @Test func aMazeedFormHasNoBab() throws {
        let spec = WordSpec(root: try root("كتب"), form: .ii, position: pastActive3mp)
        #expect(spec.bab == nil)
    }

    /// The type is the one the engine uses, not the group a student picks.
    @Test func theVerbTypeIsTheGranularOne() throws {
        let hollow = try #require(try lexicon().roots.first { $0.verbType == .ajwafWaw })
        let spec = WordSpec(root: hollow, form: .i, position: pastActive3mp)
        #expect(spec.rootKey == hollow.key)
        #expect(spec.verbType == .ajwafWaw)
        #expect(spec.verbType.group == .ajwaf)
    }

    @Test func aChartCellReadsAsItsParts() throws {
        let past = WordSpec(root: try root("كتب"), form: .i, position: pastActive3mp)
        #expect(past.shape == .madiMalum)
        #expect(past.tense == .madi)
        #expect(past.voice == .malum)
        #expect(past.slot == .p3mp)
        #expect(past.derivedNounType == nil)

        let present = WordSpec(
            root: try root("كتب"), form: .i,
            position: .chartCell(shape: ChartShape(tense: .mudari, voice: .majhul, mood: .nasb)!, slot: .p2ms))
        #expect(present.tense == .mudari)
        #expect(present.voice == .majhul)
        #expect(present.mood == .nasb)
    }

    /// The past and the command have no mood: nil, "does not apply". The command
    /// does have a voice (active) and a tense.
    @Test func aPastCellHasNoMood() throws {
        let past = WordSpec(root: try root("كتب"), form: .i, position: pastActive3mp)
        #expect(past.mood == nil)
        let command = WordSpec(
            root: try root("كتب"), form: .i,
            position: .chartCell(shape: ChartShape(tense: .amr, voice: .malum, mood: nil)!, slot: .p2ms))
        #expect(command.mood == nil)
        #expect(command.tense == .amr)
        #expect(command.voice == .malum)
    }

    @Test func aDerivedNounHasNoChartFacts() throws {
        let spec = WordSpec(root: try root("كتب"), form: .i, position: .derivedNoun(type: .ismFail))
        #expect(spec.derivedNounType == .ismFail)
        #expect(spec.shape == nil)
        #expect(spec.tense == nil)
        #expect(spec.voice == nil)
        #expect(spec.mood == nil)
        #expect(spec.slot == nil)
    }
}

/// What is saved is a contract: these are the keys and values on disk.
@Suite("Saved word specs")
struct WordSpecStorageTests {
    @Test func aChartCellIsSavedLikeThis() throws {
        let spec = WordSpec(root: try root("كتب"), form: .i, position: pastActive3mp)
        #expect(try json(spec) ==
            #"{"bab":"au","form":"I","position":{"chartCell":{"shape":{"mood":null,"tense":"madi","voice":"malum"},"slot":"3mp"}},"rootKey":"كتب","verbType":"salim"}"#)
    }

    @Test func aDerivedNounIsSavedLikeThis() throws {
        let spec = WordSpec(root: try root("كتب"), form: .ii, position: .derivedNoun(type: .masdar))
        #expect(try json(spec) ==
            #"{"form":"II","position":{"derivedNoun":{"type":"masdar"}},"rootKey":"كتب","verbType":"salim"}"#)
    }

    /// Every root in every form it has, at every cell and noun, comes back equal.
    @Test func everyKindOfWordReadsBackEqual() throws {
        var positions: [WordPosition] = DerivedNounType.allCases.map { .derivedNoun(type: $0) }
        for shape in ChartShape.all {
            for slot in shape.tense.slots { positions.append(.chartCell(shape: shape, slot: slot)) }
        }
        var seen = Set<VerbType>()
        var checked = 0
        for root in try lexicon().roots where seen.insert(root.verbType).inserted {
            for form in root.recordedForms {
                for position in positions {
                    let spec = WordSpec(root: root, form: form, position: position)
                    let back = try JSONDecoder().decode(WordSpec.self, from: JSONEncoder().encode(spec))
                    #expect(back == spec)
                    checked += 1
                }
            }
        }
        #expect(seen.count == VerbType.allCases.count)
        #expect(checked > 1_000)
    }

    /// A saved word is read without the lexicon: its root may be gone.
    @Test func aWordWhoseRootIsGoneStillReads() throws {
        let saved = #"{"bab":"ai","form":"I","position":{"derivedNoun":{"type":"ismFail"}},"rootKey":"ززز","verbType":"salim"}"#
        let spec = try JSONDecoder().decode(WordSpec.self, from: Data(saved.utf8))
        #expect(spec.rootKey == "ززز")
        #expect(spec.bab == .ai)
        #expect(spec.derivedNounType == .ismFail)
    }

    /// The chart is judged by `ChartShape`, here as everywhere: the command has no
    /// passive, and the past has no mood.
    @Test func aChartThatCannotExistIsRefused() {
        let cells = [
            #"{"shape":{"mood":null,"tense":"amr","voice":"majhul"},"slot":"2ms"}"#,
            #"{"shape":{"mood":"nasb","tense":"madi","voice":"malum"},"slot":"3ms"}"#,
        ]
        for cell in cells {
            let saved = #"{"bab":"au","form":"I","position":{"chartCell":"# + cell + #"},"rootKey":"كتب","verbType":"salim"}"#
            #expect(throws: DecodingError.self) { try JSONDecoder().decode(WordSpec.self, from: Data(saved.utf8)) }
        }
    }
}
