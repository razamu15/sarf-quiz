// The ajwaf chart audit: first where the ajwaf engine's words differ from the
// sālim engine's on the same letters, then every chart on real hollow roots.
// Rendered by the engine into docs/audit/ajwaf-charts.md, and checked against it.
//
// To rewrite the file after a change you meant to make:
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

extension ChartAudit {
    /// One hollow root of each bāb. Between them they have every mazīd form the
    /// lexicon gives a hollow root.
    ///
    /// Used by: ajwaf, and AjwafChartAuditTests to check that claim.
    static let ajwafBabRoots = ["قول", "بيع", "خوف"]

    /// The ajwaf engine's charts: where they differ from sālim, then all of them.
    ///
    /// Used by: AjwafChartAuditTests.
    static func ajwaf(_ service: ConjugationService, lexicon: LexiconService) throws -> String {
        let babRoots = try ajwafBabRoots.map { try #require(lexicon.root(forKey: $0), "\($0)") }
        let mergeRoots = try AjwafRecordedDecision.mergedTaaForms.keys.sorted().map {
            try #require(lexicon.root(forKey: $0), "\($0)")
        }
        // CHOICE: every other bāb aa root is found by rule, because the fatḥa-ʿayn
        // command is in all of them, not only خوف (نَمْ نَلْ).
        let fathaAynRoots = lexicon.roots
            .filter { $0.verbType.group == .ajwaf && $0.bab(for: .i) == .aa && !ajwafBabRoots.contains($0.key) }
            .sorted { $0.key < $1.key }

        var sections = [
            "# Ajwaf charts",
            "",
            "Every chart the ajwaf engine makes, on real hollow roots. Written by the tests from the engine itself",
            "(`AjwafChartAuditTests`), so it is always what the app produces. Rewrite it with",
            "`AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
            "## Where ajwaf differs from sālim",
            "",
            "One root of each bāb, in Form I and in every mazīd form it is used in: the cells where the ajwaf",
            "engine's word is not the one the sālim engine builds from the same three letters. A blank cell is the",
            "sālim word, or a chart or row the root does not have. \"no word\" is a cell where sālim has a word and",
            "the ajwaf engine has none. Between them the three roots have every mazīd form the lexicon gives a",
            "hollow root. موت and بيت follow, in the forms the merge decision names, then Form I of the other bāb aa",
            "roots, for the command decision.",
            "",
            "A tag after a word marks a recorded decision in `docs/KNOWN_CONJUGATION_ERRORS.md`: the engine",
            "differs from libqutrub there on purpose. Do not \"fix\" one.",
            "",
            "- `[pureKasra]` the majhūl māḍī takes a pure kasra: خِفْتُ, not خُفْتُ.",
            "- `[fathaAynAmr]` the command of a fatḥa-ʿayn verb keeps its fatḥa: نَمْ, not نِمْ.",
            "- `[mergedTaa]` a lām ت meets a tāʾ suffix and the two merge: مُتُّ, not مُتْتُ.",
            "",
        ]
        for root in babRoots {
            for form in root.recordedForms {
                sections.append(differences(root, form, service))
                sections.append("")
            }
        }
        for root in mergeRoots {
            for form in root.recordedForms where AjwafRecordedDecision.mergedTaaForms[root.key]?.contains(form) == true {
                sections.append(differences(root, form, service))
                sections.append("")
            }
        }
        for root in fathaAynRoots {
            sections.append(differences(root, .i, service))
            sections.append("")
        }

        sections.append("## Every chart")
        sections.append("")
        sections.append("Form I on each bāb's root, then each mazīd form on the first of those roots that has it. An empty")
        sections.append("cell is a word the engine does not make.")
        sections.append("")
        for root in babRoots {
            sections.append(chart(root, .i, service))
            sections.append("")
        }
        for form in VerbForm.allCases where form != .i {
            guard let root = babRoots.first(where: { $0.forms[form] != nil }) else { continue }
            sections.append(chart(root, form, service))
            sections.append("")
        }
        return sections.joined(separator: "\n")
    }

    /// "Form I · bāb au · قول": Latin first, so the heading reads left to right.
    private static func title(_ root: Root, _ form: VerbForm) -> String {
        let bab = root.bab(for: form).map { " · bāb \($0.rawValue)" } ?? ""
        return "Form \(form.rawValue)\(bab) · \(root.key)"
    }

    /// The cells of one root-form where the ajwaf word is not the sālim one, each
    /// with its recorded decision's tag. A form with none says so in one line.
    private static func differences(_ root: Root, _ form: VerbForm, _ service: ConjugationService) -> String {
        let salim = SalimConjugator()
        func cell(_ shape: ChartShape, _ slot: PronounSlot) -> String? {
            let spec = ConjugationSpec(root: root, form: form, shape: shape)
            // CHOICE: a chart the root doesn't have (قول X has no passive), or a row the
            // chart doesn't have, is blank: sālim is not asked. A cell only sālim fills
            // says "no word".
            guard service.chartExists(spec), shape.tense.slots.contains(slot) else { return nil }
            let word = service.conjugate(spec, slot: slot)
            let decision = AjwafRecordedDecision.of(root, form, shape, slot)
            // CHOICE: a recorded decision shows even where it is the sālim word
            // (موت VI), so every cell the doc names is marked.
            guard word != salim.conjugate(spec, slot: slot) || decision != nil else { return nil }
            let shown = word ?? "no word"
            return decision.map { "\(shown) \($0.tag)" } ?? shown
        }
        let differs = ChartShape.all.contains { shape in shape.tense.slots.contains { cell(shape, $0) != nil } }
        guard differs else {
            return "### \(title(root, form))\n\nEvery word is the sālim word for the same letters."
        }
        return table(title: title(root, form), citation: service.citation(root, form: form), word: cell)
    }

    /// Every chart of one root-form, every cell.
    private static func chart(_ root: Root, _ form: VerbForm, _ service: ConjugationService) -> String {
        table(title: title(root, form), citation: service.citation(root, form: form), word: {
            service.conjugate(ConjugationSpec(root: root, form: form, shape: $0), slot: $1)
        })
    }
}

@Suite("Ajwaf chart audit")
struct AjwafChartAuditTests {
    let service: ConjugationService
    let lexicon: LexiconService

    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        // CHOICE: withEngine, not load(), so these test this engine even if the
        // switch to it is undone.
        service = try ConjugationService.withEngine(AjwafConjugator(), for: .ajwaf, corpus: corpus)
        lexicon = try LexiconService.load()
    }

