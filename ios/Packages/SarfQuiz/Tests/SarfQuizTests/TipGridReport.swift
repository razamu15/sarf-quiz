// The shared parts of every row's tip report: the hole check, the page's layout, and the file check.
//
// A row's report lives in docs/tips/ and is written from the grids and the engine,
// so it can't drift from them: the test fails when the file and the code disagree.
// To rewrite the files after a change you meant to make:
//
//     AWZAN_WRITE_TIPS=1 swift test --filter TipGridTests

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// Where one word lands in a row's lookup, with the tip it gets.
///
///     قِيلَ, maʿrūf picked   →   cell "māḍī · Form I · ajwaf_waw · 3ms", tip voiceHollowFirstVowel
///
/// Used by: TipGridReport.text, VoiceTipReport.
struct TipLanding {
    let word: ChartWord
    /// The cell the word reads, named for a person. Words of one cell share it.
    let cellName: String
    /// The tip the cell gives this word. Nil for none.
    let tip: Tip?
    /// The word as the report shows it: "قول · Form I · māḍī · 3ms: قَالَ · قِيلَ".
    let shown: String
}

enum TipGridReport {
    /// The words whose cell the lookup has not written.
    ///
    /// Used by: TipGridTests, for each row's grids.
    static func holes(in words: [ChartWord], lookUp: (WordSpec) -> TipCell?) -> [ChartWord] {
        words.filter { lookUp($0.wordSpec) == nil }
    }

    /// One row's report: each tip with its sentence, example, word count and
    /// three sample words; then each none cell with its word count and a sample;
    /// then the none cells no word reaches.
    ///
    /// Used by: VoiceTipReport.
    static func text(title: String, about: [String], tips: [Tip], landings: [TipLanding],
                     noneCellsNoWordReaches: [String]) -> String {
        var lines = ["# \(title)", ""] + about + [""]
        lines += ["## Tips", ""]
        for tip in tips {
            let landed = landings.filter { $0.tip == tip }
            lines.append("### \(tip.id)")
            lines.append("")
            lines.append("> \(tip.english)")
            lines.append("")
            lines.append("Example: \(tip.arabicExample ?? "none")")
            lines.append("")
            lines.append("Words: \(landed.count)")
            lines.append("")
            lines += samples(of: landed).map { "- \($0.shown)" }
            lines.append("")
        }
        lines += ["## Cells written as none", ""]
        lines.append("| Cell | Words | Sample |")
        lines.append("|---|---|---|")
        let none = landings.filter { $0.tip == nil }
        for cellName in orderedCellNames(of: none) {
            let landed = none.filter { $0.cellName == cellName }
            lines.append("| \(cellName) | \(landed.count) | \(landed[0].shown) |")
        }
        lines.append("")
        lines += ["## Cells written as none that no word reaches", ""]
        lines += noneCellsNoWordReaches.map { "- \($0)" }
        lines.append("")
        return lines.joined(separator: "\n")
    }

    /// Up to three words, each from a different form, verb type or tense where
    /// the tip has them, then from different roots, so the sample shows how far
    /// the tip reaches.
    private static func samples(of landings: [TipLanding]) -> [TipLanding] {
        var picked: [TipLanding] = []
        var places: Set<String> = []
        for landing in landings where picked.count < 3 {
            let word = landing.word
            if places.insert("\(word.form) \(word.root.verbType) \(word.shape.tense)").inserted { picked.append(landing) }
        }
        for landing in landings where picked.count < 3 && !picked.contains(where: { $0.word.root.key == landing.word.root.key }) {
            picked.append(landing)
        }
        return picked
    }

    /// The cell names in the order their first word comes.
    private static func orderedCellNames(of landings: [TipLanding]) -> [String] {
        var seen: Set<String> = []
        return landings.map(\.cellName).filter { seen.insert($0).inserted }
    }

    /// The repository root, found from this file's own path.
    private static var repositoryRoot: URL {
        var url = URL(fileURLWithPath: #filePath)
        for _ in 0..<6 { url.deleteLastPathComponent() }
        return url
    }

    // CHOICE: its own variable, so rewriting the tip reports never rewrites the chart audits.
    /// Writes the report when AWZAN_WRITE_TIPS is set; otherwise fails when the
    /// committed file is not this text.
    ///
    /// Used by: TipGridTests, once per row's report.
    static func check(_ text: String, against path: String) throws {
        let file = repositoryRoot.appendingPathComponent(path)
        if ProcessInfo.processInfo.environment["AWZAN_WRITE_TIPS"] != nil {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: file, atomically: true, encoding: .utf8)
            return
        }
        let committed = try? String(contentsOf: file, encoding: .utf8)
        #expect(committed == text,
                "\(path) is out of date or missing. Rewrite it with AWZAN_WRITE_TIPS=1 swift test --filter TipGridTests")
    }
}
