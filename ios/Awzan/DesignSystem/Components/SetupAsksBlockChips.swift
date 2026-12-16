// The two chip rows of "This setup asks": filled chips with a tick for the kinds asked, outlined muted ones for the kinds not asked.

import SwiftUI

/// The chips of the block's two rows, wrapping onto more lines.
///
///     ✓ Form   ✓ Tense   ✓ Pronoun
///     Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
///
/// Used by: SetupAsksBlock.
enum SetupAsksBlockChips {
    /// A ticked pill per kind asked, by its full label.
    @MainActor static func asked(_ kinds: [String]) -> some View {
        FlowLayout(spacing: 6, lineSpacing: 6) {
            ForEach(kinds, id: \.self) { kind in
                Pill(kind, mark: .tick)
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
        block(rows: .asking(
            asked: ["Form", "Tense", "Pronoun"],
            notAsked: [.init(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       .init(label: "Voice", detail: "always maʿrūf")]))
    }

    @MainActor static var longSetup: some View {
        block(rows: .asking(
            asked: ["Gender", "Person", "Number"],
            notAsked: [.init(label: "Form", detail: "always I"),
                       .init(label: "Tense", detail: "always māḍī"),
                       .init(label: "Iʿrāb", detail: "iʿrāb needs the muḍāriʿ in more than one state"),
                       .init(label: "Voice", detail: "always maʿrūf")]))
    }

    @MainActor static var nothing: some View {
        block(rows: .cannotStart(
            why: "You can't start this quiz yet: no tense is selected. Open Which charts and tick at least one tense.",
            picks: [.init(label: "Question", pills: [PillLabel("Break down the word")]),
                    .init(label: "Verbs", pills: [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")]),
                    .init(label: "Charts", pills: [PillLabel("No tense ticked")])]))
    }

    @MainActor private static func block(rows: SetupAsksBlock.Rows) -> SetupAsksBlock {
        SetupAsksBlock(askedLabel: "Asked", notAskedLabel: "Not asked", rows: rows)
    }
}
