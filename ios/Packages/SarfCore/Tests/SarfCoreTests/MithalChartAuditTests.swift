// The mithāl chart audit: where the mithāl engine's words differ from the sālim
// engine's on the same letters, then every chart of the same root-forms. It
// lives in docs/audit/ and is rendered by the engine, so it can't drift from it.
// Rewrite it with
//
//     AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests

import Foundation
import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

/// The mithāl audit, built from two services that differ only in who answers
/// for the mithāl roots: the mithāl engine, or the sālim engine on the same
/// three letters.
///
/// Used by: MithalChartAuditTests.
enum MithalChartAudit {
    /// The two services the audit reads, one per engine.
    ///
    /// Used by: text, differences.
    struct Services {
        let mithal: ConjugationService
        let salim: ConjugationService
    }

    /// A recorded decision in `docs/KNOWN_CONJUGATION_ERRORS.md` that a cell falls
    /// under. None is a bug to fix.
    ///
    ///     formVKeepsFaa   تُوُعِّدَ     not تُعِّدَ
    ///     bareMim         وُعِدْتُم     not وُعِدْتُمْ
    ///     mergedLam       يَقِنَّ       not يَقِنْنَ
    ///
    /// Used by: recordedDecisions, differences, and the count in MithalChartAuditTests.
    enum RecordedDecision: String, CaseIterable {
        /// Form V's māḍī majhūl keeps the fāʾ, where libqutrub deletes it.
        case formVKeepsFaa
        /// The past 2mp ends in a bare mīm.
        case bareMim
        /// A lām that meets an ending opening with the same letter merges with it.
        case mergedLam

        /// What the audit writes after a cell: `[formVKeepsFaa]`.
        ///
        /// Used by: differences, and theOpeningTagsEveryFormVCell's count.
        var tag: String { "[\(rawValue)]" }

        /// Whether the opening shows the cell even where it is the sālim word.
        ///
        /// CHOICE: only mithāl's own decision is; the other two are sālim's too, and
        /// are tagged only where a cell shows.
        ///
        /// Used by: differences.
        var showsEvenWhereSalims: Bool {
            switch self {
            case .formVKeepsFaa: return true
            case .bareMim:       return false
            case .mergedLam:     return false
            }
        }
    }

    /// The decisions one cell falls under, in the order they are listed.
    ///
    /// Used by: differences, and the count in MithalChartAuditTests.
    static func recordedDecisions(_ root: Root, _ form: VerbForm, _ shape: ChartShape, _ slot: PronounSlot) -> [RecordedDecision] {
        var decisions: [RecordedDecision] = []
        if form == .v && shape.tense == .madi && shape.voice == .majhul { decisions.append(.formVKeepsFaa) }
        if shape.tense == .madi && slot == .p2mp { decisions.append(.bareMim) }
        let ending = MithalGrammar.ending(shape.endingSet, slot)
        if ending.mark == .sukun && ending.suffix.unicodeScalars.first == root.radicals.lam { decisions.append(.mergedLam) }
        return decisions
    }

    /// Whether a radical is a hamza: يءس is the one mithāl root with one.
    ///
    /// Used by: samples, title.
    private static func hasHamza(_ root: Root) -> Bool {
        [root.radicals.fa, root.radicals.ayn, root.radicals.lam].contains("ء")
    }

    /// The root-forms the opening shows: in Form I one root for each verb type,
    /// bāb and `faaDrops`, in each other form one root for each verb type. A
    /// root with a hamza is its own group. In each group the first root in the
    /// lexicon that takes an object wins, so the passive charts show, else the
    /// first.
    ///
    /// CHOICE: by verb type as well as bāb, since the wāw and the yāʾ part in
    /// the same bāb (وَضَعَ يَضَعُ, يَمِنَ يَيْمَنُ); and يءس on its own, so its
    /// seated hamzas don't fill the yāʾī bāb ia table.
    ///
    /// Used by: text, and MithalChartAuditTests' coverage check.
    static func samples(_ lexicon: LexiconService) -> [(root: Root, form: VerbForm)] {
        struct Group: Hashable {
            let verbType: VerbType
            let bab: Bab?
            let faaDrops: Bool?
            let hasHamza: Bool
        }
        let mithal = lexicon.roots.filter { $0.verbType.group == .mithal }
        var picked: [(root: Root, form: VerbForm)] = []
        for form in VerbForm.allCases {
            let using = mithal.filter { $0.forms[form] != nil }
            let objectFirst = using.filter { $0.forms[form]?.isTransitive == true } + using.filter { $0.forms[form]?.isTransitive == false }
            var seen: Set<Group> = []
            var chosen: Set<String> = []
            for root in objectFirst {
                let usage = root.forms[form]
                let group = Group(verbType: root.verbType, bab: usage?.bab, faaDrops: usage?.faaDrops, hasHamza: hasHamza(root))
                if seen.insert(group).inserted { chosen.insert(root.key) }
            }
            picked += using.filter { chosen.contains($0.key) }.map { (root: $0, form: form) }
        }
        return picked
    }

