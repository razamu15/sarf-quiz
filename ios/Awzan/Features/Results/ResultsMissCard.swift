// One miss card: the word and its reading, what was said beside what was right, the tip, and a way into the table.

import SwiftUI

/// One wrong answer as a card: the word, large, at left, and its reading at
/// right; what you said beside what it is, a line per row missed on a parse
/// card, or the word as you wrote it, the letter that differs marked in it and in
/// the right word; the tip that says why; and *See the table* when the word sits
/// in a chart.
///
///     شَرِبَتْ                                   “she drank”
///     You said command (amr) — it is past (māḍī).
///     A māḍī never takes a prefix; it carries its pronoun behind it.
///     See the table
///
/// Used by: ResultsMissesSection, for each miss.
struct ResultsMissCard: View {
    let miss: ResultsModel.Miss
    /// What *See the table* does with the miss's chart: open the peek.
    let seeTheTable: (QuizModel.FullTableChart) -> Void

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
        VStack(alignment: .leading, spacing: Midad.space2) {
            wordAndReading
            said
            // CHOICE: the tip is a muted line of its own under the sentences.
            if let tipLine = miss.tipLine {
                RunningText(tipLine, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
                    .foregroundStyle(Midad.inkMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let chart = miss.chart {
                Button(ResultsCopy.seeTheTable) { seeTheTable(chart) }
                    .buttonStyle(.midadLink)
            }
        }
        .padding(.vertical, Midad.space3)
        .padding(.horizontal, Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        .overlay(shape.strokeBorder(Midad.line, lineWidth: 1))
    }

    /// The word at left and its reading at right, whichever way the page reads.
    ///
    /// Used by: the body, at the top.
    private var wordAndReading: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            word
                .foregroundStyle(Midad.ink)
                .fixedSize()
            Spacer(minLength: 0)
            if let readingLine = miss.readingLine {
                Text(readingLine.bidiIsolated)
                    .typeStyle(.gloss)
                    .foregroundStyle(Midad.inkMuted)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The word, large. A typed miss marks the letter where what was written first
    /// differs, as the quiz's diff marks it on the right word's line.
    ///
    ///     يَنْصُرُ, يَنْصُ typed   →   رُ marked
    ///
    /// Used by: wordAndReading.
    @ViewBuilder
    private var word: some View {
        switch miss.whatWasSaid {
        case .typed(_, let divergeAt):
            SignText(miss.word, marking: [divergeAt], style: .arabicTitle, signStyle: .lettersOnTint)
        case .choice, .parse:
            Text(miss.word.bidiIsolated)
                .typeStyle(.arabicTitle)
        }
    }

    // CHOICE: a typed miss says "You wrote" and the word, marked as the quiz's diff
    // marks it; the tip under it says why, with no sentence of the card's own.
    /// What was said: the typed word with its differing letter marked, as the
    /// quiz marked it; otherwise the miss's sentences.
    ///
    /// Used by: the body, under the word.
    @ViewBuilder
    private var said: some View {
        switch miss.whatWasSaid {
        case .typed(let text, let divergeAt):
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(ResultsCopy.youWrote)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                // A word typed shorter than the differing letter shows no mark here; the
                // right word above marks it.
                SignText(text, marking: [divergeAt], style: .arabicBody, signStyle: .lettersOnTint)
                    .foregroundStyle(Midad.ink)
            }
            .environment(\.layoutDirection, .leftToRight)
            .accessibilityElement(children: .combine)
        case .choice, .parse:
            ForEach(Array(miss.saidSentences.enumerated()), id: \.offset) { _, phrases in
                ResultsMissSentence(phrases: phrases)
            }
        }
    }
}
