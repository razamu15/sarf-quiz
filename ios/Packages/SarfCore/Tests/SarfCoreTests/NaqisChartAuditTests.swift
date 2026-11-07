// The nāqiṣ chart audit: first where the engine differs from sālim, then every chart of one root per
// bāb and per form. It lives in docs/audit/ and is rendered by the engine, so it can't drift from it.
//
// To rewrite the file after a change you meant to make:
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

extension ChartAudit {
    /// The roots the nāqiṣ audit shows: one for each bāb the lexicon uses in Form I, then one for each
    /// mazīd form, taking a root that has an object where there is one, so the passive charts show.
    /// دعو is in Form VIII as well as قضي, because the doc records it as declined there.
    ///
    /// CHOICE: listed by hand, not picked by a rule, with wāw roots in IV and X and yāʾ roots in the
    /// rest, so both kinds of lām show in the mazīd. theSamplesCoverEveryBabAndForm checks that the
    /// list still covers every bāb and form the lexicon uses.
    ///
    /// Used by: naqis(_:lexicon:).
    static let naqisSamples: [(root: String, form: VerbForm)] = [
        ("دعو", .i), ("رمي", .i), ("سعي", .i), ("رضي", .i),
        ("قضي", .ii), ("قضي", .iii), ("سمو", .iv), ("رضي", .v), ("نسي", .vi),
        ("قضي", .vii), ("قضي", .viii), ("دعو", .viii), ("دعو", .x),
    ]

    /// Whether `docs/KNOWN_CONJUGATION_ERRORS.md` records this cell as a decision: 2mp ends in a bare
    /// mīm in every past (رَمَيْتُم, رُمِيتُم).
    ///
    /// Used by: naqis(_:lexicon:), and the check in NaqisChartAuditTests.
    static func isNaqisRecordedDecision(shape: ChartShape, slot: PronounSlot) -> Bool {
        shape.tense == .madi && slot == .p2mp
    }

    /// Whether the doc records this root-form as declined: Form VIII of a root whose fāʾ the tāʾ
    /// would assimilate to (دعو → اِدَّعَى), which no engine writes.
    ///
    /// Used by: naqis(_:lexicon:), and the check in NaqisChartAuditTests.
    static func isNaqisDeclined(_ root: Root, _ form: VerbForm) -> Bool {
        form == .viii && iftiaalAssimilatingFaa.contains(root.radicals.fa)
    }

    /// The nāqiṣ engine on `naqisSamples`: a section on where it differs from sālim, then every chart.
    ///
    /// CHOICE: each table has a line of its nouns under it, as mahmūz's audit does, since a nāqiṣ
    /// noun's last letter follows its own rule (رَامِي, مُقْتَضَى, اِقْتِضَاء).
    ///
    /// Used by: NaqisChartAuditTests.
    static func naqis(_ service: ConjugationService, lexicon: LexiconService) throws -> String {
        var sections = [
            "# Nāqiṣ charts",
            "",
            "Every chart the nāqiṣ engine makes, on one root for each bāb and for each form. Written by the tests from",
            "the engine itself (`NaqisChartAuditTests`), so it is always what the app produces. Rewrite it with",
            "`AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
            "## Where nāqiṣ differs from sālim",
            "",
            "Each table is one root in one form, compared with what the sālim engine builds from the same three letters.",
            "A cell holds the nāqiṣ word where the two differ, = where they are the same, and nothing where there is no",
            "such word. The nouns under it are marked the same way. **Bold** is a recorded decision in",
            "`docs/KNOWN_CONJUGATION_ERRORS.md`, shown even where it matches sālim: 2mp ends in a bare mīm in every past",
            "(رَمَيْتُم). دعو in Form VIII is declined whole, as the same file records.",
            "",
        ]
        var charts = ["## Every chart", ""]
        for (letters, form) in naqisSamples {
            let root = try #require(lexicon.root(forKey: letters), "\(letters)")
            let title = naqisTitle(root, form)
            if isNaqisDeclined(root, form) {
                let declined = [
                    "### \(title)",
                    "",
                    "**Declined.** Form VIII's tāʾ would assimilate to the fāʾ \(String(root.radicals.fa)), as in اِدَّعَى, and no",
                    "engine writes that, so the service gives no word, no noun and no citation here, from either engine.",
                ].joined(separator: "\n")
                sections.append(declined)
                sections.append("")
                charts.append(declined)
                charts.append("")
                continue
            }

            let sound = Root(radicals: root.radicals, verbType: .salim, forms: root.forms)
            let citation = service.citation(root, form: form)
            sections.append(table(title: title, citation: citation, word: { shape, slot in
                guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else {
                    return nil
                }
                if isNaqisRecordedDecision(shape: shape, slot: slot) { return "**\(word)**" }
                let salim = service.conjugate(ConjugationSpec(root: sound, form: form, shape: shape), slot: slot)
                return sameScalars(word, salim) ? "=" : word
            }))
            sections.append("")
            sections.append(naqisNouns { type in
                guard let noun = service.derivedNoun(root, form: form, type: type) else { return nil }
                return sameScalars(noun, service.derivedNoun(sound, form: form, type: type)) ? "=" : noun
            })
            sections.append("")

            charts.append(table(title: title, citation: citation, word: { shape, slot in
                service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
            }))
            charts.append("")
            charts.append(naqisNouns { service.derivedNoun(root, form: form, type: $0) })
            charts.append("")
        }
        return (sections + charts).joined(separator: "\n")
    }

