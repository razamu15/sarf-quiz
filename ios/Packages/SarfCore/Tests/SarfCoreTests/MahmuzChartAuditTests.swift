// The mahmūz chart audit: where mahmūz differs from sālim, then every chart of
// every mahmūz root-form. It lives in docs/audit/ and is rendered by the engine,
// so it can't drift from it. Rewrite it with
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

/// The mahmūz audit, built from two services that differ only in who answers
/// for the mahmūz roots: the mahmūz engine, or the sālim engine on the same
/// three letters.
///
/// Used by: MahmuzChartAuditTests.
enum MahmuzChartAudit {
    /// The two services the audit reads, one per engine.
    ///
    /// Used by: text, differences.
    struct Services {
        let mahmuz: ConjugationService
        let salim: ConjugationService
    }

    /// The radicals that are a hamza, by name: "fāʾ", "ʿayn" or "lām".
    ///
    /// Used by: title, shown.
    private static func hamzaPosition(_ root: Root) -> String {
        let named: [(Unicode.Scalar, String)] = [(root.radicals.fa, "fāʾ"), (root.radicals.ayn, "ʿayn"), (root.radicals.lam, "lām")]
        return named.filter { $0.0 == "ء" }.map(\.1).joined(separator: " and ")
    }

    /// A table's heading: ءخذ · Form I · bāb au · hamza on the fāʾ.
    ///
    /// Used by: differences, text.
    private static func title(_ root: Root, _ form: VerbForm) -> String {
        var parts = [root.key, "Form \(form.rawValue)"]
        if let bab = root.bab(for: form) { parts.append("bāb \(bab.rawValue)") }
        parts.append("hamza on the \(hamzaPosition(root))")
        return parts.joined(separator: " · ")
    }

    /// One cell of the opening section. Nil when neither engine makes the word.
    ///
    /// CHOICE: sālim's word is shown only where it differs by more than the
    /// seat. Sālim writes every hamza bare, so showing it in every cell would
    /// put two words in nearly all of them.
    ///
    ///     =                   the two write the same word
    ///     آخُذُ               sālim's differs only in the seat (it writes أَءْخُذُ)
    ///     خُذْ (sālim اُءْخُذْ)   sālim's differs by more than the seat
    ///
    /// Used by: differences, for every chart cell, noun and citation.
    private static func difference(_ mahmuz: String?, _ salim: String?) -> String? {
        switch (mahmuz, salim) {
        case (nil, nil):
            return nil
        case let (word?, other?) where scalars(word) == scalars(other):
            return "="
        case let (word?, other?) where scalars(Templates.norm(HamzaSeating.seatHamzas(other))) == scalars(word):
            return word
        case let (word, other):
            return "\(word ?? "none") (sālim \(other ?? "none"))"
        }
    }

    /// The notes for the cells `KNOWN_CONJUGATION_ERRORS.md` names, each led by its mark.
    ///
    /// Used by: differences, under a table with a marked cell.
    private static let recordedDecisions = [
        "† 2mp ends in a bare mīm (KNOWN_CONJUGATION_ERRORS.md, \"2mp ends in a bare mīm\").",
        "‡ The lām merges with an ending that opens on the same letter (KNOWN_CONJUGATION_ERRORS.md, "
            + "\"A root's lām meets a suffix that opens with the same letter\").",
    ]

    /// † for the past 2mp, ‡ where the lām meets an ending that opens on it after a sukūn.
    ///
    /// Used by: differences.
    private static func recordedDecision(_ root: Root, _ shape: ChartShape, _ slot: PronounSlot) -> String? {
        if shape.tense == .madi && slot == .p2mp { return "†" }
        let ending = MahmuzGrammar.ending(shape.endingSet, slot)
        if ending.mark == .sukun && ending.suffix.unicodeScalars.first == root.radicals.lam { return "‡" }
        return nil
    }

    /// The line under a table: ismFail آخِذ · ismMaful مَأْخُوذ · masdar أَخْذ.
    ///
    /// Used by: differences, text.
    private static func nouns(_ text: (DerivedNounType) -> String?) -> String {
        "Nouns: " + DerivedNounType.inTheWebEngines.map { "\($0.rawValue) \(text($0) ?? "none")" }.joined(separator: " · ")
    }

    /// The root-forms the opening section shows: in Form I one root for each bāb
    /// and hamza position, in each other form one root for each hamza position.
    /// The first in the lexicon wins.
    ///
    /// CHOICE: by hamza position as well as bāb, since the seat follows the
    /// position: by bāb alone, Form I would have no lām-mahmūz root (قرأ).
    ///
    /// Used by: text.
    private static func shown(_ lexicon: LexiconService) -> [(Root, VerbForm)] {
        struct Group: Hashable {
            let form: VerbForm
            let bab: Bab?
            let hamzaPosition: String
        }
        var seen: Set<Group> = []
        var picked: [(Root, VerbForm)] = []
        for form in VerbForm.allCases {
            for root in lexicon.roots where root.verbType.group == .mahmuz && root.forms[form] != nil {
                let group = Group(form: form, bab: root.bab(for: form), hamzaPosition: hamzaPosition(root))
                if seen.insert(group).inserted { picked.append((root, form)) }
            }
        }
        return picked
    }

