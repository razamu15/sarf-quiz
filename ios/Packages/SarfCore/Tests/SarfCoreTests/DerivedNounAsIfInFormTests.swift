// A root's derived noun as if it were used in a form, checked against what the JS's made-up root gives.

import Foundation
import Testing
@testable import SarfCore

/// `derived-nouns-as-if-in-form.json`, as `dump-derived-nouns-as-if-in-form.mjs`
/// writes it: for every root, every form that conjugates and every noun type,
/// the noun the which-form question's made-up root gives in the JS.
///
/// Used by: the tests below.
private struct MadeUpRootNouns: Decodable {
    /// One root's nouns, as the file writes them.
    struct RootLine: Decodable {
        let root: String
        let type: String
        /// By form ("V"), then noun type ("ismFail"); null where there is none.
        let forms: [String: [String: String?]]
    }

    let rootsHash: String
    let roots: [RootLine]

    // CHOICE: the file sits beside the test target and is read from this file's
    // own path, as the chart audit reads docs/. Bundling it as a test resource
    // would give the test target a Bundle.module of its own, and every test that
    // reads roots.json or the corpus from SarfCore's bundle would stop finding it.
    /// The committed file, read from the package's Tests/Fixtures folder.
    ///
    /// Used by: the tests below.
    static func load() throws -> MadeUpRootNouns {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Fixtures/derived-nouns-as-if-in-form.json")
        return try JSONDecoder().decode(MadeUpRootNouns.self, from: Data(contentsOf: file))
    }

    /// The JS's noun for one root, form and type. Nil when the JS has none.
    ///
    /// Used by: the comparisons below.
    func noun(_ rootKey: String, _ form: VerbForm, _ type: DerivedNounType) -> String? {
        roots.first { $0.root == rootKey }?.forms[form.rawValue]?[type.rawValue] ?? nil
    }
}

/// The forms the which-form question can offer: every form but IX.
///
/// Used by: the tests below.
private let askedForms = VerbForm.allCases.filter { $0 != .ix }

/// Every root, form and noun type where the service and the JS's made-up root
/// disagree, written out, for the roots `isIncluded` picks.
///
/// Used by: the comparisons below.
private func disagreements(
    _ service: ConjugationService, _ lexicon: LexiconService, _ nouns: MadeUpRootNouns,
    rootsWhere isIncluded: (Root) -> Bool
) -> (compared: Int, wrong: [String]) {
    var compared = 0
    var wrong: [String] = []
    for root in lexicon.roots where isIncluded(root) {
        for form in askedForms {
            for type in DerivedNounType.inTheWebEngines {
                compared += 1
                let swift = service.derivedNoun(root, asIfInForm: form, type: type)
                let js = nouns.noun(root.key, form, type)
                if swift != js { wrong.append("\(root.key) \(form.rawValue) \(type.rawValue): \(swift ?? "nil") ≠ \(js ?? "nil")") }
            }
        }
    }
    return (compared, wrong)
}

