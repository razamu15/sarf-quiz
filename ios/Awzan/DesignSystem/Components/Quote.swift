// A short quotation set as type alone: the Arabic, its translation, and where it comes from.

import SwiftUI

/// A quotation on the page with no box around it: the Arabic, centred, then the
/// English in the serif italic between quotation marks, then its source.
///
///     Quote(arabic: "وَقُل رَّبِّ زِدْنِي عِلْمًا",
///           translation: "And say: My Lord, increase me in knowledge.",
///           sourceKind: "Qurʾān", source: "Sūrat Ṭāhā 20:114")
///
/// Used by: HomeQuoteSection (Home's quotation), the gallery's PracticeHomeBench,
/// and QuoteTests.
public struct Quote: View {
    private let arabic: String
    private let translation: String
    private let sourceKind: String
    private let source: String

    /// - Parameters:
    ///   - arabic: the words quoted: `وَقُل رَّبِّ زِدْنِي عِلْمًا`.
    ///   - translation: the English, without quotation marks; the quote adds them.
    ///   - sourceKind: what kind of source it is, printed first: `Qurʾān`, `Ḥadīth`.
    ///   - source: where in it: `Sūrat Ṭāhā 20:114`.
    // CHOICE: `sourceKind` and `source`, as the quotes' file names them (`kind`, `source`).
    public init(arabic: String, translation: String, sourceKind: String, source: String) {
        self.arabic = arabic
        self.translation = translation
        self.sourceKind = sourceKind
        self.source = source
    }

    public var body: some View {
        VStack(spacing: Midad.space2) {
            // Alone in its line, so it is not isolated; it reads right to left.
            Text(arabic)
                // CHOICE: `arabicBody` (21/36), whose token names the quote; the
                // design sets the quote at 26/48, which no style holds.
                .typeStyle(.arabicBody)
                .foregroundStyle(Midad.ink)
                .environment(\.layoutDirection, .rightToLeft)
            VStack(spacing: 6) {
                Text(Self.quotation(translation).bidiIsolated)
                    // CHOICE: `reading` (19/26), whose token names the quote's
                    // translation; the design sets it at 17/24, which is `gloss`.
                    .typeStyle(.reading)
                    .foregroundStyle(Midad.inkMuted)
                // CHOICE: the kind is told apart by ink and weight, as the design has it,
                // and joined to the source by a middle dot.
                Text("\(Text(sourceKind.bidiIsolated).fontWeight(.bold).foregroundStyle(Midad.ink)) · \(source.bidiIsolated)")
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .multilineTextAlignment(.center)
        .padding(.vertical, Midad.space4)
        .padding(.horizontal, Midad.space2)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    /// The translation between curly quotation marks: `“And say: …”`.
    ///
    /// CHOICE: the quote adds the marks, so the quotes' file holds bare text, as it
    /// does today.
    ///
    /// Used by: Quote's body; QuoteTests.
    nonisolated static func quotation(_ translation: String) -> String {
        "\u{201C}\(translation)\u{201D}"
    }
}

// MARK: - Previews

#Preview("Quote · Qurʾān", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quote.frame(width: 360).background(Midad.ground)
}

#Preview("Quote · a long one", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.longQuote.frame(width: 360).background(Midad.ground)
}

#Preview("Quote · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quote.frame(width: 360).background(Midad.ground).preferredColorScheme(.dark)
}

#Preview("Quote · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.quote.frame(width: 360).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
