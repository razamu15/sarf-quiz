// The check every book passes before a tip is read from it: the shipped book passes, and each mistake is named.

import Foundation
import Testing
@testable import SarfTips

@Suite("The tip book's check")
struct TipBookCheckTests {
    /// The shipped book reads and passes its own check.
    @Test func theShippedBookPasses() throws {
        _ = try Self.book()
    }

    @Test func aFileThatIsNotJSONIsNamed() {
        #expect { try Self.book(changing: "matrix-form.json") { _ in "not a book" } } throws: { error in
            guard case .unreadable(file: "matrix-form.json", _)? = error as? TipBookError else { return false }
            return true
        }
    }

    @Test func aTipThatDoesNotExistIsNamedWithItsCell() {
        #expect(throws: TipBookError.unknownTip(id: "form-xi", file: "matrix-form.json", cell: "amr, it was II, picked I")) {
            try Self.book(changing: "matrix-form.json") { Self.set("form-xi", in: &$0, at: "grids", 2, "cells", "II", "I") }
        }
    }

    @Test func aTipIdUsedTwiceIsNamed() {
        #expect(throws: TipBookError.duplicateTip(id: "voice-prefix-damma")) {
            try Self.book(changing: "tips.json") { Self.set("voice-prefix-damma", in: &$0, at: "tips", 0, "id") }
        }
    }

    @Test func aTipNoCellNamesIsNamed() {
        #expect(throws: TipBookError.unusedTip(id: "nobody-asks")) {
            try Self.book(changing: "tips.json") {
                Self.set(["id": "nobody-asks", "english": "A rule.", "arabicExample": "كَتَبَ"], in: &$0, at: "tips", Int.max)
            }
        }
    }

    @Test func aMissingCellAndACellOnTheDiagonalAreNamed() {
        #expect(throws: TipBookError.wrongCells(file: "matrix-tense.json", cell: "every tense, it was madi",
                                                missing: ["amr"], extra: [])) {
            try Self.book(changing: "matrix-tense.json") { Self.set(nil, in: &$0, at: "grids", 0, "cells", "madi", "amr") }
        }
        #expect(throws: TipBookError.wrongCells(file: "matrix-tense.json", cell: "every tense, it was madi",
                                                missing: [], extra: ["madi"])) {
            try Self.book(changing: "matrix-tense.json") {
                Self.set(["noTip": "noWords"], in: &$0, at: "grids", 0, "cells", "madi", "madi")
            }
        }
    }

    @Test func aMissingLineAndAMissingGridAreNamed() {
        #expect(throws: TipBookError.wrongLines(file: "matrix-pronoun.json", cell: "madi", missing: ["3ms"], extra: ["4ms"])) {
            try Self.book(changing: "matrix-pronoun.json") { Self.set("4ms", in: &$0, at: "grids", 0, "lines", 0) }
        }
        #expect(throws: TipBookError.wrongGrids(file: "matrix-voice.json", missing: ["madi"], extra: ["amr"])) {
            try Self.book(changing: "matrix-voice.json") { Self.set("amr", in: &$0, at: "grids", 0, "tense") }
        }
    }

    /// Every split names every value, and inside the nāqiṣ box only the nāqiṣ verb types.
    @Test func aSplitWithABoxMissingOrExtraIsNamed() {
        let tip = "tense-prefix-in-front"
        func splitting(_ cell: [String: Any]) throws -> TipBook {
            try Self.book(changing: "matrix-tense.json") { Self.set(cell, in: &$0, at: "grids", 0, "cells", "madi", "mudari") }
        }
        let place = "every tense, it was madi, picked mudari"
        #expect(throws: TipBookError.wrongBoxes(file: "matrix-tense.json", cell: place, missing: ["majhul"], extra: ["passive"])) {
            try splitting(["splitBy": "voice", "boxes": ["malum": tip, "passive": tip]])
        }
        let types: [String: Any] = ["splitBy": "verbType", "boxes": ["naqis_waw": tip, "naqis_ya": tip, "salim": tip]]
        #expect(throws: TipBookError.wrongBoxes(file: "matrix-tense.json", cell: "\(place), naqis naqis", missing: [],
                                                extra: ["salim"])) {
            try splitting(["splitBy": "naqis", "boxes": ["ordinary": ["noTip": "notWritten"], "naqis": types]])
        }
    }

    /// The past's grid can't split by tense: every word there is a past.
    @Test func aSplitByWhatIsAlreadySettledIsNamed() {
        let cell: [String: Any] = ["splitBy": "tense", "boxes": ["madi": "form-viii", "mudari": "form-viii", "amr": "form-viii"]]
        #expect(throws: TipBookError.splitTwice(file: "matrix-form.json", cell: "madi, it was I, picked II", by: "tense")) {
            try Self.book(changing: "matrix-form.json") { Self.set(cell, in: &$0, at: "grids", 0, "cells", "I", "II") }
        }
    }

    @Test func aTableMissingUsedTwiceOrNotAskedForIsNamed() {
        #expect(throws: TipBookError.missingTable(id: "pronounTwoTenses")) {
            try Self.book(changing: "other-tables.json") { Self.set(nil, in: &$0, at: "tables", 0) }
        }
        #expect(throws: TipBookError.unaskedTable(id: "somethingElse")) {
            try Self.book(changing: "other-tables.json") { Self.set("somethingElse", in: &$0, at: "tables", 0, "id") }
        }
        #expect(throws: TipBookError.duplicateTable(id: "voiceTwoTenses")) {
            try Self.book(changing: "other-tables.json") { Self.set("voiceTwoTenses", in: &$0, at: "tables", 0, "id") }
        }
    }

    // MARK: The shipped book with one change

    private static func book() throws -> TipBook {
        try TipBook(readingFile: shippedFile(named:))
    }

    /// The shipped book with one file's JSON changed.
    private static func book(changing file: String, _ change: (inout Any) -> Void) throws -> TipBook {
        try TipBook { name in
            let data = try shippedFile(named: name)
            guard name == file else { return data }
            var json = try JSONSerialization.jsonObject(with: data, options: .mutableContainers)
            change(&json)
            return try JSONSerialization.data(withJSONObject: json)
        }
    }

    /// The shipped book with one file's text replaced.
    private static func book(changing file: String, _ text: (String) -> String) throws -> TipBook {
        try TipBook { name in
            let data = try shippedFile(named: name)
            return name == file ? Data(text(String(decoding: data, as: UTF8.self)).utf8) : data
        }
    }

    private static func shippedFile(named name: String) throws -> Data {
        let folder = URL(filePath: #filePath).deletingLastPathComponent().appending(path: "../../Sources/SarfTips/Resources/Book")
        return try Data(contentsOf: folder.appending(path: name))
    }

    /// Sets the value at a path of keys and indexes, or takes it out when the value is nil.
    private static func set(_ value: Any?, in json: inout Any, at path: Any...) {
        func changed(_ node: Any, _ path: ArraySlice<Any>) -> Any {
            guard let step = path.first else { return node }
            let rest = path.dropFirst()
            if var object = node as? [String: Any], let key = step as? String {
                object[key] = rest.isEmpty ? value : object[key].map { changed($0, rest) }
                return object
            }
            guard var list = node as? [Any], let index = step as? Int else { return node }
            // An index past the end adds one more.
            if index >= list.count {
                value.map { list.append($0) }
            } else if rest.isEmpty {
                if let value { list[index] = value } else { list.remove(at: index) }
            } else {
                list[index] = changed(list[index], rest)
            }
            return list
        }
        json = changed(json, path[...])
    }
}
