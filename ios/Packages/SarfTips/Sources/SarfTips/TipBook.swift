// The tip book: every tip, the five matrices and the other tables, decoded once and checked.

import Foundation
import SarfCore
import SarfQuiz

/// The book in Resources/Book, ready to look a tip up in. Each row of the card
/// has its own lookup, in a TipBook+…Row file, which gives the cell a mistake
/// lands on.
///
/// Used by: Tip.answering(_:in:), IntroductionExample.irabTip(root:); the tests.
struct TipBook: Sendable {
    let tips: [String: Tip]
    let pronoun: TipMatrix
    let form: TipMatrix
    let voice: TipMatrix
    let tense: TipMatrix
    let irab: TipMatrix
    let tables: [TipTable: TipCell]
    /// The pronouns that share a spelling, by verb type: `["naqis_waw"]["3mp+3fp"]` for يَدْعُونَ.
    let pronounsWrittenTheSame: [String: [String: TipCell]]

    /// The book that ships. A book with a mistake in it stops the app at the first
    /// tip asked for, and the error says which file, which cell and what is wrong.
    static let bundled: TipBook = {
        do {
            return try TipBook { name in
                guard let url = Bundle.module.url(forResource: name, withExtension: nil, subdirectory: "Book") else {
                    throw CocoaError(.fileNoSuchFile)
                }
                return try Data(contentsOf: url)
            }
        } catch {
            fatalError("the tip book can't be used: \(error)")
        }
    }()

    /// Reads the book's files by name and checks them. Throws a TipBookError.
    ///
    /// Used by: bundled; TipBookCheckTests, with one file changed.
    init(readingFile read: (String) throws -> Data) throws {
        func decode<Value: Decodable>(_ name: String, as type: Value.Type = Value.self) throws -> Value {
            do {
                return try JSONDecoder().decode(type, from: try read(name))
            } catch {
                throw TipBookError.unreadable(file: name, reason: "\(error)")
            }
        }
        let tipList: TipsFile = try decode("tips.json")
        let tableList: TablesFile = try decode("other-tables.json")
        pronoun = try decode("matrix-pronoun.json")
        form = try decode("matrix-form.json")
        voice = try decode("matrix-voice.json")
        tense = try decode("matrix-tense.json")
        irab = try decode("matrix-irab.json")

        tips = Dictionary(tipList.tips.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var tables: [TipTable: TipCell] = [:]
        var pronounsWrittenTheSame: [String: [String: TipCell]] = [:]
        for entry in tableList.tables {
            guard let table = TipTable(rawValue: entry.id) else { throw TipBookError.unaskedTable(id: entry.id) }
            switch table {
            case .pronounWrittenTheSame: pronounsWrittenTheSame = entry.bySharedSpelling ?? [:]
            default:                     tables[table] = entry.cell
            }
        }
        self.tables = tables
        self.pronounsWrittenTheSame = pronounsWrittenTheSame
        try check(tipIds: tipList.tips.map(\.id), tableIds: tableList.tables.map(\.id))
    }

    private struct TipsFile: Decodable {
        let tips: [Tip]
    }

    private struct TablesFile: Decodable {
        struct Entry: Decodable {
            let id: String
            let cell: TipCell?
            /// Only pronounWrittenTheSame has this, in place of a cell.
            let bySharedSpelling: [String: [String: TipCell]]?
        }
        let tables: [Entry]
    }

    // MARK: Looking up

    /// The tip a cell gives a word, or nil when it gives none.
    ///
    ///     the voice cell of Form I, past   →   مَدَّ gets "voice-doubled-damma", كَتَبَ "voice-damma-then-kasra"
    ///
    /// Used by: Tip.answering(_:in:), IntroductionExample.irabTip(root:).
    func tip(in cell: TipCell, for word: WordSpec) -> Tip? {
        switch cell.box(for: word) {
        case .tip(let id):       return tips[id]
        case .noTip, .split, nil: return nil
        }
    }

    /// Used by: the rows' lookups.
    func table(_ table: TipTable) -> TipCell {
        guard let cell = tables[table] else { preconditionFailure("the book's check lets no table be missing: \(table.rawValue)") }
        return cell
    }
}
