// What a section label draws at its far end: the verdict mark, in its colour.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct SectionLabelTests {
    @Test func aTickedLabelDrawsTheTickInCorrect() throws {
        let label = try RenderedView(SectionLabel("Tense", mark: .tick))
        #expect(label.contains(Midad.correct))
    }

    @Test func aCrossedLabelDrawsTheCrossInWrong() throws {
        let label = try RenderedView(SectionLabel("Who the doer can be", note: "select all that apply", mark: .cross))
        #expect(label.contains(Midad.wrong))
    }

    @Test func aLabelWithNoMarkDrawsNeither() throws {
        let label = try RenderedView(SectionLabel("Who the doer can be", note: "select all that apply"))
        #expect(!label.contains(Midad.correct))
        #expect(!label.contains(Midad.wrong))
    }
}
