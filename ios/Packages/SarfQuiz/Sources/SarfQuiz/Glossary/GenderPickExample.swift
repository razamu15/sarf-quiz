// The one word the app's welcome screen walks through: كَتَبُوا, the facts a parse card asks of it, and a wrong gender picked.

import SarfCore

/// A word that shows how a question goes: its root, form and place in its chart, its
/// doer as a parse card's Gender, Person and Number rows ask it, and a wrong gender
/// picked there. The words are made by the conjugation service.
///
///     katabu   كتب · Form I · past maʿrūf · masculine · 3rd · plural   →   كَتَبُوا
///              feminine picked for masculine   →   كَتَبْنَ
///
/// Used by: the app's welcome screen, for its three steps; GenderPickExampleTests.
public struct GenderPickExample: Sendable {
    /// The root, as the lexicon keys it: `كتب`.
    public let rootKey: String
    public let form: VerbForm
    /// The chart the word is in: past maʿrūf.
    public let shape: ChartShape
    /// The word's row in its chart: they (m, 3+).
    public let slot: PronounSlot
    /// The doer as the Gender, Person and Number rows ask it: masculine, 3rd, plural.
    public let gender: GrammaticalGender
    public let person: GrammaticalPerson
    public let number: GrammaticalNumber
    /// The wrong gender the example picks on the Gender row: feminine.
    public let genderPicked: GrammaticalGender

    /// كَتَبُوا, "they wrote": its wāw shows a masculine plural.
    public static let katabu = GenderPickExample(
        rootKey: "كتب", form: .i, shape: .madiMalum, slot: .p3mp,
        gender: .masculine, person: .third, number: .plural, genderPicked: .feminine)

    /// The word's facts as the chips that are right for it, in a parse card's row order:
    /// past, masculine, 3rd, plural.
    ///
    /// Used by: the app's welcome screen, for its second step; GenderPickExampleTests.
    public var factKeys: [OptionKey] {
        [.tense(shape.tense), .grammaticalGender(gender), .grammaticalPerson(person), .grammaticalNumber(number)]
    }

    /// The example's word: كَتَبُوا. Nil when the conjugation service makes none.
    ///
    /// Used by: the app's welcome screen, for its first step; pickedWordPair(root:conjugation:);
    /// GenderPickExampleTests.
    public func word(root: Root, conjugation: ConjugationService) -> String? {
        precondition(root.key == rootKey, "the root \(root.key) is not the example's, \(rootKey)")
        return conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot)
    }

    /// The word `genderPicked` would have made beside the example's word, with the letters
    /// that differ, made as the Quiz screen's Explain card makes its pair: كَتَبْنَ beside
    /// كَتَبُوا. Nil when either word can't be made.
    ///
    /// Used by: the app's welcome screen, for its third step; GenderPickExampleTests.
    public func pickedWordPair(root: Root, conjugation: ConjugationService) -> PickedWordPair? {
        guard let word = word(root: root, conjugation: conjugation) else { return nil }
        let pickedWord = PickedWord.picking(.grammaticalGender(genderPicked), inPlaceOf: word, form: form,
                                            shape: shape, slot: slot, root: root, conjugation: conjugation)
        switch pickedWord {
        case .word(let pair, after: _):    return pair
        case .asIfInUnlistedForm, .noWord: return nil
        }
    }
}
