// A pick-the-derivative question's prompt card: the verb, the gloss quoted, and the noun wanted as pills.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct QuizDerivedRequestPromptTests {
    /// The design's sample (PromptCard.html).
    @Test func theVerbTheQuotedGlossAndThePills() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("مدد", .x, .derivedNoun(type: .ismFail))
        let content = QuizDerivedRequestPrompt.content(
            verb: "اِسْتَمَدَّ", gloss: "to seek help / draw from", wordSpec: wordSpec)
        #expect(content == .derivedRequest(
            verb: "اِسْتَمَدَّ",
            gloss: "“to seek help / draw from”",
            pills: [PromptPill("Form X", arabic: nil), PromptPill("doer noun", arabic: "اسْم فَاعِل")]))
    }

    /// The pills name the word spec's own form and noun, not a fixed one.
    @Test func thePillsAreTheWordSpecsFormAndNoun() throws {
        let wordSpec = try LexiconWordSpecs.wordSpec("خرج", .iv, .derivedNoun(type: .ismMaful))
        guard case .derivedRequest(_, _, let pills) = QuizDerivedRequestPrompt.content(
            verb: "أَخْرَجَ", gloss: "to expel / bring out", wordSpec: wordSpec)
        else { Issue.record("not a derived request card"); return }
        #expect(pills == [PromptPill("Form IV", arabic: nil), PromptPill("receiver noun", arabic: "اسْم مَفْعُول")])
    }

    /// Each noun is said in English, beside its Arabic name, after the form.
    @Test func eachNounIsSaidInEnglishBesideItsArabicName() {
        let nouns: [(DerivedNounType, PromptPill)] = [
            (.ismFail, PromptPill("doer noun", arabic: "اسْم فَاعِل")),
            (.ismMaful, PromptPill("receiver noun", arabic: "اسْم مَفْعُول")),
            (.masdar, PromptPill("verbal noun", arabic: "مَصْدَر")),
        ]
        for (nounType, nounPill) in nouns {
            #expect(QuizDerivedRequestPrompt.pills(form: .ii, nounType: nounType)
                == [PromptPill("Form II", arabic: nil), nounPill], "\(nounType)")
        }
    }
}
