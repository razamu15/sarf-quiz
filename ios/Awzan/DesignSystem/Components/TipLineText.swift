// A tip's line as drawn: the rule with its Arabic isolated, then the example right to left, every line one height.

import SwiftUI

/// A tip's line: the rule in muted `body`, each Arabic run in it isolated and in the
/// Arabic face, then the example read as Arabic, its first word on the right. A particle
/// stays in front of its verb, and a line break never comes between them.
///
///     In Forms II, III and IV the prefix has a ḍamma in both voices. Look before the
///     last letter: kasra is maʿrūf, fatḥa is majhūl. يُكْتَبُ · يُكْتِبُ
///                                                      second     first
///
/// Every line is as tall as a line that holds Arabic, and sits in that height as one
/// with Arabic does, so the gaps between lines and between tips are even.
///
/// Used by: AnswerSheetDetails, for each tip on the sheet and History's question screen;
/// ResultsMissCard, for a miss's tip; TipLineTextTests.
struct TipLineText: View {
    private let line: TipLine

    // CHOICE: every line takes the line height of Arabic in running text, the tallest
    // line a tip has, so a line without Arabic is as tall as one with it.
    @ScaledMetric(relativeTo: .body) private var lineHeight: CGFloat = TypeStyle.arabicBody.lineHeight

    init(_ line: TipLine) {
        self.line = line
    }

    // CHOICE: `body` (15/22); the design's tip is 14/21, which no style holds.
    var body: some View {
        let text = Text(Self.attributed(line))
            // The line height below sets the gap between lines on its own.
            .lineSpacing(0)
            .typeStyle(.body)
            .foregroundStyle(Midad.inkMuted)
            .fixedSize(horizontal: false, vertical: true)
        if #available(iOS 26, *) {
            text
                .lineHeight(.exact(points: lineHeight))
                // English prose reads left to right on every line, even one that starts with Arabic.
                .writingDirection(strategy: .layoutBased)
        } else {
            // FUTURE FIX, tip lines before iOS 26: Text has no line height there, so every line
            // takes the Arabic face's own height through its strut, looser than the 36 points above.
            text
        }
    }

    /// The line as drawn: the rule as RunningText draws it, a space, then the example
    /// inside one right-to-left isolate (RLI … PDI). Its entries are joined by ` · `, a
    /// line may break only after a `·`, and the spaces inside an entry do not break.
    ///
    ///     ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"]   →   RLI يَكْتُبَانِ NBSP· لَنْ NBSPيَكْتُبَا PDI
    ///
    /// Used by: the body, and TipLineTextTests.
    static func attributed(_ line: TipLine) -> AttributedString {
        var whole = RunningText(line.rule, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink).attributed
        guard let arabicExample = line.arabicExample else { return strutted(whole) }
        // RunningText isolates each Arabic entry too; inside the RLI they still run right to left.
        let example = arabicExample
            .map { $0.replacingOccurrences(of: " ", with: noBreakSpace) }
            .joined(separator: noBreakSpace + "· ")
        whole += AttributedString(" " + rightToLeftIsolate)
        whole += RunningText(example, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink).attributed
        whole += AttributedString(popDirectionalIsolate)
        return strutted(whole)
    }

    /// The line with a strut at its start and after each space in its English: a character
    /// of no width in the Arabic face. A line sits in its line height by the tallest face on
    /// it, so with a strut on every line, a line without Arabic sits as one with Arabic does.
    ///
    ///     The ending ـتِ is أَنْتِ.   →   ⟨strut⟩The ⟨strut⟩ending ـتِ ⟨strut⟩is أَنْتِ.
    ///
    /// Used by: `attributed`, as its last step.
    private static func strutted(_ text: AttributedString) -> AttributedString {
        var strut = AttributedString(zeroWidthSpace)
        strut.font = RunningText.arabicRunFont(.arabicBody)
        var whole = strut
        for run in text.runs {
            // RunningText sets a font on its Arabic runs and nothing at all on the English.
            guard run[AttributeScopes.SwiftUIAttributes.FontAttribute.self] == nil else {
                whole += AttributedString(text[run.range])
                continue
            }
            for (index, words) in String(text[run.range].characters).components(separatedBy: " ").enumerated() {
                if index > 0 { whole += AttributedString(" ") + strut }
                whole += AttributedString(words)
            }
        }
        return whole
    }

    /// RLI and PDI: the marks that set the example right to left whatever is around it.
    private static let rightToLeftIsolate = "\u{2067}"
    private static let popDirectionalIsolate = "\u{2069}"
    /// A space with no width, which carries the strut's font.
    private static let zeroWidthSpace = "\u{200B}"
    /// A space a line does not break at.
    private static let noBreakSpace = "\u{00A0}"
}

// MARK: - Previews

@MainActor private func tipLineSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space4) {
        TipLineText(TipLine(rule: "The prefix يـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا.",
                            arabicExample: ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"]))
        TipLineText(TipLine(rule: "The prefix يـ is masculine, unless the word ends in ـْنَ for هُنَّ.",
                            arabicExample: ["يَكْتُبُونَ", "يَكْتُبْنَ"]))
        TipLineText(TipLine(rule: "A rule with no example.", arabicExample: nil))
    }
    .frame(width: 320)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("TipLineText", traits: .sizeThatFitsLayout) { tipLineSamples() }

#Preview("TipLineText · largest text", traits: .sizeThatFitsLayout) {
    tipLineSamples().environment(\.dynamicTypeSize, .accessibility5)
}
