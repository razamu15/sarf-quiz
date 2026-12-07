// The two chip rows of "This setup asks": filled chips with a tick for the kinds asked, outlined muted ones for the kinds not asked.

import SwiftUI

/// The chips of the block's two rows, wrapping onto more lines.
///
///     ✓ Form   ✓ Tense   ✓ Who the doer can be
///     Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
/// Used by: SetupAsksBlock.
enum SetupAsksBlockChips {
    /// A ticked pill per kind asked, by its full label.
    @MainActor static func asked(_ kinds: [String]) -> some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(kinds, id: \.self) { kind in
                Pill(kind, isTicked: true)
            }
        }
    }

    /// An outlined chip per kind not asked: its label muted, then what it always is.
    @MainActor static func notAsked(_ chips: [SetupAsksBlock.NotAskedChip]) -> some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(chips, id: \.self) { chip in
                Text("\(Text(chip.label).foregroundStyle(Midad.inkMuted)) · \(Text(chip.detail).foregroundStyle(Midad.ink))")
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                    // A pill's sides and height, so the two rows' chips line up.
                    .padding(.horizontal, 10)
                    .padding(.vertical, Midad.space1)
                    .frame(minHeight: 30)
                    .overlay { Capsule().strokeBorder(Midad.line, lineWidth: 1) }
            }
        }
    }
}

/// Made-up setups for the block's previews.
///
/// Used by: SetupAsksBlock's previews.
enum SetupAsksBlockSamples {
    @MainActor static var firstOpen: some View {
        block(figure: "≈ 1,400", unit: "words", rows: .asking(
            asked: ["Form", "Tense", "Who the doer can be"],
            notAsked: [.init(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       .init(label: "Voice", detail: "always maʿrūf")]))
    }

    @MainActor static var longSetup: some View {
        block(figure: "≈ 180", unit: "words", rows: .asking(
            asked: ["Gender", "Person", "Number"],
            notAsked: [.init(label: "Form", detail: "always I"),
                       .init(label: "Tense", detail: "always māḍī"),
                       .init(label: "Iʿrāb", detail: "iʿrāb needs the muḍāriʿ in more than one state"),
                       .init(label: "Voice", detail: "always maʿrūf")]))
    }

    @MainActor static var nothing: some View {
        block(figure: "Nothing", unit: "in scope", rows: .nothing)
    }

    @MainActor private static func block(figure: String, unit: String,
                                         rows: SetupAsksBlock.Rows) -> SetupAsksBlock {
        SetupAsksBlock(heading: "This setup asks", countFigure: figure, countUnit: unit, askedLabel: "Asked", notAskedLabel: "Not asked",
                       rows: rows, spokenSummary: "This setup asks")
    }
}