    @Test func theAjwafAuditIsWhatTheEngineMakes() throws {
        try ChartAudit.check(try ChartAudit.ajwaf(service, lexicon: lexicon), against: "docs/audit/ajwaf-charts.md")
    }

    /// The opening tags every cell the doc counts for the command (8) and the
    /// merge (56).
    @Test func theOpeningTagsEveryCountedCell() throws {
        let audit = try ChartAudit.ajwaf(service, lexicon: lexicon)
        let opening = try #require(audit.components(separatedBy: "## Every chart").first)
        let rows = opening.split(separator: "\n").filter { $0.hasPrefix("|") }
        func tagged(_ decision: AjwafRecordedDecision) -> Int {
            rows.map { $0.components(separatedBy: decision.tag).count - 1 }.reduce(0, +)
        }
        #expect(tagged(.fathaAynAmr) == 8)
        #expect(tagged(.mergedTaa) == 56)
    }

    /// The three roots have between them every mazīd form a hollow root has, and
    /// one of each bāb.
    @Test func theBabRootsCoverEveryFormAndBab() throws {
        let babRoots = try ChartAudit.ajwafBabRoots.map { try #require(lexicon.root(forKey: $0)) }
        let hollow = lexicon.roots.filter { $0.verbType.group == .ajwaf }
        #expect(Set(babRoots.flatMap(\.recordedForms)) == Set(hollow.flatMap(\.recordedForms)))
        #expect(Set(babRoots.compactMap { $0.bab(for: .i) }) == Set(hollow.compactMap { $0.bab(for: .i) }))
    }
}
