// The mahmūz tables, read directly: every stem, ending and noun is sālim's, and
// the two tables of its own name real mahmūz roots.

import Testing
@testable import SarfCore

private func scalars(_ text: String?) -> [UInt32]? {
    text.map { $0.unicodeScalars.map(\.value) }
}

private let stemCharts: [StemChart] = [.madiMalum, .madiMajhul, .mudariMalum, .mudariMajhul]
private let endingSets: [EndingSet] = [.madi, .mudariRaf, .mudariNasb, .mudariJazm]

@Suite("Mahmūz tables are sālim's")
struct MahmuzSharedTablesTests {
    /// Every form, every chart, every bāb and none: the same template.
    @Test func everyStemIsSalims() {
        let babs: [Bab?] = Bab.allCases + [nil]
        for form in VerbForm.allCases {
            for chart in stemCharts {
                for bab in babs {
                    let mahmuz = MahmuzGrammar.stems(for: form)[chart].resolve(bab: bab)
                    let salim = SalimGrammar.stems(for: form)[chart].resolve(bab: bab)
                    #expect(scalars(mahmuz) == scalars(salim), "\(form) \(chart) \(String(describing: bab))")
                }
            }
        }
    }

    @Test func everyEndingIsSalims() {
        for set in endingSets {
            for slot in PronounSlot.allCases {
                #expect(MahmuzGrammar.ending(set, slot) == SalimGrammar.ending(set, slot), "\(set) \(slot)")
            }
        }
    }

    @Test func everyNounTemplateIsSalims() {
        for form in VerbForm.allCases {
            for type in DerivedNounType.inTheWebEngines {
                let mahmuz = MahmuzGrammar.nounStems(for: form)[type]
                let salim = SalimGrammar.nounStems(for: form)[type]
                #expect(scalars(mahmuz) == scalars(salim), "\(form) \(type)")
            }
        }
    }
}

@Suite("Mahmūz tables of its own")
struct MahmuzOwnTablesTests {
    let lexicon: LexiconService

    init() throws { lexicon = try LexiconService.load() }

    /// The list every handout gives, and no more: أذن keeps its hamza.
    @Test func threeVerbsDropTheFaaInTheCommand() {
        #expect(MahmuzGrammar.amrDropsFaa == ["ءخذ", "ءكل", "ءمر"])
        #expect(!MahmuzGrammar.amrDropsFaa.contains("ءذن"))
    }

    @Test func oneFormOfOneRootIsNotWritten() {
        #expect(MahmuzGrammar.unwrittenForms == ["ءخذ": [.viii]])
    }

    /// A key written with a seated hamza (أخذ) matches no root, so its row would
    /// do nothing and say nothing.
    @Test func eachRootTheCommandTableNamesIsAMahmuzRootWithAFormI() throws {
        for key in MahmuzGrammar.amrDropsFaa {
            let root = try #require(lexicon.root(forKey: key), "\(key)")
            #expect(root.verbType == .mahmuz, "\(key)")
            #expect(root.forms[.i] != nil, "\(key)")
        }
    }

    @Test func eachUnwrittenFormIsOneItsRootDeclares() throws {
        for (key, forms) in MahmuzGrammar.unwrittenForms {
            let root = try #require(lexicon.root(forKey: key), "\(key)")
            #expect(root.verbType == .mahmuz, "\(key)")
            for form in forms { #expect(root.forms[form] != nil, "\(key) \(form)") }
        }
    }
}