    /// One root-form of the opening section: its table of differences, its nouns,
    /// and the notes for its marked cells.
    ///
    /// Used by: text.
    private static func differences(_ services: Services, _ root: Root, _ form: VerbForm) -> String {
        func word(_ service: ConjugationService, _ shape: ChartShape, _ slot: PronounSlot) -> String? {
            service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
        }
        func count(_ service: ConjugationService) -> (words: Int, nouns: Int) {
            let words = ChartShape.all.reduce(0) { total, shape in
                total + shape.tense.slots.filter { word(service, shape, $0) != nil }.count
            }
            let nouns = DerivedNounType.inTheWebEngines.filter { service.derivedNoun(root, form: form, type: $0) != nil }.count
            return (words, nouns)
        }
        var lines: [String] = []
        let mahmuzCount = count(services.mahmuz)
        if mahmuzCount.words == 0 && mahmuzCount.nouns == 0 {
            let salimCount = count(services.salim)
            let citation = services.salim.citation(root, form: form) ?? "none"
            lines = ["### \(title(root, form))", ""]
            lines.append("Mahmūz writes no word and no noun here. Sālim writes \(salimCount.words) words and "
                + "\(salimCount.nouns) nouns, from its citation \(citation).")
            return lines.joined(separator: "\n")
        }
        var marks: Set<String> = []
        lines.append(ChartAudit.table(
            title: title(root, form),
            citation: difference(services.mahmuz.citation(root, form: form), services.salim.citation(root, form: form)) ?? "none",
            word: { shape, slot in
                guard let cell = difference(word(services.mahmuz, shape, slot), word(services.salim, shape, slot)) else { return nil }
                guard let mark = recordedDecision(root, shape, slot) else { return cell }
                marks.insert(mark)
                return "\(cell) \(mark)"
            }))
        lines.append("")
        lines.append(nouns { type in
            difference(services.mahmuz.derivedNoun(root, form: form, type: type),
                       services.salim.derivedNoun(root, form: form, type: type))
        })
        for note in recordedDecisions where marks.contains(String(note.prefix(1))) {
            lines.append("")
            lines.append(note)
        }
        return lines.joined(separator: "\n")
    }

    /// The whole file.
    ///
    /// Used by: MahmuzChartAuditTests.
    static func text(_ services: Services, lexicon: LexiconService) -> String {
        var sections = [
            "# Mahmūz charts",
            "",
            "Written by the tests from the engine itself (`MahmuzChartAuditTests`), so it is always what the app",
            "produces. Rewrite it with `AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
            "## Where mahmūz differs from sālim",
            "",
            "The sālim engine, given the same three letters, writes every hamza bare: ءَخَذَ, and أَءْخُذُ where",
            "mahmūz writes آخُذُ. Mahmūz seats each one, so nearly every cell differs. In the tables below:",
            "",
            "- a word is the mahmūz word, where sālim's differs from it only in the seat of the hamza;",
            "- `word (sālim word)` is a cell where sālim's differs by more: a row of the mahmūz tables' own;",
            "- `=` is a word the two write the same;",
            "- an empty cell is a word neither makes.",
            "",
            "Form I has one root for each bāb and place of the hamza, and each other form one root for each place",
            "of the hamza. A cell marked † or ‡ is a recorded decision, named under its table.",
            "",
        ]
        for (root, form) in shown(lexicon) {
            sections.append(differences(services, root, form))
            sections.append("")
        }
        // CHOICE: every root-form in full after the opening section, since a `=`
        // cell there does not show its word.
        sections.append("## Every chart")
        sections.append("")
        sections.append("Every mahmūz root in every form it is used in, in the lexicon's order. An empty cell is a word")
        sections.append("the engine does not make.")
        sections.append("")
        for root in lexicon.roots where root.verbType.group == .mahmuz {
            for form in root.recordedForms {
                sections.append(ChartAudit.table(
                    title: title(root, form),
                    citation: services.mahmuz.citation(root, form: form),
                    word: { services.mahmuz.conjugate(ConjugationSpec(root: root, form: form, shape: $0), slot: $1) }))
                sections.append("")
                sections.append(nouns { services.mahmuz.derivedNoun(root, form: form, type: $0) })
                sections.append("")
            }
        }
        return sections.joined(separator: "\n")
    }
}

@Suite("Mahmūz chart audit")
struct MahmuzChartAuditTests {
    @Test func theMahmuzAuditIsWhatTheEngineMakes() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        let services = MahmuzChartAudit.Services(
            mahmuz: try ConjugationService.withEngine(MahmuzConjugator(), for: .mahmuz, corpus: corpus),
            salim: try ConjugationService.withEngine(SalimConjugator(), for: .mahmuz, corpus: corpus))
        let text = MahmuzChartAudit.text(services, lexicon: try LexiconService.load())
        try ChartAudit.check(text, against: "docs/audit/mahmuz-charts.md")
    }
}
