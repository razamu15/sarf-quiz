// How to answer the question, in a quiet centred line under the prompt card, with a vowelled and a bare word after it on a typed question.

import SarfQuiz
import SwiftUI

/// The hint, in `inkMuted` body text under the card. On a typed question the hint's
/// sentence is followed by a word with every ḥaraka and a tick, then the same letters
/// bare and a cross, in the verdict marks' colours.
///
///     Pick an answer in every row, then tap Check.
///     Put a ḥaraka on every letter: دَرَسَ ✓   درس ✗
///
/// Used by: the Quiz screen, until the question is answered; QuizAskHintSectionTests.
struct QuizAskHintSection: View {
    let hint: String
    /// The two words after the sentence; nil draws the sentence alone.
    let example: VowellingExample?

    @ScaledMetric(relativeTo: .body) private var markSize: CGFloat = 14

    var body: some View {
        line
            .typeStyle(.body)
            .foregroundStyle(Midad.inkMuted)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .accessibilityLabel(spokenLine)
    }

    // CHOICE: the bare word is `inkFaint` and not struck through: the cross says it is
    // wrong, and a drawn line sits above Arabic letters rather than through them.
    /// The sentence, then the example in one line of text, so it wraps as one sentence
    /// at the large text sizes. Each Arabic word is isolated and keeps its mark beside it.
    ///
    /// Used by: the body.
    private var line: Text {
        guard let example else { return Text(hint) }
        let arabicFont = RunningText.arabicRunFont(.arabicBody)
        let vowelled = Text(example.vowelled.bidiIsolated).font(arabicFont).foregroundStyle(Midad.ink)
        let bare = Text(example.bare.bidiIsolated).font(arabicFont).foregroundStyle(Midad.inkFaint)
        return Text("\(hint) \(vowelled)\(Self.noBreakSpace)\(mark(.tick))\(Self.emSpace)\(bare)\(Self.noBreakSpace)\(mark(.cross))")
    }

    /// A verdict mark set in the line, at the line's own scaled size.
    ///
    /// Used by: `line`, for the tick and the cross.
    private func mark(_ verdictMark: VerdictMark) -> Text {
        Text(Image(systemName: verdictMark.symbolName))
            .font(.system(size: markSize, weight: .bold))
            .foregroundStyle(verdictMark.color)
    }

    /// What VoiceOver reads: the marks by their names, not their symbols'.
    ///
    /// Used by: the body.
    private var spokenLine: String {
        guard let example else { return hint }
        return "\(hint) \(example.vowelled), \(VerdictMark.tick.accessibilityName). "
            + "\(example.bare), \(VerdictMark.cross.accessibilityName)."
    }

    private static let noBreakSpace = "\u{00A0}"
    private static let emSpace = "\u{2003}"
}