    /// Every root whose Form V takes an object: the roots the Form V decision
    /// covers, shown after the samples where they are not among them.
    ///
    /// Used by: text.
    private static func formVDecisionRoots(_ lexicon: LexiconService, besides samples: [(root: Root, form: VerbForm)]) -> [Root] {
        lexicon.roots.filter { root in
            root.verbType.group == .mithal && root.forms[.v]?.isTransitive == true
                && !samples.contains { $0.root.key == root.key && $0.form == .v }
        }
    }

    /// A table's heading: "Form I · bāb ia · وسع · its wāw drops".
    ///
    /// Used by: differences, chart.
    private static func title(_ root: Root, _ form: VerbForm) -> String {
        var parts = ["Form \(form.rawValue)"]
        if let bab = root.bab(for: form) { parts.append("bāb \(bab.rawValue)") }
        parts.append(root.key)
        switch root.forms[form]?.faaDrops {
        case true?:  parts.append("its wāw drops")
        case false?: parts.append("its wāw stays")
        case nil:    break
        }
        if hasHamza(root) { parts.append("a hamza") }
        return parts.joined(separator: " · ")
    }

    /// The mithāl answer, with sālim's beside it where the two differ.
    ///
    /// Used by: differences, for the citation and the nouns.
    private static func besideSalim(_ mithal: String?, _ salim: String?) -> String {
        let shown = mithal ?? "none"
        return scalars(mithal) == scalars(salim) ? shown : "\(shown) (sālim \(salim ?? "none"))"
    }

    /// One root-form of the opening: the cells where the mithāl word is not the
    /// sālim one, each with its tags, then the nouns that differ. A root-form
    /// with no difference says so in one line.
    ///
    /// Used by: text.
    private static func differences(_ services: Services, _ root: Root, _ form: VerbForm) -> String {
        func cell(_ shape: ChartShape, _ slot: PronounSlot) -> String? {
            let spec = ConjugationSpec(root: root, form: form, shape: shape)
            let mithal = services.mithal.conjugate(spec, slot: slot)
            let salim = services.salim.conjugate(spec, slot: slot)
            let decisions = recordedDecisions(root, form, shape, slot)
            let differs = scalars(mithal) != scalars(salim)
            guard differs || (mithal != nil && decisions.contains(where: \.showsEvenWhereSalims)) else { return nil }
            return ([mithal ?? "no word"] + decisions.map(\.tag)).joined(separator: " ")
        }
        let differingNouns = DerivedNounType.inTheWebEngines.filter {
            scalars(services.mithal.derivedNoun(root, form: form, type: $0)) != scalars(services.salim.derivedNoun(root, form: form, type: $0))
        }
        let mithalCitation = services.mithal.citation(root, form: form)
        let salimCitation = services.salim.citation(root, form: form)
        let anyCell = ChartShape.all.contains { shape in PronounSlot.allCases.contains { cell(shape, $0) != nil } }
        guard anyCell || !differingNouns.isEmpty || scalars(mithalCitation) != scalars(salimCitation) else {
            return "### \(title(root, form))\n\nEvery word and noun is the sālim one for the same letters."
        }
        var lines = [ChartAudit.table(title: title(root, form), citation: besideSalim(mithalCitation, salimCitation), word: cell)]
        lines.append("")
        if differingNouns.isEmpty {
            lines.append("Every noun is the sālim one.")
        } else {
            lines.append("Nouns that differ: " + differingNouns.map { type in
                "\(type.rawValue) " + besideSalim(services.mithal.derivedNoun(root, form: form, type: type),
                                                  services.salim.derivedNoun(root, form: form, type: type))
            }.joined(separator: " · "))
        }
        return lines.joined(separator: "\n")
    }

    /// One root-form in full: every cell, and its three nouns.
    ///
    /// Used by: text.
    private static func chart(_ service: ConjugationService, _ root: Root, _ form: VerbForm) -> String {
        let grid = ChartAudit.table(title: title(root, form), citation: service.citation(root, form: form), word: {
            service.conjugate(ConjugationSpec(root: root, form: form, shape: $0), slot: $1)
        })
        let nouns = DerivedNounType.inTheWebEngines.map { "\($0.rawValue) \(service.derivedNoun(root, form: form, type: $0) ?? "none")" }
        return grid + "\n\nNouns: " + nouns.joined(separator: " · ")
    }

