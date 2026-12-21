// The mark on a common verb: read when it is there, absent otherwise, refused when written false.

import Foundation
import Testing
@testable import SarfCore

@Suite("Common verbs")
struct RootFormCommonTests {
    private func formI(_ mark: String) throws -> RootForm {
        try JSONDecoder().decode(RootForm.self, from: Data(#"{"bab":"au","trans":true,"meanings":["to write"]\#(mark)}"#.utf8))
    }

    @Test func aMarkedFormIsCommon() throws {
        #expect(try formI(#","common":true"#).isCommon)
    }

    @Test func aFormWithNoMarkIsNot() throws {
        #expect(try !formI("").isCommon)
    }

    @Test func aMarkWrittenFalseIsRefused() {
        #expect(throws: DecodingError.self) { try formI(#","common":false"#) }
    }
}
