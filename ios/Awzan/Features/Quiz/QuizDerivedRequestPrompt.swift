// The prompt card of a pick-the-derivative question: the verb, its gloss, and the noun wanted as pills.

import SarfCore
import SarfQuiz
import SwiftUI

/// The verb as its past he-form, its gloss, and which of its derived nouns is wanted.
///
///     اِسْتَمَدَّ   “to seek help / draw from”
///     Form X · doer noun اسْم فَاعِل
///
/// Used by: QuizPromptSection, for a `derivedRequest` prompt.
struct QuizDerivedRequestPrompt: View {
    let verb: String
    let gloss: String
    /// The noun wanted: its form and noun type are the pills.
    let wordSpec: WordSpec
    let size: PromptCardSize

    var body: some View {
        PromptCard(Self.content(verb: verb, gloss: gloss, wordSpec: wordSpec), size: size)
    }

    // CHOICE: a word spec with no derived noun stops the app, as Question.ask does.

    /// The card's content: the verb as it is, the gloss in quotation marks, the pills.
    ///
    /// Used by: body, and QuizDerivedRequestPromptTests.
    static func content(verb: String, gloss: String, wordSpec: WordSpec) -> PromptCardContent {
        guard let nounType = wordSpec.derivedNounType else {
            preconditionFailure("a pick-the-derivative question is about a derived noun")
        }
        return .derivedRequest(
            verb: verb,
            gloss: gloss.quotedOnPromptCard,
            pills: pills(form: wordSpec.form, nounType: nounType))
    }

    /// The noun wanted: its form, then the noun in English beside its Arabic name.
    ///
    ///     Form X, ism fāʿil   Form X · doer noun اسْم فَاعِل
    ///
    /// Used by: content(verb:gloss:wordSpec:), and QuizDerivedRequestPromptTests.
    static func pills(form: VerbForm, nounType: DerivedNounType) -> [PromptPill] {
        [
            PromptPill(form.name, arabic: nil),
            PromptPill(nounType.translation, arabic: nounType.term.arabic),
        ]
    }
}

#if DEBUG
/// The design's sample: مدد, Form X, its ism fāʿil.
///
/// Used by: the two previews below.
@MainActor private func derivedRequestSample(_ size: PromptCardSize) -> some View {
    QuizDerivedRequestPrompt(
        verb: "اِسْتَمَدَّ",
        gloss: "to seek help / draw from",
        wordSpec: QuizPromptPreview.wordSpec("مدد", .x, .derivedNoun(type: .ismFail)),
        size: size)
}

#Preview("QuizDerivedRequestPrompt · Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { derivedRequestSample($0) }
}

#Preview("QuizDerivedRequestPrompt · Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { derivedRequestSample($0) }
        .preferredColorScheme(.dark)
}
#endif
