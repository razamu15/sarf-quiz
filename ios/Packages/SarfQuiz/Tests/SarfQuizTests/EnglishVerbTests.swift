// How a form's gloss and English parts become the pieces a reading is built from.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("English verb")
struct EnglishVerbTests {
    /// A form of a root in the bundled lexicon, or the test fails.
    ///
    /// Used by: the tests below that read the lexicon.
    private func rootForm(_ key: String, _ form: VerbForm) throws -> RootForm {
        let root = try #require(try LexiconService.load().root(forKey: key), "\(key) is not in the lexicon")
        return try #require(root.forms[form], "\(key) has no Form \(form.rawValue)")
    }

    /// A form written the way roots.json writes one.
    ///
    /// Used by: the tests below that need a form the lexicon doesn't have.
    private func rootForm(json: String) throws -> RootForm {
        try JSONDecoder().decode(RootForm.self, from: Data(json.utf8))
    }

    @Test func aToBeGlossIsAStative() throws {
        #expect(EnglishVerb(try rootForm("سلم", .i)) == .stative(quality: "safe"))
    }

    /// "to be empty / to be free of": each sense loses its "to be".
    @Test func everySenseOfAStativeLosesItsToBe() throws {
        #expect(EnglishVerb(try rootForm("خلو", .i)) == .stative(quality: "empty / free of"))
    }

    /// Only "to be " with its space makes a stative: "to begin" and "to become
    /// full" are actions.
    @Test func aGlossThatOnlyStartsWithBeIsAnAction() throws {
        guard case .action(let begin) = EnglishVerb(try rootForm("بدء", .i)) else {
            Issue.record("بدء I is an action")
            return
        }
        #expect(begin.base == "begin")
        guard case .action(let becomeFull) = EnglishVerb(try rootForm("ملء", .viii)) else {
            Issue.record("ملء VIII is an action")
            return
        }
        #expect(becomeFull.base == "become full")
    }

    @Test func anActionKeepsItsEnglishParts() throws {
        #expect(EnglishVerb(try rootForm("كتب", .i)) == .action(.init(
            base: "write", past: "wrote", pastParticiple: "written", thirdPersonPresent: "writes", gerund: "writing")))
    }

    /// "to massacre / to slaughter" reads as massacre.
    @Test func anActionReadsOnlyItsFirstSense() throws {
        guard case .action(let action) = EnglishVerb(try rootForm("قتل", .ii)) else {
            Issue.record("قتل II is an action")
            return
        }
        #expect(action.base == "massacre")
    }

    /// ظهر I records no past participle, so its passive reads "was appeared".
    @Test func aMissingPastParticipleIsThePast() throws {
        guard case .action(let action) = EnglishVerb(try rootForm("ظهر", .i)) else {
            Issue.record("ظهر I is an action")
            return
        }
        #expect(action.pastParticiple == "appeared")
    }

    @Test func anActionWithNoEnglishPartsHasNoReading() throws {
        #expect(EnglishVerb(try rootForm(json: #"{"trans":true,"meanings":["to write"]}"#)) == nil)
    }

    /// A stative needs no English parts: was, is and are come from the reading.
    @Test func aStativeNeedsNoEnglishParts() throws {
        #expect(EnglishVerb(try rootForm(json: #"{"trans":false,"meanings":["to be safe"]}"#)) == .stative(quality: "safe"))
    }

    /// So no form in the lexicon loses its reading for want of English parts.
    @Test func everyFormInTheLexiconHasAnEnglishVerb() throws {
        for root in try LexiconService.load().roots {
            for (form, details) in root.forms {
                #expect(EnglishVerb(details) != nil, "\(root.key) \(form.rawValue): \(details.quizMeaning)")
            }
        }
    }
}
