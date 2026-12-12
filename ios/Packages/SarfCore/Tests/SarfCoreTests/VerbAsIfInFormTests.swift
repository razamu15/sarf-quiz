// A root's verb as if it were used in a form: its own word where it is used, the pattern's where it isn't, and none for a Form I with no bāb.

import Testing
@testable import SarfCore

@Suite("A verb as if in a form")
struct VerbAsIfInFormTests {
    private let service: ConjugationService
    private let lexicon: LexiconService
    private let mudariMajhulRaf: ChartShape

    init() throws {
        service = try ConjugationService.load(for: .importedLexicon)
        lexicon = try LexiconService.load(.importedLexicon)
        mudariMajhulRaf = try #require(ChartShape(tense: .mudari, voice: .majhul, mood: .raf))
    }

    private func root(_ key: String) throws -> Root { try #require(lexicon.root(forKey: key)) }

    /// دلو is used in Form II and not in Form III, so III is made from its letters.
    @Test func aFormTheRootIsNotUsedInGivesThePatternsWord() throws {
        let dalaa = try root("دلو")
        #expect(dalaa.forms[.iii] == nil)
        #expect(service.conjugate(dalaa, asIfInForm: .iii, shape: mudariMajhulRaf, slot: .p3ms) == "يُدَالَى")
        #expect(service.conjugate(ConjugationSpec(root: dalaa, form: .iii, shape: mudariMajhulRaf), slot: .p3ms) == nil)
    }

    /// In a form the root is used in, the word is the one `conjugate` gives, nil included.
    @Test func aFormTheRootIsUsedInGivesItsOwnWord() throws {
        for key in ["دلو", "كتب", "خرج"] {
            let root = try root(key)
            for form in root.recordedForms {
                for shape in ChartShape.all {
                    #expect(service.conjugate(root, asIfInForm: form, shape: shape, slot: .p2ms)
                            == service.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: .p2ms))
                }
            }
        }
    }

    /// No Form I without its bāb, whatever the chart, for every root not used in it.
    @Test func aFormIThatIsNotListedHasNoWord() throws {
        let roots = lexicon.roots.filter { $0.forms[.i] == nil }
        try #require(!roots.isEmpty)
        for root in roots {
            for shape in ChartShape.all {
                #expect(service.conjugate(root, asIfInForm: .i, shape: shape, slot: .p2ms) == nil, "\(root.key)")
            }
        }
    }

    /// What the form itself lacks stays nil: Form VII has no majhūl, Form IX no chart, a
    /// command no هُوَ.
    @Test func whatTheFormLacksIsNil() throws {
        let dalaa = try root("دلو")
        #expect(dalaa.forms[.vii] == nil && dalaa.forms[.ix] == nil)
        #expect(service.conjugate(dalaa, asIfInForm: .vii, shape: mudariMajhulRaf, slot: .p3ms) == nil)
        #expect(service.conjugate(dalaa, asIfInForm: .ix, shape: .madiMalum, slot: .p3ms) == nil)
        let amr = try #require(ChartShape(tense: .amr, voice: .malum, mood: nil))
        #expect(service.conjugate(dalaa, asIfInForm: .iii, shape: amr, slot: .p3ms) == nil)
        #expect(service.conjugate(dalaa, asIfInForm: .iii, shape: amr, slot: .p2ms) == "دَالِ")
    }
}
