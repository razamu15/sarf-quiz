// The derived nouns the web prototype has, for the tests that compare with what it wrote out.

@testable import SarfCore
@testable import SarfQuiz

extension DerivedNounType {
    /// The three kinds the web prototype asks about. Ism ẓarf and ism āla are the app's alone.
    ///
    /// Used by: DumpedPlan.quizPlan, DerivedQuestionParityTests.
    static let inTheWebPrototype: [DerivedNounType] = [.ismFail, .ismMaful, .masdar]
}

extension ConjugationService {
    /// The bundled service with no ism ẓarf, so a wrong word is never one the prototype doesn't
    /// have. The reference lexicon has no ism āla.
    ///
    /// Used by: DerivedQuestionParityTests, and the one-noun verb in the pick, kind and form tests.
    static func withTheWebPrototypesNouns() throws -> ConjugationService {
        try ConjugationService(conjugators: engines.mapValues(WithoutIsmZarf.init(engine:)))
    }
}

/// A verb type's engine with its ism ẓarf left out.
///
/// Used by: ConjugationService.withTheWebPrototypesNouns.
private struct WithoutIsmZarf: VerbTypeConjugator {
    let engine: any VerbTypeConjugator

    func conjugate(_ spec: ConjugationSpec, slot: PronounSlot) -> String? { engine.conjugate(spec, slot: slot) }
    func conjugateTable(_ spec: ConjugationSpec) -> [PronounSlot: String] { engine.conjugateTable(spec) }
    func derivedNoun(root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        engine.derivedNoun(root: root, form: form, type: type)
    }
    func regularIsmZarf(root: Root, bab: Bab) -> String? { nil }
    func recognitionCitation(root: Root, form: VerbForm) -> String? {
        engine.recognitionCitation(root: root, form: form)
    }
}
