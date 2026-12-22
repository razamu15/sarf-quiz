// The centred line under a card's Start that leads somewhere: 1 of 7 tables covered · Add ›.

import SwiftUI

/// One quiet line at the foot of a card, with a chevron after it. The whole line is a button.
///
///     CardFootLink([.plain("Covering"), .strong("everything")]) { … }
///
/// It has no side padding of its own: the card that holds it has.
///
/// Used by: DrillCard and TopicsStartCard, under Start; the gallery's TopicsStartCardBench;
/// CardFootLinkTests.
public struct CardFootLink: View {
    private let parts: [CardFootLinkPart]
    private let open: () -> Void

    @ScaledMetric(relativeTo: .footnote) private var chevronSize: CGFloat = 11

    public init(_ parts: [CardFootLinkPart], open: @escaping () -> Void) {
        self.parts = parts
        self.open = open
    }

    public var body: some View {
        Button(action: open) {
            HStack(spacing: Midad.space1) {
                line
                    .typeStyle(.label)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                Image(systemName: "chevron.right")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .foregroundStyle(Midad.inkFaint)
                    .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: Midad.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityLabel(Self.spokenLine(parts))
    }

    /// The parts as one text, so a long line wraps as a sentence does.
    private var line: Text {
        parts.indices.reduce(Text(verbatim: "")) { text, index in
            index == parts.startIndex ? Self.text(of: parts[index]) : Text("\(text) \(Self.text(of: parts[index]))")
        }
    }

    private static func text(of part: CardFootLinkPart) -> Text {
        switch part {
        case .plain(let words):  Text(words.bidiIsolated).foregroundStyle(Midad.inkMuted)
        case .strong(let words): Text(words.bidiIsolated).foregroundStyle(Midad.ink)
        case .dot:               Text(verbatim: "·").foregroundStyle(Midad.inkMuted)
        case .action(let words): Text(words.bidiIsolated).foregroundStyle(Midad.selectLine)
        }
    }

    /// The line as a screen reader says it, a pause for the dot.
    ///
    ///     1 of 7 tables covered, Add
    ///
    /// Used by: body; CardFootLinkTests.
    nonisolated static func spokenLine(_ parts: [CardFootLinkPart]) -> String {
        parts.split(separator: .dot).map { half in
            half.compactMap { part in
                switch part {
                case .plain(let words), .strong(let words), .action(let words): words
                case .dot: nil
                }
            }.joined(separator: " ")
        }.joined(separator: ", ")
    }
}
