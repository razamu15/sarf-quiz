// The verb forms a student can pick for a quiz.

import SarfCore

extension VerbForm {
    // CHOICE: every form the engine conjugates, written out: I–VIII and X. Form IX is
    // shown for recognition only and has no charts to draw a word from, so it is not
    // offered. A test keeps this list the same as the conjugation service's.
    /// The forms a student can pick for a quiz, in order.
    ///
    /// Used by: Practice's form chips, its Which verbs card's answer and its empty rows;
    /// Coverage (an advanced start, and the forms not covered yet); PracticeFormSectionTests.
    public static let offeredForms: [VerbForm] = [.i, .ii, .iii, .iv, .v, .vi, .vii, .viii, .x]
}