    /// The whole file.
    ///
    /// Used by: MithalChartAuditTests.
    static func text(_ services: Services, lexicon: LexiconService) -> String {
        let samples = samples(lexicon)
        let decisionRoots = formVDecisionRoots(lexicon, besides: samples)
        let shown = samples + decisionRoots.map { (root: $0, form: VerbForm.v) }
        var sections = [
            "# Mithāl charts",
            "",
            "Written by the tests from the engine itself (`MithalChartAuditTests`), so it is always what the app",
            "produces. Rewrite it with `AWZAN_WRITE_AUDIT=1 swift test --filter ChartAuditTests`.",
            "",
            "## Where mithāl differs from sālim",
            "",
            "Each table is one root in one form, compared with what the sālim engine builds from the same three",
            "letters. A cell holds the mithāl word where the two differ, and is blank where they are the same or",
            "there is no such word. \"no word\" is a cell where sālim has a word and mithāl has none. The citation",
            "and the nouns that differ have sālim's beside them.",
            "",
            "Form I has one root for each verb type and bāb, with bāb ia twice for the wāw: a root whose wāw stays",
            "and one whose wāw drops. Each other form has one root for each verb type. A root that takes an object",
            "is picked where there is one, so the passive charts show. يءس, the one mithāl root with a hamza, has",
            "tables of its own: sālim leaves the hamza bare, so its cells differ by the seat too (entry 1.1 of",
            "`docs/KNOWN_CONJUGATION_ERRORS.md`, fixed). Then every other root whose Form V takes an object, for",
            "the first decision below.",
            "",
            "A tag after a word marks a recorded decision in `docs/KNOWN_CONJUGATION_ERRORS.md`: the engine",
            "differs from libqutrub there on purpose, or libqutrub is wrong. Do not \"fix\" one.",
            "",
            "- `[formVKeepsFaa]` Form V's māḍī majhūl keeps the fāʾ: تُوُعِّدَ, not تُعِّدَ. Shown even where it is the",
            "  sālim word, which it always is.",
            "- `[bareMim]` the past 2mp ends in a bare mīm: أُوعِدْتُم. Tagged where the cell shows.",
            "- `[mergedLam]` the lām merges with an ending that opens on the same letter: اِيقَنَّ. Tagged where the",
            "  cell shows.",
            "",
        ]
        for (root, form) in shown {
            sections.append(differences(services, root, form))
            sections.append("")
        }
        // CHOICE: the opening's root-forms in full, not all 104.
        sections.append("## Every chart")
        sections.append("")
        sections.append("The same root-forms in full. An empty cell is a word the engine does not make.")
        sections.append("")
        for (root, form) in shown {
            sections.append(chart(services.mithal, root, form))
            sections.append("")
        }
        return sections.joined(separator: "\n")
    }
}

@Suite("Mithāl chart audit")
struct MithalChartAuditTests {
    let services: MithalChartAudit.Services
    let lexicon: LexiconService

    /// CHOICE: withEngine, not load(), so these test this engine even if the
    /// switch to it is undone.
    init() throws {
        let corpus = try JSONDecoder().decode(GoldenCorpus.self, from: resource("golden-corpus"))
        services = MithalChartAudit.Services(
            mithal: try ConjugationService.withEngine(MithalConjugator(), for: .mithal, corpus: corpus),
            salim: try ConjugationService.withEngine(SalimConjugator(), for: .mithal, corpus: corpus))
        lexicon = try LexiconService.load()
    }

    @Test func theMithalAuditIsWhatTheEngineMakes() throws {
        try ChartAudit.check(MithalChartAudit.text(services, lexicon: lexicon), against: "docs/audit/mithal-charts.md")
    }

    /// The opening tags every Form V cell the decision covers: 14 for each of
    /// وقع, وجه and وعد.
    @Test func theOpeningTagsEveryFormVCell() throws {
        let audit = MithalChartAudit.text(services, lexicon: lexicon)
        let opening = try #require(audit.components(separatedBy: "## Every chart").first)
        let rows = opening.split(separator: "\n").filter { $0.hasPrefix("|") }
        let tag = MithalChartAudit.RecordedDecision.formVKeepsFaa.tag
        #expect(rows.map { $0.components(separatedBy: tag).count - 1 }.reduce(0, +) == 42)
    }

    /// Every verb type in every form the lexicon gives a mithāl root, and in Form I
    /// every bāb and `faaDrops` each verb type has, is sampled.
    @Test func theSamplesCoverEveryGroup() {
        struct Pair: Hashable {
            let form: VerbForm
            let verbType: VerbType
            let bab: Bab?
            let faaDrops: Bool?
        }
        func pair(_ root: Root, _ form: VerbForm) -> Pair {
            Pair(form: form, verbType: root.verbType, bab: root.bab(for: form), faaDrops: root.forms[form]?.faaDrops)
        }
        var used: Set<Pair> = []
        for root in lexicon.roots where root.verbType.group == .mithal {
            for form in root.recordedForms { used.insert(pair(root, form)) }
        }
        let sampled = Set(MithalChartAudit.samples(lexicon).map { pair($0.root, $0.form) })
        #expect(sampled == used)
    }
}
