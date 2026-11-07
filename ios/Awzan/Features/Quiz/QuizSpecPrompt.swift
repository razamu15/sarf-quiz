// The prompt card of a write-the-word question: the root, its gloss, and the word wanted as pills.

import SarfCore
import SarfQuiz
import SwiftUI

/// The word to write, described: the root's tiles, the form's gloss, and the chart
/// cell wanted as pills in reading order. No Arabic word: it is the answer.
///
///     ظ ه ر   “to appear”
///     Form I · present مُضَارِع · maʿrūf مَعْرُوف · marfūʿ مَرْفُوع · he هُوَ
///
/// Used by: QuizPromptSection, for a `spec` prompt.
struct QuizSpecPrompt: View {
    let gloss: String
    /// The word to write: the card describes its root, form and chart cell.
    let wordSpec: WordSpec
    let size: PromptCardSize

    var body: some View {
        PromptCard(Self.content(gloss: gloss, wordSpec: wordSpec), size: size)
    }

    // CHOICE: a word spec that is not a chart cell stops the app, as Question.ask does
    // for a derived request with no noun; a card with no pills would hide the mistake.

    /// The card's content: the root's letters, the gloss in quotation marks, the pills.
    ///
    /// Used by: body, and QuizSpecPromptTests.
    static func content(gloss: String, wordSpec: WordSpec) -> PromptCardContent {
        guard case .chartCell(let shape, let slot) = wordSpec.position else {
            preconditionFailure("a write-the-word question is about a chart cell")
        }
        return .spec(
            radicals: wordSpec.rootLetters,
            gloss: gloss.quotedOnPromptCard,
            pills: pills(form: wordSpec.form, shape: shape, slot: slot))
    }

    // CHOICE: the tense pill says the tense in English beside its Arabic name; the
    // voice, iʿrāb and pronoun pills show both halves of the glossary's term, as the
    // parse card's chips do (maʿrūf مَعْرُوف).

    /// The cell wanted, in reading order: form, tense, voice, iʿrāb, pronoun. A pill
    /// that doesn't apply is left out, not shown empty.
    ///
    ///     present marfūʿ, he   Form I · present مُضَارِع · maʿrūf مَعْرُوف · marfūʿ مَرْفُوع · he هُوَ
    ///     command, you (m)     Form I · command أَمْر · you (m) أَنْتَ
    ///
    /// Used by: content(gloss:wordSpec:), and QuizSpecPromptTests.
    static func pills(form: VerbForm, shape: ChartShape, slot: PronounSlot) -> [PromptPill] {
        var pills = [
            PromptPill(form.name, arabic: nil),
            PromptPill(shape.tense.translation, arabic: shape.tense.term.arabic),
        ]
        // CHOICE: the command has no passive, so its voice isn't asked. That is read off
        // its tense, as ChartShape doesn't say whether a chart's voice is a choice.
        if shape.tense != .amr {
            pills.append(PromptPill(shape.voice.term.english, arabic: shape.voice.term.arabic))
        }
        // Only the present has a mood.
        if let mood = shape.mood {
            pills.append(PromptPill(mood.term.english, arabic: mood.term.arabic))
        }
        pills.append(PromptPill(slot.term.english, arabic: slot.term.arabic))
        return pills
    }
}

#if DEBUG
/// The design's sample, and a command, whose pills are fewer.
///
/// Used by: the two previews below.
@MainActor private func specSamples(_ size: PromptCardSize) -> some View {
    VStack(spacing: Midad.space4) {
        QuizSpecPrompt(
            gloss: "to appear",
            wordSpec: QuizPromptPreview.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms)),
            size: size)
        QuizSpecPrompt(
            gloss: "to help",
            wordSpec: QuizPromptPreview.wordSpec(
                "نصر", .i, .chartCell(shape: ChartShape(tense: .amr, voice: .malum, mood: nil)!, slot: .p2ms)),
            size: size)
    }
}

#Preview("QuizSpecPrompt · Paper", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { specSamples($0) }
}

#Preview("QuizSpecPrompt · Night", traits: .sizeThatFitsLayout) {
    QuizPromptPreview { specSamples($0) }
        .preferredColorScheme(.dark)
}
#endif
