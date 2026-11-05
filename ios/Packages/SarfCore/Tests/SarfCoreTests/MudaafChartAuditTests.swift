// The muḍāʿaf chart audit: first where the engine differs from sālim, then every
// chart of one root per bāb and per form. It lives in docs/audit/ and is
// rendered by the engine, so it can't drift from it.
//
// To rewrite the file after a change you meant to make:
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

extension ChartAudit {
    /// The roots the muḍāʿaf audit shows: one for each bāb the lexicon uses in
    /// Form I, then one for each mazīd form, taking a root that has an object
    /// where there is one, so the passive charts show.
    ///
    /// CHOICE: listed by hand, not picked by a rule. theSamplesCoverEveryBabAndForm
    /// checks that the list still covers every bāb and form the lexicon uses.
    ///
    /// Used by: mudaaf(_:lexicon:).
    static let mudaafSamples: [(root: String, form: VerbForm)] = [
        ("مدد", .i), ("حبب", .i), ("مسس", .i),
        ("مدد", .ii), ("ردد", .iii), ("مدد", .iv), ("حسس", .v),
        ("ردد", .vi), ("قدد", .vii), ("شقق", .viii), ("مدد", .x),
    ]

    /// Whether `docs/KNOWN_CONJUGATION_ERRORS.md` records this cell as a
    /// decision. Two are muḍāʿaf's own:
    ///   - a merging form keeps its idghām where the majzūm and the command would
    ///     put a sukūn on the lām: لَمْ يَمُدَّ, مُدَّ
    ///   - Form III's māḍī majhūl keeps its radicals apart in the sākin slots: رُودِدَ
    ///
    /// Used by: mudaaf(_:lexicon:), and the count check in MudaafChartAuditTests.
    static func isMudaafRecordedDecision(form: VerbForm, shape: ChartShape, slot: PronounSlot) -> Bool {
        let merges = form != .ii && form != .v
        if merges && shape.endingSet == .mudariJazm && slot.marksMoodOnLastRadical { return true }
        if form == .iii && shape.stemChart == .madiMajhul && slot.madiEndingClass == .sakin { return true }
        return false
    }

    /// Form VI's māḍī majhūl keeps its radicals apart in the sākin slots as
    /// Form III's does (تُرُودِدَ), and is not recorded.
    ///
    /// Used by: mudaaf(_:lexicon:).
    static func isMudaafUnrecordedApart(form: VerbForm, shape: ChartShape, slot: PronounSlot) -> Bool {
        form == .vi && shape.stemChart == .madiMajhul && slot.madiEndingClass == .sakin
    }

    /// The muḍāʿaf engine on `mudaafSamples`: a section on where it differs from
    /// sālim, then every chart.
    ///
    /// CHOICE: the opening section is a whole grid per root, with = where the word
    /// is the sālim one, laid out like a paper chart; not a list of only the cells
    /// that differ.
    ///
    /// Used by: MudaafChartAuditTests.
    static func mudaaf(_ service: ConjugationService, lexicon: LexiconService) throws -> String {
        var sections = [
            "# Muḍāʿaf charts",
            "",
            "Every chart the muḍāʿaf engine makes, on one root for each bāb and for each form. Written by the tests from",
            "the engine itself (`MudaafChartAuditTests`), so it is always what the app produces. Rewrite it with",
            "`AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
            "## Where muḍāʿaf differs from sālim",
            "",
            "Each table is one root in one form, compared with what the sālim engine builds from the same three letters.",
            "A cell holds the muḍāʿaf word where the two differ, = where they are the same, and nothing where there is no",
            "such word. **Bold** is a recorded decision in `docs/KNOWN_CONJUGATION_ERRORS.md`, shown even where it matches",
            "sālim: a merging form keeps its idghām in the majzūm and the command (لَمْ يَمُدَّ, مُدَّ), and Form III's",
            "māḍī majhūl keeps its radicals apart (رُودِدَ). _Italic_ is Form VI's māḍī majhūl, which keeps them apart",
            "the same way and is not recorded there.",
            "",
        ]
        var charts = ["## Every chart", ""]
        for (letters, form) in mudaafSamples {
            let root = try #require(lexicon.root(forKey: letters), "\(letters)")
            let sound = Root(radicals: root.radicals, verbType: .salim, forms: root.forms)
            let title = mudaafTitle(root, form)
            let citation = service.citation(root, form: form)
            sections.append(table(title: title, citation: citation, word: { shape, slot in
                guard let word = service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else {
                    return nil
                }
                if isMudaafRecordedDecision(form: form, shape: shape, slot: slot) { return "**\(word)**" }
                if isMudaafUnrecordedApart(form: form, shape: shape, slot: slot) { return "_\(word)_" }
                let salim = service.conjugate(ConjugationSpec(root: sound, form: form, shape: shape), slot: slot)
                let same = salim.map { word.unicodeScalars.elementsEqual($0.unicodeScalars) } ?? false
                return same ? "=" : word
            }))
            sections.append("")
            charts.append(table(title: title, citation: citation, word: { shape, slot in
                service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
            }))
            charts.append("")
        }
        return (sections + charts).joined(separator: "\n")
    }

