// The prompt card of a write-the-word question: the root, its gloss, and the word wanted as a list of facts.

import SarfCore
import SarfQuiz
import SwiftUI

/// The word to write, described: the root's tiles, the form's gloss, a label, and the
/// chart cell wanted as a list of facts in reading order. No Arabic word: it is the answer.
///
///     ظ ه ر   “to appear”
///     Write the word that is all of these
///     Form    I
///     Tense   present  مُضَارِع
///     Voice   maʿrūf   مَعْرُوف
///     Iʿrāb   marfūʿ   مَرْفُوع
///     Doer    he       هُوَ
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
    // for a derived request with no noun; a card with no facts would hide the mistake.

    /// The card's content: the root's letters, the gloss in quotation marks, the label,
    /// the facts.
    ///
    /// Used by: body, and QuizSpecPromptTests.
    static func content(gloss: String, wordSpec: WordSpec) -> PromptCardContent {
        guard case .chartCell(let shape, let slot) = wordSpec.position else {
            preconditionFailure("a write-the-word question is about a chart cell")
        }
        return .spec(
            radicals: wordSpec.rootLetters,
            gloss: gloss.quotedOnPromptCard,
            factsLabel: QuizCopy.specFactsLabel,
            facts: facts(form: wordSpec.form, shape: shape, slot: slot))
    }

    // CHOICE: the form's value is its numeral alone (I), as the parse card's form chip
    // has it, since the row is already named Form. The tense says the tense in English
    // beside its Arabic name; the voice, iʿrāb and doer show both halves of the
    // glossary's term, as the parse card's chips do (maʿrūf مَعْرُوف).

    /// The cell wanted, in reading order: form, tense, voice, iʿrāb, doer, each named as
    /// the parse card names its row. A fact that doesn't apply has no row, not an empty one.
    ///
    ///     present marfūʿ, he   Form I · Tense present مُضَارِع · Voice maʿrūf مَعْرُوف · Iʿrāb marfūʿ مَرْفُوع · Doer he هُوَ
    ///     past, he             Form I · Tense past مَاضٍ · Voice maʿrūf مَعْرُوف · Doer he هُوَ
    ///     command, you (m)     Form I · Tense command أَمْر · Doer you (m) أَنْتَ
    ///
    /// Used by: content(gloss:wordSpec:), and QuizSpecPromptTests.
    static func facts(form: VerbForm, shape: ChartShape, slot: PronounSlot) -> [PromptFact] {
        var facts = [
            PromptFact(ParseAxis.form.label, english: form.term.english, arabic: nil),
            PromptFact(ParseAxis.tense.label, english: shape.tense.translation, arabic: shape.tense.term.arabic),
        ]
        // CHOICE: the command has no passive, so its voice isn't asked. That is read off
        // its tense, as ChartShape doesn't say whether a chart's voice is a choice.
        if shape.tense != .amr {
            facts.append(PromptFact(ParseAxis.voice.label, english: shape.voice.term.english,
                                    arabic: shape.voice.term.arabic))
        }
        // Only the present has a mood.
        if let mood = shape.mood {
            facts.append(PromptFact(ParseAxis.mood.label, english: mood.term.english, arabic: mood.term.arabic))
        }
        facts.append(PromptFact(QuizCopy.specDoerLabel, english: slot.term.english, arabic: slot.term.arabic))
        return facts
    }
}

#if DEBUG
/// The design's sample, a past word, and a command, whose rows are fewer.
///
/// Used by: the two previews below.
@MainActor private func specSamples(_ size: PromptCardSize) -> some View {
    VStack(spacing: Midad.space4) {
        QuizSpecPrompt(
            gloss: "to appear",
            wordSpec: QuizPromptPreview.wordSpec("ظهر", .i, .chartCell(shape: .mudariMalumRaf, slot: .p3ms)),
            size: size)
        QuizSpecPrompt(
            gloss: "to write",
            wordSpec: QuizPromptPreview.wordSpec("كتب", .i, .chartCell(shape: .madiMalum, slot: .p3ms)),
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
