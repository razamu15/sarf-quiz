// A tip's line as drawn: the rule with its Arabic isolated, then the example right to left, every line one height.

import SwiftUI

/// A tip's line: the rule in muted `body`, each Arabic run in it isolated and in the
/// Arabic face, then the example read as Arabic, its first word on the right. A particle
/// stays in front of its verb, and a line break never comes between them. An example
/// that doesn't fit beside the rule starts a line of its own, whole.
///
///     In Forms II, III and IV even the maʿrūf has a ḍamma on the prefix, so only the ع
///     kalima can tell them apart. A kasra is maʿrūf, a fatḥa is majhūl. يُقَطَّعُ · يُقَطِّعُ
///                                                                         second     first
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

    var body: some View {
        if line.arabicExample == nil {
            paragraph(Self.attributed(line, keepsExampleWhole: false))
        } else {
            ViewThatFits(in: .horizontal) {
                VStack(alignment: .leading, spacing: 0) {
                    paragraph(Self.attributed(line, keepsExampleWhole: true))
                        .frame(idealWidth: 0, maxWidth: .infinity, alignment: .leading)
                    // The example alone, unseen: this way of drawing the tip is taken only
                    // where the whole example fits on one line.
                    Text(Self.example(of: line, kept: true))
                        .typeStyle(.body)
                        .fixedSize()
                        .frame(height: 0)
                        .hidden()
                }
                paragraph(Self.attributed(line, keepsExampleWhole: false))
            }
        }
    }

    // CHOICE: `body` (15/22); the design's tip is 14/21, which no style holds.
    /// The tip's text as one paragraph.
    ///
    /// Used by: the body.
    @ViewBuilder private func paragraph(_ attributed: AttributedString) -> some View {
        let text = Text(attributed)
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

    /// The line as drawn: the rule as RunningText draws it, a space, then the example.
    /// With `keepsExampleWhole` a line never breaks inside the example; without it, it
    /// may break after a `·`.
    ///
    /// Used by: the body, and TipLineTextTests.
    static func attributed(_ line: TipLine, keepsExampleWhole: Bool) -> AttributedString {
        let rule = RunningText(line.rule, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink).attributed
        if line.arabicExample == nil { return strutted(rule) }
        return strutted(rule + AttributedString(" ") + example(of: line, kept: keepsExampleWhole))
    }

    /// The example inside one right-to-left isolate (RLI … PDI), empty when the tip has
    /// none. Its entries are joined by ` · ` and the spaces inside an entry do not break;
    /// `kept`, the one after a `·` doesn't either.
    ///
    ///     ["يَكْتُبَانِ", "لَنْ يَكْتُبَا"]   →   RLI يَكْتُبَانِ NBSP· لَنْ NBSPيَكْتُبَا PDI
    ///
    /// Used by: attributed(_:keepsExampleWhole:); the body, to measure it.
    private static func example(of line: TipLine, kept: Bool) -> AttributedString {
        guard let arabicExample = line.arabicExample else { return AttributedString() }
        let entries = arabicExample
            .map { $0.replacingOccurrences(of: " ", with: noBreakSpace) }
            .joined(separator: noBreakSpace + "·" + (kept ? noBreakSpace : " "))
        // RunningText isolates each Arabic entry too; inside the RLI they still run right to left.
        return AttributedString(rightToLeftIsolate)
            + RunningText(entries, style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink).attributed
            + AttributedString(popDirectionalIsolate)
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
        TipLineText(TipLine(rule: "The prefix يـ with ـَانِ is هُمَا. Once the nūn drops it's just ـَا.",
                            arabicExample: ["يَنْصُرَانِ", "لَنْ يَنْصُرَا"]))
        TipLineText(TipLine(rule: "The prefix يـ is masculine. The only feminine one is هُنَّ, and that has ـنَ "
                              + "added at the end.",
                            arabicExample: ["يَنْصُرُونَ", "يَنْصُرْنَ"]))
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