    /// Whether two words are the same scalars. A missing second word is not the same.
    ///
    /// Used by: naqis(_:lexicon:).
    private static func sameScalars(_ word: String, _ other: String?) -> Bool {
        other.map { word.unicodeScalars.elementsEqual($0.unicodeScalars) } ?? false
    }

    /// "Nouns: ismFail رَامِي · ismMaful مَرْمِيّ · masdar رَمْي", with "none" for a noun the form
    /// doesn't have.
    ///
    /// Used by: naqis(_:lexicon:).
    private static func naqisNouns(_ text: (DerivedNounType) -> String?) -> String {
        "Nouns: " + DerivedNounType.allCases.map { "\($0.rawValue) \(text($0) ?? "none")" }.joined(separator: " · ")
    }

    /// "د-ع-و · Form I · bāb au", or "ق-ض-ي · Form VIII".
    ///
    /// Used by: naqis(_:lexicon:).
    private static func naqisTitle(_ root: Root, _ form: VerbForm) -> String {
        let letters = [root.radicals.fa, root.radicals.ayn, root.radicals.lam].map { String($0) }.joined(separator: "-")
        let bab = root.bab(for: form).map { " · bāb \($0.rawValue)" } ?? ""
        return "\(letters) · Form \(form.rawValue)\(bab)"
    }
}

@Suite("Nāqiṣ chart audit")
struct NaqisChartAuditTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so the audit is this engine's even if the switch to it is undone.
        service = try ConjugationService.withEngine(NaqisConjugator(), for: .naqis, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    @Test func theNaqisAuditIsWhatTheEngineMakes() throws {
        try ChartAudit.check(try ChartAudit.naqis(service, lexicon: lexicon), against: "docs/audit/naqis-charts.md")
    }

    /// The samples cover every bāb and every form the nāqiṣ roots use, and each is a form its root
    /// declares.
    @Test func theSamplesCoverEveryBabAndForm() throws {
        let roots = lexicon.roots.filter { $0.verbType.group == .naqis }
        let babs = Set(roots.compactMap { $0.bab(for: .i) })
        let forms = Set(roots.flatMap(\.recordedForms))
        var sampledBabs: Set<Bab> = []
        for (letters, form) in ChartAudit.naqisSamples {
            let root = try #require(lexicon.root(forKey: letters), "\(letters)")
            #expect(root.verbType.group == .naqis, "\(letters)")
            #expect(root.forms[form] != nil, "\(letters) \(form)")
            if form == .i, let bab = root.bab(for: .i) { sampledBabs.insert(bab) }
        }
        #expect(sampledBabs == babs)
        #expect(Set(ChartAudit.naqisSamples.map(\.form)) == forms)
    }

    /// The one nāqiṣ root-form the doc records as declined is دعو VIII, and the audit shows it.
    /// صلو's fāʾ would assimilate too, but it declares no Form VIII.
    @Test func theDeclinedRootFormIsTheOneTheDocNames() throws {
        var declined: [String] = []
        for root in lexicon.roots where root.verbType.group == .naqis {
            for form in root.recordedForms where ChartAudit.isNaqisDeclined(root, form) {
                declined.append("\(root.key) \(form.rawValue)")
                #expect(service.citation(root, form: form) == nil, "\(root.key)")
            }
        }
        #expect(declined == ["دعو VIII"])
        #expect(ChartAudit.naqisSamples.contains { $0.root == "دعو" && $0.form == .viii })
    }

    /// Every past chart of a sample marks its 2mp, and nothing else is marked.
    @Test func theRecordedCellsAreThePast2mp() throws {
        let text = try ChartAudit.naqis(service, lexicon: lexicon)
        let opening = try #require(text.components(separatedBy: "## Every chart").first)
        let rows = opening.split(separator: "\n").filter { $0.hasPrefix("| ") && $0.contains("**") }
        #expect(!rows.isEmpty)
        #expect(rows.allSatisfy { $0.hasPrefix("| 2mp ") })
        for row in rows {
            let cells = row.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            // The slot's label, then the nine charts: the two past ones are marked, no other is.
            let marked = cells.indices.filter { cells[$0].hasPrefix("**") }
            #expect(marked.allSatisfy { $0 == 1 || $0 == 2 }, "\(row)")
        }
    }
}
