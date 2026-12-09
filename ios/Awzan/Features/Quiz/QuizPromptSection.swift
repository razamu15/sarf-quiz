// The card at the top of a question, drawn by the view for its prompt's kind.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: the section takes the prompt and the question's word spec, not the whole
// question: three of the five cards read their tiles or pills off the word spec, and
// nothing else on the question is drawn here.
// CHOICE: each kind's view holds its own content mapping, and the switch only picks the
// view, rather than one PromptCardContent(prompt:wordSpec:) holding all five mappings.
// CHOICE: the three cards that read the word spec are handed it whole and take out what
// they draw, rather than the switch unpacking its root letters, form and noun for them.

/// The card a question is about. The switch names every prompt kind, so a sixth kind
/// won't build until it has a card of its own.
///
///     word(تَنْصُرُ, to help)          QuizWordPrompt
///     spec(to appear)                 QuizSpecPrompt: tiles and pills from the word spec
///     meaning(they two (m) …)         QuizMeaningPrompt: tiles from the word spec
///     derivedRequest(اِسْتَمَدَّ, …)    QuizDerivedRequestPrompt: pills from the word spec
///     derivedWord(اِسْتِظْلَال, …)      QuizDerivedWordPrompt
///
/// Used by: the Quiz screen, which draws it above the ask and pins it once checked;
/// QuizPromptSectionTests.
struct QuizPromptSection: View {
    let prompt: Prompt
    /// The word the question is about.
    let wordSpec: WordSpec
    /// Full while the question is asked, compact once it is graded.
    let size: PromptCardSize
    /// The word on the doer's row, which the write-the-word card names its last fact with.
    let doerRowName: DoerRowName

    var body: some View {
        switch prompt {
        case .word(let text, let gloss):
            QuizWordPrompt(text: text, gloss: gloss, size: size)
        case .spec(let gloss):
            QuizSpecPrompt(gloss: gloss, wordSpec: wordSpec, size: size, doerRowName: doerRowName)
        case .meaning(let reading):
            QuizMeaningPrompt(reading: reading, wordSpec: wordSpec, size: size)
        case .derivedRequest(let verb, let gloss):
            QuizDerivedRequestPrompt(verb: verb, gloss: gloss, wordSpec: wordSpec, size: size)
        case .derivedWord(let text, let gloss):
            QuizDerivedWordPrompt(text: text, gloss: gloss, size: size)
        }
    }
}

#if DEBUG
/// The design's sample of each kind, one under the other.
///
/// Used by: the two previews below.
@MainActor private func everyKind(_ size: PromptCardSize) -> some View {
    VStack(spacing: Midad.space4) {
        QuizPromptSection(
            prompt: .word(text: "تَنْصُرُ", gloss: "to help"),
            wordSpec: QuizPromptPreview.wordSpec("نصر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3fs)),
            size: size, doerRowName: .pronoun)
        QuizPromptSection(
            prompt: .spec(gloss: "to appear"),
            wordSpec: QuizPromptPreview.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms)),
            size: size, doerRowName: .pronoun)
        QuizPromptSection(
            prompt: .meaning(reading: "they two (m) did not teach"),
            wordSpec: QuizPromptPreview.wordSpec(
                "علم", .ii, .chartCell(shape: ChartShape(tense: .mudari, voice: .malum, mood: .jazm)!, slot: .p3md)),
            size: size, doerRowName: .pronoun)
        QuizPromptSection(
            prompt: .derivedRequest(verb: "اِسْتَمَدَّ", gloss: "to seek help / draw from"),
            wordSpec: QuizPromptPreview.wordSpec("مدد", .x, .derivedNoun(type: .ismFail)),
            size: size, doerRowName: .pronoun)
        QuizPromptSection(
            prompt: .derivedWord(text: "اِسْتِظْلَال", gloss: "to seek shade"),
            wordSpec: QuizPromptPreview.wordSpec("ظلل", .x, .derivedNoun(type: .masdar)),
            size: size, doerRowName: .pronoun)
    }
}

#Preview("QuizPromptSection · every kind, Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { everyKind($0) }
}

#Preview("QuizPromptSection · every kind, Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { everyKind($0) }
        .preferredColorScheme(.dark)
}
#endif
