// How to answer the question, in a quiet centred line under the prompt card, with a vowelled and a bare word after it on a typed question.

import SarfQuiz
import SwiftUI

/// The hint, in `inkMuted` body text under the card. On a typed question the hint's
/// sentence is followed by a word with every ḥaraka and a tick, then the same letters
/// bare and a cross, in the verdict marks' colours.
///
///     Answer every row, then tap Check.
///     Put a ḥaraka on every letter: دَرَسَ ✓   درس ✗
///
/// Used by: the Quiz screen, until the question is answered, and on a parse card after it, with
/// the line that says how to see a mistake; QuizAskHintSectionTests.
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
            .fixedSize(horizontal: false, vertical: true)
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
        let vowelled = arabic(example.vowelled, ink: Midad.ink)
        let bare = arabic(example.bare, ink: Midad.inkFaint)
        return Text("\(hint) \(vowelled)\(Self.noBreakSpace)\(mark(.tick))\(Self.emSpace)\(bare)\(Self.noBreakSpace)\(mark(.cross))")
    }

    /// An Arabic word in the Arabic face, between isolate marks left in the line's own face:
    /// set in the Arabic face they measure wider than drawn, and the line is cut short with "…".
    ///
    /// Used by: `line`, for each word of the example.
    private func arabic(_ word: String, ink: Color) -> Text {
        let run = Text(word).font(RunningText.arabicRunFont(.arabicBody)).foregroundStyle(ink)
        return Text("\(Self.firstStrongIsolate)\(run)\(Self.popDirectionalIsolate)")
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

    private static let firstStrongIsolate = "\u{2068}"
    private static let popDirectionalIsolate = "\u{2069}"
    private static let noBreakSpace = "\u{00A0}"
    private static let emSpace = "\u{2003}"
}

/// The hint's place under the card: the hint while the question is asked, and once it is
/// checked, the line that takes its place or nothing. The place keeps its height, so the
/// answers under it don't move.
///
///     asked      Answer every row, then tap Check.
///     a miss     Tap a mistake to see why.
///
/// Used by: the Quiz screen, over the answers.
struct QuizHintPlace: View {
    let ask: QuizModel.Ask
    let isChecked: Bool
    /// The line once checked; nil leaves the place empty.
    let checkedLine: String?

    var body: some View {
        ZStack {
            QuizAskHintSection(hint: ask.hint, example: ask.hintExample)
                .opacity(isChecked ? 0 : 1)
                .accessibilityHidden(isChecked)
            if let checkedLine { QuizAskHintSection(hint: checkedLine, example: nil) }
        }
    }
}
