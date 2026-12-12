// The parse card's rows that ask about the pronoun, one by one.

import SarfQuiz
import Testing
@testable import Awzan

struct ParseAxisAsksAboutThePronounTests {
    @Test(arguments: [
        (ParseAxis.form, false), (.tense, false), (.mood, false), (.voice, false),
        (.doer, true), (.gender, true), (.person, true), (.number, true),
    ])
    func theRowsAboutThePronoun(_ axis: ParseAxis, _ asks: Bool) {
        #expect(axis.asksAboutThePronoun == asks)
    }
}