    /// "م-د-د · Form I · bāb au", or "م-د-د · Form IV".
    private static func mudaafTitle(_ root: Root, _ form: VerbForm) -> String {
        let letters = [root.radicals.fa, root.radicals.ayn, root.radicals.lam].map { String($0) }.joined(separator: "-")
        let bab = root.bab(for: form).map { " · bāb \($0.rawValue)" } ?? ""
        return "\(letters) · Form \(form.rawValue)\(bab)"
    }
}

@Suite("Muḍāʿaf chart audit")
struct MudaafChartAuditTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        service = try ConjugationService.withEngine(MudaafConjugator(), for: .mudaaf, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    @Test func theMudaafAuditIsWhatTheEngineMakes() throws {
        try ChartAudit.check(try ChartAudit.mudaaf(service, lexicon: lexicon), against: "docs/audit/mudaaf-charts.md")
    }

    /// The samples cover every bāb and every form the muḍāʿaf roots use.
    @Test func theSamplesCoverEveryBabAndForm() throws {
        let roots = lexicon.roots.filter { $0.verbType.group == .mudaaf }
        let babs = Set(roots.compactMap { $0.bab(for: .i) })
        let forms = Set(roots.flatMap(\.recordedForms))
        var sampledBabs: Set<Bab> = []
        for (letters, form) in ChartAudit.mudaafSamples {
            let root = try #require(lexicon.root(forKey: letters), "\(letters)")
            #expect(root.forms[form] != nil, "\(letters) \(form)")
            if form == .i, let bab = root.bab(for: .i) { sampledBabs.insert(bab) }
        }
        #expect(sampledBabs == babs)
        #expect(Set(ChartAudit.mudaafSamples.map(\.form)) == forms)
    }

    /// The cells marked as recorded decisions are the ones the doc counts, for
    /// the forms it gives a count for: III 33, IV 143 and VII 36 in the majzūm
    /// and the command, and 15 in Form III's māḍī majhūl.
    @Test func theRecordedCellsAreTheOnesTheDocCounts() {
        var idgham: [VerbForm: Int] = [:]
        var formIIIApart = 0
        for root in lexicon.roots where root.verbType.group == .mudaaf {
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    for slot in shape.tense.slots where ChartAudit.isMudaafRecordedDecision(form: form, shape: shape, slot: slot) {
                        guard service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) != nil else { continue }
                        if shape.endingSet == .mudariJazm { idgham[form, default: 0] += 1 } else { formIIIApart += 1 }
                    }
                }
            }
        }
        #expect(idgham[.iii] == 33)
        #expect(idgham[.iv] == 143)
        #expect(idgham[.vii] == 36)
        #expect(formIIIApart == 15)
    }
}
