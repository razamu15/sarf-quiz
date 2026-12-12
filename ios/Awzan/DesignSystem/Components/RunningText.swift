// An English sentence with Arabic words inside it, each Arabic run isolated and set in the Arabic face.

import SwiftUI

/// One stretch of a running sentence: Arabic, or not.
///
/// CHOICE: it lives beside RunningText, which builds it, as SignRun lives beside SignText.
///
/// Used by: RunningText, which builds and draws them, and RunningTextTests.
public struct RunningTextRun: Equatable, Sendable {
    public let text: String
    public let isArabic: Bool
}

/// A sentence of English prose with Arabic runs in it. Each Arabic run is isolated, so
/// two Arabic phrases with English between them keep the order they were written in,
/// and is set in the Arabic face at its own size, about 1.35 times the English.
///
///     RunningText("تَنْصُرُ is فِعْل مُضَارِع, Form I, from نَصَرَ يَنْصُرُ.",
///                 style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink)
///
/// The English takes the foreground style around it; the Arabic takes `arabicInk`.
///
/// CHOICE: one view for every English sentence with Arabic in it, so the sheet, the
/// diff's note and the peek's heading isolate their runs the same way.
///
/// Used by: AnswerSheetDetails, for the word's source and the notes; AnswerDiff,
/// for its note; FullTablePeek, for its citation and chart label; FullTablePeekNote;
/// TipLineText, for a tip's rule and example; SaidSentence, for an Arabic answer; the gallery's
/// QuizComponentsBench, for its captions.
public struct RunningText: View {
    private let text: String
    private let style: TypeStyle
    private let arabicStyle: TypeStyle
    private let arabicInk: Color

    /// - Parameters:
    ///   - style: the style of the English, and of the line.
    ///   - arabicStyle: an Arabic style, whose size and Dynamic Type ramp the Arabic runs take.
    ///   - arabicInk: the colour of the Arabic runs.
    public init(_ text: String, style: TypeStyle, arabicStyle: TypeStyle, arabicInk: Color) {
        precondition(arabicStyle.face == .arabic, "RunningText sets its Arabic in an Arabic style; \(arabicStyle) is not one")
        self.text = text
        self.style = style
        self.arabicStyle = arabicStyle
        self.arabicInk = arabicInk
    }

    public var body: some View {
        Text(attributed)
            .typeStyle(style)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The text as drawn: each Arabic run wrapped in an isolate (FSI … PDI), in the
    /// Arabic face and `arabicInk`; the English left to the style around it.
    ///
    /// The two isolate marks stay in the English face. Set in the Arabic face they
    /// are measured wider than they are drawn, and a last line that only just fits is
    /// cut short with "…" (… It follows فَتَحَ يَفْتَحُ — fatḥa / fatḥ…).
    ///
    /// Used by: the body; SaidSentence, which sets an Arabic answer in a
    /// sentence of its own; TipLineText, which sets a tip's rule and example in one
    /// line; and RunningTextTests.
    var attributed: AttributedString {
        var whole = AttributedString()
        for run in Self.runs(of: text) {
            guard run.isArabic else {
                whole += AttributedString(run.text)
                continue
            }
            var piece = AttributedString(run.text)
            piece.font = Self.arabicRunFont(arabicStyle)
            piece.foregroundColor = arabicInk
            whole += AttributedString(Self.firstStrongIsolate) + piece + AttributedString(Self.popDirectionalIsolate)
        }
        return whole
    }

    // FUTURE FIX, TypeStyle font for a run: TypeStyle keeps its font private, so the
    // face is named here, as RootTiles names it. A run's font belongs in TypeStyle.
    /// The font of an Arabic run: the Arabic face at the Arabic style's size, scaling with
    /// its Dynamic Type ramp.
    ///
    /// Used by: `attributed`, for each Arabic run; TipLineText, for its first line's strut.
    static func arabicRunFont(_ arabicStyle: TypeStyle) -> Font {
        .custom("ScheherazadeNew-Regular", size: arabicStyle.size, relativeTo: arabicStyle.ramp)
    }

    /// FSI and PDI, the two marks `bidiIsolated` wraps a string in.
    private static let firstStrongIsolate = "\u{2068}"
    private static let popDirectionalIsolate = "\u{2069}"

    /// The text cut into Arabic and not-Arabic runs. The spaces between two Arabic words
    /// stay inside the run, so فِعْل مُضَارِع is one run, not two.
    ///
    /// The Arabic blocks are the design's own: Arabic, its supplement, extended-A, and
    /// both presentation-form blocks.
    ///
    /// Used by: the body, and RunningTextTests.
    nonisolated static func runs(of text: String) -> [RunningTextRun] {
        // Letters, then any number of (spaces, letters). Matched scalar by scalar, so a
        // letter and its ḥaraka both count as Arabic.
        let arabicRun = #/
            [\u{0600}-\u{06FF}\u{0750}-\u{077F}\u{08A0}-\u{08FF}\u{FB50}-\u{FDFF}\u{FE70}-\u{FEFF}]+
            (?: \s+ [\u{0600}-\u{06FF}\u{0750}-\u{077F}\u{08A0}-\u{08FF}\u{FB50}-\u{FDFF}\u{FE70}-\u{FEFF}]+ )*
            /#.matchingSemantics(.unicodeScalar)

        var runs: [RunningTextRun] = []
        var rest = text.startIndex
        for match in text.matches(of: arabicRun) {
            if rest < match.range.lowerBound {
                runs.append(RunningTextRun(text: String(text[rest..<match.range.lowerBound]), isArabic: false))
            }
            runs.append(RunningTextRun(text: String(text[match.range]), isArabic: true))
            rest = match.range.upperBound
        }
        if rest < text.endIndex {
            runs.append(RunningTextRun(text: String(text[rest...]), isArabic: false))
        }
        return runs
    }
}

// MARK: - Previews

@MainActor private func runningSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space4) {
        // Starts with Arabic, and has four Arabic runs with English between them.
        RunningText(
            "تَنْصُرُ is فِعْل مُضَارِع مَعْلُوم مَرْفُوع, Form I, from نَصَرَ يَنْصُرُ — and it serves هِيَ and أَنْتَ alike.",
            style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink
        )
        .foregroundStyle(Midad.ink)
        // A tip: muted English, ink Arabic.
        RunningText(
            "The تـ prefix serves both هِيَ and أَنْتَ — only context separates them.",
            style: .body, arabicStyle: .arabicBody, arabicInk: Midad.ink
        )
        .foregroundStyle(Midad.inkMuted)
        // No Arabic at all.
        RunningText("It diverges at letter 4.", style: .caption, arabicStyle: .arabicLabel, arabicInk: Midad.sign)
            .foregroundStyle(Midad.inkMuted)
    }
    .frame(width: 340)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("RunningText · English with Arabic runs", traits: .sizeThatFitsLayout) { runningSamples() }

#Preview("RunningText · Night", traits: .sizeThatFitsLayout) {
    runningSamples().preferredColorScheme(.dark)
}

#Preview("RunningText · largest text", traits: .sizeThatFitsLayout) {
    runningSamples().environment(\.dynamicTypeSize, .accessibility5)
}
