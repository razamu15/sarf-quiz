// The saved history's stored names: its version, its entities, every column and every link, typed out.

import SwiftData
import Testing
@testable import Awzan

/// A stored name can't change without a migration, so each one is written out here.
@Suite("History schema")
struct HistorySchemaTests {
    private let schema = Schema(versionedSchema: HistorySchemaV1.self)

    /// One entity of the schema, by its stored name, or the test fails.
    ///
    /// Used by: the column and link tests below.
    private func entity(_ name: String) throws -> Schema.Entity {
        try #require(schema.entities.first { $0.name == name }, "\(name) is not in the schema")
    }

    /// Each column's stored name, with its type as SwiftData reports it: `Optional<Date>`
    /// for one that may be nil.
    ///
    /// Used by: the three column tests below.
    private func columns(of entity: Schema.Entity) -> [String: String] {
        Dictionary(uniqueKeysWithValues: entity.attributes.map { ($0.name, "\($0.valueType)") })
    }

    /// Each link's stored name: one or many, to what, what deleting the owner does,
    /// and the link that points back.
    ///
    /// Used by: theLinksAndWhatDeletingDoes.
    private func links(of entity: Schema.Entity) -> [String: String] {
        Dictionary(uniqueKeysWithValues: entity.relationships.map { link in
            (link.name, [link.isToOneRelationship ? "one" : "many", link.destination,
                         link.deleteRule.rawValue, link.inverseName ?? "no inverse"].joined(separator: " "))
        })
    }

    @Test func theVersionIsOnePointZero() {
        #expect(HistorySchemaV1.versionIdentifier == Schema.Version(1, 0, 0))
    }

    @Test func theThreeEntitiesSavedNames() {
        #expect(Set(schema.entities.map(\.name)) == ["SavedSession", "SavedAnswer", "SavedVerdict"])
    }

    /// The version names each of its records itself, not only through the links between them.
    @Test func theVersionListsItsThreeRecords() {
        #expect(Set(HistorySchemaV1.models.map { "\($0)" }) == ["SavedSession", "SavedAnswer", "SavedVerdict"])
    }

    /// The records the app uses are declared inside version 1, so a later version can leave them as they shipped.
    @Test func theRecordsTheAppUsesAreVersionOnes() {
        let records: [Any.Type] = [SavedSession.self, SavedAnswer.self, SavedVerdict.self]
        #expect(records.map { String(reflecting: $0) } == [
            "Awzan.HistorySchemaV1.SavedSession", "Awzan.HistorySchemaV1.SavedAnswer", "Awzan.HistorySchemaV1.SavedVerdict",
        ])
    }

    @Test func aSessionsColumns() throws {
        let saved = columns(of: try entity("SavedSession"))
        #expect(saved == [
            "sessionKind": "String",
            "plan": "Data",
            "startedAt": "Date",
            "endedAt": "Optional<Date>",
        ])
    }

    @Test func anAnswersColumns() throws {
        let saved = columns(of: try entity("SavedAnswer"))
        #expect(saved == [
            "answer": "Data",
            "answeredAt": "Date",
        ])
    }

    /// The flat index: nine facts of the word, then the quiz type, the category,
    /// the verdict and when. Nil only where a fact can not apply.
    @Test func aVerdictsColumns() throws {
        let saved = columns(of: try entity("SavedVerdict"))
        #expect(saved == [
            "rootKey": "String",
            "form": "String",
            "verbType": "String",
            "bab": "Optional<String>",
            "tense": "Optional<String>",
            "voice": "Optional<String>",
            "mood": "Optional<String>",
            "slot": "Optional<String>",
            "derivedNounType": "Optional<String>",
            "quizType": "String",
            "judgementCategory": "String",
            "isCorrect": "Bool",
            "answeredAt": "Date",
        ])
    }

    /// A session owns its answers, and an answer its verdicts: deleting the owner
    /// deletes them.
    @Test func theLinksAndWhatDeletingDoes() throws {
        #expect(links(of: try entity("SavedSession")) == [
            "savedAnswers": "many SavedAnswer cascade savedSession",
        ])
        #expect(links(of: try entity("SavedAnswer")) == [
            "savedSession": "one SavedSession nullify savedAnswers",
            "savedVerdicts": "many SavedVerdict cascade savedAnswer",
        ])
        #expect(links(of: try entity("SavedVerdict")) == [
            "savedAnswer": "one SavedAnswer nullify savedVerdicts",
        ])
    }
}
