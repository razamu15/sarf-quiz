// The small muted label above a group of controls ("Form", "Tense", "Voice").
//
// Used by: Tables' pickers, More's sections, the parse card's rows, Practice's setup
// bar, Home's stat strip and Results' sections.

import SwiftUI

/// A group's label, with an optional faint note after it and an optional ✓ or ✕ at
/// the far end.
///
///     SectionLabel("Voice", note: "select all that apply")
///     SectionLabel("Who the doer can be", mark: .cross)   // a parse row with a miss
///
/// Used by: Tables' pickers and form chips; More's sections, its debug page and its
/// licences page; AxisGroup, for a parse row's label; SetupBar and StatStrip, for
/// their headings; Results' misses, By question and vocabulary; the gallery's
/// SharedPiecesBench; and SectionLabelTests.
public struct SectionLabel: View {
    private let text: String
    private let note: String?
    private let mark: VerdictMark?

    @ScaledMetric(relativeTo: .footnote) private var markSize: CGFloat = 13

    /// - Parameters:
    ///   - note: a faint aside after the label, such as how to answer the row.
    ///   - mark: the row's verdict once graded, so a miss is found without
    ///     reading every chip.
    public init(_ text: String, note: String? = nil, mark: VerdictMark? = nil) {
        self.text = text
        self.note = note
        self.mark = mark
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(text.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                if let note {
                    Text(note.bidiIsolated)
                        // CHOICE: `caption`, the nearest style; the design sets the
                        // note at 13pt medium, which no type style holds.
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkFaint)
                }
            }
            Spacer(minLength: 0)
            if let mark {
                mark.image(size: markSize)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Previews

@MainActor private func labelSamples() -> some View {
    VStack(spacing: Midad.space3) {
        SectionLabel("Form")
        SectionLabel("Voice", note: "select all that apply")
        SectionLabel("Tense", mark: .tick)
        SectionLabel("Who the doer can be", mark: .cross)
        SectionLabel("Iʿrāb", note: "select all that apply", mark: .tick)
    }
    .frame(width: 320)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("SectionLabel · every look", traits: .sizeThatFitsLayout) { labelSamples() }

#Preview("SectionLabel · Night", traits: .sizeThatFitsLayout) {
    labelSamples().preferredColorScheme(.dark)
}

#Preview("SectionLabel · largest text", traits: .sizeThatFitsLayout) {
    labelSamples().environment(\.dynamicTypeSize, .accessibility5)
}
