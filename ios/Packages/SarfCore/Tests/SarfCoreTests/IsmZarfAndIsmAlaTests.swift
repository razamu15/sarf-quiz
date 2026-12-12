// Ism ẓarf and ism āla: each verb type's rule for the first, the stored words for both.

import Foundation
import Testing
@testable import SarfCore

@Suite("Ism ẓarf and ism āla")
struct IsmZarfAndIsmAlaTests {
    let lexicon: LexiconService
    let service: ConjugationService

    init() throws {
        lexicon = try LexiconService.load(.importedLexicon)
        service = try ConjugationService.load(for: .importedLexicon)
    }

    private func noun(_ key: String, _ type: DerivedNounType, _ form: VerbForm = .i) throws -> String? {
        service.derivedNoun(try #require(lexicon.root(forKey: key), "\(key)"), form: form, type: type)
    }

    /// A fatḥa after a present in fatḥa or ḍamma, a kasra after one in kasra, and each weak
    /// verb type's own shape.
    @Test(arguments: [
        ("كتب", "مَكْتَب"), ("ذهب", "مَذْهَب"), ("جلس", "مَجْلِس"), ("نزل", "مَنْزِل"),    // sālim
        ("ءخذ", "مَأْخَذ"), ("قرء", "مَقْرَأ"),                                          // mahmūz
        ("مرر", "مَمَرّ"), ("حلل", "مَحِلّ"),                                            // muḍāʿaf
        ("وعد", "مَوْعِد"), ("وضع", "مَوْضِع"), ("وجل", "مَوْجِل"), ("يتم", "مَيْتَم"),    // mithāl
        ("كون", "مَكَان"), ("نوم", "مَنَام"), ("بيت", "مَبِيت"), ("صيف", "مَصِيف"),       // ajwaf
        ("جري", "مَجْرَى"), ("دعو", "مَدْعَى"), ("رعي", "مَرْعَى"),                        // nāqiṣ
    ])
    func theRuleOfEachVerbType(key: String, word: String) throws {
        #expect(try noun(key, .ismZarf) == word)
    }

    /// A verb that breaks the rule has the word it is known by, not the rule's.
    @Test(arguments: [("سجد", "مَسْجِد"), ("غرب", "مَغْرِب"), ("طير", "مَطَار"), ("فرر", "مَفَرّ")])
    func anExceptionIsItsStoredWord(key: String, word: String) throws {
        let root = try #require(lexicon.root(forKey: key))
        let rootForm = try #require(root.forms[.i])
        #expect(rootForm.irregularIsmZarf == word)
        #expect(try noun(key, .ismZarf) == word)
    }

    /// An exception the rule already gives is a mistake in the list.
    @Test func noExceptionIsWhatTheRuleGives() throws {
        let irregular = lexicon.roots.filter { $0.forms[.i]?.irregularIsmZarf != nil }
        #expect(!irregular.isEmpty)
        for root in irregular {
            let own = try #require(root.forms[.i])
            let regular = Root(radicals: root.radicals, verbType: root.verbType, forms: [.i: RootForm(
                bab: own.bab, isTransitive: own.isTransitive, masdar: own.masdar, faaDrops: own.faaDrops,
                meanings: own.meanings, english: own.english)])
            let byRule = try #require(service.derivedNoun(regular, form: .i, type: .ismZarf))
            #expect(byRule != own.irregularIsmZarf, "\(root.key)")
        }
    }

    /// A verb with a tool noun has its first one; a verb without has none, not a made-up one.
    @Test func anIsmAlaIsTheFirstStoredWordOrNothing() throws {
        #expect(try noun("فتح", .ismAla) == "مِفْتَاح")
        #expect(try noun("نظر", .ismAla) == "مِنْظَار")
        #expect(try noun("وزن", .ismAla) == "مِيزَان")
        #expect(try noun("جلس", .ismAla) == nil)
    }

    /// Both belong to Form I: مُسْتَخْرَج is asked as an ism mafʿūl alone.
    @Test func noOtherFormHasEither() throws {
        for root in lexicon.roots {
            for form in root.recordedForms where form != .i {
                #expect(service.derivedNoun(root, form: form, type: .ismZarf) == nil)
                #expect(service.derivedNoun(root, form: form, type: .ismAla) == nil)
            }
        }
        let kharaja = try #require(lexicon.root(forKey: "خرج"))
        #expect(service.derivedNoun(kharaja, asIfInForm: .iii, type: .ismZarf) == nil)
    }

    /// Every Form I verb with an engine has an ism ẓarf; with no bāb there is none to give.
    @Test func everyFormIVerbHasAnIsmZarf() throws {
        for root in lexicon.roots where root.forms[.i] != nil && engineBacking(for: root.verbType.group) == .engine {
            let word = try #require(service.derivedNoun(root, form: .i, type: .ismZarf), "\(root.key)")
            #expect(word.hasPrefix("مَ"), "\(root.key) \(word)")
            #expect(word == word.precomposedStringWithCanonicalMapping, "\(root.key)")
        }
        #expect(service.waznOfDerived(form: .i, type: .ismZarf, bab: .ai) == "مَفْعِل")
        #expect(service.waznOfDerived(form: .i, type: .ismZarf, bab: nil) == nil)
    }

    /// Only Form I may carry them, and an empty list is an error, not "none".
    @Test(arguments: [
        #""I": {"bab": "aa", "trans": true, "meanings": ["to open"], "ismAla": []}"#,
        #""II": {"trans": true, "meanings": ["to open"], "ismZarf": "مَفْتَح"}"#,
        #""II": {"trans": true, "meanings": ["to open"], "ismAla": [{"word": "مِفْتَاح", "meaning": "key"}]}"#,
    ])
    func aMisplacedOrEmptyNounIsRefused(form: String) {
        let json = #"{"root": ["ف", "ت", "ح"], "type": "salim", "forms": {\#(form)}}"#
        #expect(throws: DecodingError.self) { try JSONDecoder().decode(Root.self, from: Data(json.utf8)) }
    }
}
