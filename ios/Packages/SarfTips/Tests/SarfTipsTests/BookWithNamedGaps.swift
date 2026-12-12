// The shipped book with a name in each box that says not written, so a test can tell which of them a mistake reached.

import Foundation
@testable import SarfTips

/// The shipped book, where each box that says `notWritten` gives a tip named for
/// the box's place instead.
///
///     "not written: other-tables.json, tables, voiceOfAnAmr, cell"
///
/// Used by: TipWalkTests.
struct BookWithNamedGaps {
    let book: TipBook
    /// Every box that says not written, by its name.
    let gaps: Set<String>

    init() throws {
        var gaps: Set<String> = []
        var files: [String: Any] = [:]
        for name in ["matrix-pronoun", "matrix-form", "matrix-voice", "matrix-tense", "matrix-irab", "other-tables"] {
            let file = "\(name).json"
            let json = try JSONSerialization.jsonObject(with: try shippedBookFile(named: file))
            files[file] = Self.namingGaps(in: json, at: "not written: \(file)", into: &gaps)
        }
        var tipsFile = try JSONDecoder().decode([String: [[String: String?]]].self, from: try shippedBookFile(named: "tips.json"))
        tipsFile["tips", default: []] += gaps.map { ["id": $0, "english": "A gap."] }
        let tips = try JSONEncoder().encode(tipsFile)
        book = try TipBook { name in
            guard let json = files[name] else { return tips }
            return try JSONSerialization.data(withJSONObject: json)
        }
        self.gaps = gaps
    }

    /// Is this box one of the gaps?
    static func isGap(_ id: String) -> Bool {
        id.hasPrefix("not written: ")
    }

    private static func namingGaps(in node: Any, at place: String, into gaps: inout Set<String>) -> Any {
        if let list = node as? [Any] {
            return list.enumerated().map { index, entry in
                // A table or a grid goes by its own name, anything else by its position.
                let name = (entry as? [String: Any]).flatMap { ($0["id"] ?? $0["tense"]) as? String } ?? "\(index)"
                return namingGaps(in: entry, at: "\(place), \(name)", into: &gaps)
            }
        }
        guard let object = node as? [String: Any] else { return node }
        if object["noTip"] as? String == "notWritten" {
            gaps.insert(place)
            return place
        }
        return Dictionary(uniqueKeysWithValues: object.map { key, value in
            (key, namingGaps(in: value, at: "\(place), \(key)", into: &gaps))
        })
    }
}