@Suite("A derived noun as if in a form")
struct DerivedNounAsIfInFormTests {
    /// An edited lexicon fails here, as "regenerate", not as a thousand nouns.
    @Test func theFileIsForTheBundledLexicon() throws {
        #expect(try MadeUpRootNouns.load().rootsHash == contentHash(of: try resource("roots")),
                "regenerate: node web-prototype/tools/dump-derived-nouns-as-if-in-form.mjs")
    }

    @Test func theFileHasEveryRootEveryAskedFormAndEveryNounType() throws {
        let nouns = try MadeUpRootNouns.load()
        let lexicon = try LexiconService.load()
        #expect(nouns.roots.map(\.root) == lexicon.roots.map(\.key))
        #expect(nouns.roots.map(\.type) == lexicon.roots.map(\.verbType.rawValue))
        for line in nouns.roots {
            #expect(Set(line.forms.keys) == Set(askedForms.map(\.rawValue)), "\(line.root)")
            for (form, byType) in line.forms {
                #expect(Set(byType.keys) == Set(DerivedNounType.inTheWebEngines.map(\.rawValue)), "\(line.root) \(form)")
            }
        }
    }

    /// Every verb type with an engine gives the JS's noun in every form, the ones
    /// its roots aren't used in included.
    @Test func aTypeOnItsEngineGivesTheMadeUpRootsNoun() throws {
        let onEngine = { (root: Root) in engineBacking(for: root.verbType.group) == .engine }
        let lexicon = try LexiconService.load()
        let result = disagreements(try ConjugationService.load(), lexicon, try MadeUpRootNouns.load(), rootsWhere: onEngine)
        // Sālim, mahmūz, muḍāʿaf and ajwaf at least.
        #expect(lexicon.roots.filter(onEngine).count >= 96)
        #expect(result.compared == lexicon.roots.filter(onEngine).count * askedForms.count * DerivedNounType.inTheWebEngines.count)
        #expect(result.wrong.isEmpty, "\(result.wrong.count) differ: \(result.wrong.prefix(10))")
    }

    /// A type still read from the corpus gives its roots' own nouns, and nothing
    /// for a form they aren't used in. No test needed once every type has its engine.
    @Test func aTypeOnTheCorpusHasNounsOnlyInItsRootsOwnForms() throws {
        let service = try ConjugationService.load()
        let nouns = try MadeUpRootNouns.load()
        for root in try LexiconService.load().roots where engineBacking(for: root.verbType.group) == .corpus {
            for form in askedForms {
                for type in DerivedNounType.inTheWebEngines {
                    let expected = root.forms[form] == nil ? nil : nouns.noun(root.key, form, type)
                    #expect(service.derivedNoun(root, asIfInForm: form, type: type) == expected,
                            "\(root.key) \(form.rawValue) \(type.rawValue)")
                }
            }
        }
    }

    // FUTURE FIX, lafīf engine: once lafīf has an engine in the JS and here,
    // regenerate the file and delete this test; the comparison above then covers lafīf.
    /// Lafīf has no engine here or in the JS, so neither has any noun.
    @Test func aTypeWithNoEngineHasNoNoun() throws {
        let service = try ConjugationService.load()
        let nouns = try MadeUpRootNouns.load()
        let unbuilt = try LexiconService.load().roots.filter { engineBacking(for: $0.verbType.group) == .unbuilt }
        #expect(!unbuilt.isEmpty)
        for root in unbuilt {
            for form in askedForms {
                for type in DerivedNounType.inTheWebEngines {
                    #expect(service.derivedNoun(root, asIfInForm: form, type: type) == nil)
                    #expect(nouns.noun(root.key, form, type) == nil, "\(root.key) \(form.rawValue) \(type.rawValue)")
                }
            }
        }
    }

    /// In a form the root is used in, the noun is its own: خرج takes no object in
    /// Form V, so it has no ism mafʿūl there, made-up or not.
    @Test func aFormTheRootIsUsedInGivesItsOwnNoun() throws {
        let service = try ConjugationService.load()
        let kharaja = try #require(try LexiconService.load().root(forKey: "خرج"))
        #expect(kharaja.recordedForms == [.i, .ii, .iv, .v, .x])
        #expect(service.derivedNoun(kharaja, asIfInForm: .v, type: .ismMaful) == nil)
        #expect(service.derivedNoun(kharaja, asIfInForm: .v, type: .ismFail) == "مُتَخَرِّج")
        #expect(service.derivedNoun(kharaja, asIfInForm: .i, type: .masdar) == "خُرُوج")
        for form in kharaja.recordedForms {
            for type in DerivedNounType.inTheWebEngines {
                #expect(service.derivedNoun(kharaja, asIfInForm: form, type: type)
                        == service.derivedNoun(kharaja, form: form, type: type))
            }
        }
    }

    /// In a form the root isn't used in, the pattern makes the noun from its
    /// letters, as if the verb took an object.
    @Test func aFormTheRootIsNotUsedInGivesThePatternsNoun() throws {
        let service = try ConjugationService.load()
        let lexicon = try LexiconService.load()
        let kataba = try #require(lexicon.root(forKey: "كتب"))
        let kharaja = try #require(lexicon.root(forKey: "خرج"))
        #expect(kataba.forms[.v] == nil)
        #expect(service.derivedNoun(kataba, asIfInForm: .v, type: .ismFail) == "مُتَكَتِّب")
        #expect(kharaja.forms[.iii] == nil)
        #expect(service.derivedNoun(kharaja, asIfInForm: .iii, type: .ismMaful) == "مُخَارَج")
    }

    /// A Form I maṣdar is recorded per root, so شرك, which has no Form I, has
    /// none. Its participles follow the pattern, with no bāb to guess.
    @Test func aRootWithNoFormIHasNoFormIMasdar() throws {
        let service = try ConjugationService.load()
        let sharaka = try #require(try LexiconService.load().root(forKey: "شرك"))
        #expect(sharaka.forms[.i] == nil)
        #expect(service.derivedNoun(sharaka, asIfInForm: .i, type: .masdar) == nil)
        #expect(service.derivedNoun(sharaka, asIfInForm: .i, type: .ismFail) == "شَارِك")
        #expect(service.derivedNoun(sharaka, asIfInForm: .i, type: .ismMaful) == "مَشْرُوك")
    }

    /// The made-up entry takes an object and has no bāb, no maṣdar and no
    /// meaning. The root's own forms are untouched.
    @Test func theMadeUpFormTakesAnObjectAndHasNoBabNoMasdarAndNoMeaning() throws {
        let kharaja = try #require(try LexiconService.load().root(forKey: "خرج"))
        let madeUp = ConjugationService.root(kharaja, asIfInForm: .iii)
        let iii = try #require(madeUp.forms[.iii])
        #expect(iii.isTransitive)
        #expect(iii.bab == nil)
        #expect(iii.masdar == nil)
        #expect(iii.faaDrops == nil)
        #expect(iii.meanings.isEmpty)
        #expect(iii.english == nil)
        #expect(madeUp.radicals == kharaja.radicals)
        #expect(madeUp.verbType == kharaja.verbType)
        #expect(madeUp.recordedForms == [.i, .ii, .iii, .iv, .v, .x])
        for form in kharaja.recordedForms { #expect(madeUp.forms[form] == kharaja.forms[form]) }
    }

    // The iOS simulator has no exit tests, so this one runs only under `swift test` on the Mac.
    #if os(macOS)
    /// A made-up entry never takes the place of a form the root is used in:
    /// asking for خرج's Form I that way stops the process.
    @Test func aMadeUpEntryStopsOnAFormTheRootIsUsedIn() async throws {
        let result = try await #require(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            guard let kharaja = try LexiconService.load().root(forKey: "خرج") else { return }
            _ = ConjugationService.root(kharaja, asIfInForm: .i)
        }
        #expect(String(decoding: result.standardErrorContent, as: UTF8.self).contains("ask for its own noun"))
    }
    #endif
}
