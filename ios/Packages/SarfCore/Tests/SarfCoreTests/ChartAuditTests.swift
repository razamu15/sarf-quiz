// The chart audit: every chart of a verb type's patterns, written out as tables
// a person can read against a madrasa chart. It lives in docs/audit/ and is
// rendered by the engine, so it can't drift from it: the test fails when the
// file and the engine disagree.
//
// To rewrite the file after a change you meant to make:
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

enum ChartAudit {
    /// The rows of a chart, with who each one is.
    private static let pronouns: [(slot: PronounSlot, gloss: String)] = [
        (.p3ms, "he"), (.p3md, "they two (m)"), (.p3mp, "they (m)"),
        (.p3fs, "she"), (.p3fd, "they two (f)"), (.p3fp, "they (f)"),
        (.p2ms, "you (m)"), (.p2md, "you two (m)"), (.p2mp, "you all (m)"),
        (.p2fs, "you (f)"), (.p2fd, "you two (f)"), (.p2fp, "you all (f)"),
        (.p1s, "I"), (.p1p, "we"),
    ]

    private static func heading(_ shape: ChartShape) -> String {
        let mood = shape.mood.map { " \($0.rawValue)" } ?? ""
        return shape.tense == .amr ? "amr" : "\(shape.tense.rawValue) \(shape.voice.rawValue)\(mood)"
    }

    /// One pattern: its name, then a table with a row per pronoun and a column
    /// per chart. An empty cell is a word the engine does not make.
    static func table(title: String, citation: String?, word: (ChartShape, PronounSlot) -> String?) -> String {
        var lines = ["### \(title)", ""]
        lines.append("Citation: \(citation ?? "none")")
        lines.append("")
        lines.append("| | " + ChartShape.all.map(heading).joined(separator: " | ") + " |")
        lines.append("|" + String(repeating: "---|", count: ChartShape.all.count + 1))
        for (slot, gloss) in pronouns {
            let cells = ChartShape.all.map { shape in word(shape, slot) ?? "" }
            lines.append("| \(slot.rawValue) \(gloss) | " + cells.joined(separator: " | ") + " |")
        }
        return lines.joined(separator: "\n")
    }

    /// The sālim engine on ف-ع-ل: Form I once for each bāb, then Forms II–X.
    static func salim(_ service: ConjugationService) -> String {
        var sections = [
            "# Sālim charts",
            "",
            "Every chart the sālim engine makes, on the reference root ف-ع-ل. Written by the tests from the engine",
            "itself (`ChartAuditTests`), so it is always what the app produces. An empty cell is a word the engine",
            "does not make: Form VII has no passive, and Form IX has no charts. Rewrite it with",
            "`AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
        ]
        for bab in Bab.allCases {
            sections.append(table(
                title: "Form I · bāb \(bab.rawValue)",
                citation: service.waznCitation(form: .i, bab: bab),
                word: { service.waznOf(form: .i, shape: $0, slot: $1, bab: bab) }))
            sections.append("")
        }
        for form in VerbForm.allCases where form != .i {
            sections.append(table(
                title: "Form \(form.rawValue)",
                citation: service.waznCitation(form: form, bab: nil),
                word: { service.waznOf(form: form, shape: $0, slot: $1, bab: nil) }))
            sections.append("")
        }
        return sections.joined(separator: "\n")
    }

    /// The repository root, found from this file's own path.
    private static var repositoryRoot: URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<6 { url.deleteLastPathComponent() }
        return url
    }

    static func check(_ text: String, against path: String) throws {
        let file = repositoryRoot.appendingPathComponent(path)
        if ProcessInfo.processInfo.environment["AWZAN_WRITE_AUDIT"] != nil {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: file, atomically: true, encoding: .utf8)
            return
        }
        let committed = try? String(contentsOf: file, encoding: .utf8)
        #expect(committed == text, "\(path) is out of date or missing. Rewrite it with AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests")
    }
}

@Suite("Chart audit")
struct ChartAuditTests {
    @Test func theSalimAuditIsWhatTheEngineMakes() throws {
        try ChartAudit.check(ChartAudit.salim(try ConjugationService.load()), against: "docs/audit/salim-charts.md")
    }

    /// The table has a row for each of the 14 pronouns and a column for each of
    /// the nine charts, and says what an empty cell is.
    @Test func aTableHasEveryPronounAndEveryChart() {
        let text = ChartAudit.table(title: "T", citation: nil, word: { _, _ in nil })
        let rows = text.split(separator: "\n").filter { $0.hasPrefix("| 3") || $0.hasPrefix("| 2") || $0.hasPrefix("| 1") }
        #expect(rows.count == 14)
        #expect(text.contains("Citation: none"))
        #expect(text.split(separator: "\n").first { $0.hasPrefix("| |") }?.split(separator: "|").count == 10)
    }
}
