// The gallery's bench for the components the Tables screen uses.

import SwiftUI

/// The components wired together the way the Tables screen uses them, so the
/// page exercises real state.
///
/// Used by: DesignSystemGallery, as the `tables-components` bench.
struct TablesComponentsBench: View {
    @State private var bar = WordBarState.chosen(citation: "نَصَرَ يَنْصُرُ", gloss: "to help")
    @State private var form = "I"
    @State private var tense = "madi"
    @State private var voice = "malum"
    @State private var majhulTaps = 0

    /// The forms of كَتَبَ: I, II, III, IV, VI, VIII and X.
    private let forms: [(String, String)] = [
        ("I", "فَعَلَ"), ("II", "فَعَّلَ"), ("III", "فَاعَلَ"), ("IV", "أَفْعَلَ"),
        ("VI", "تَفَاعَلَ"), ("VIII", "اِفْتَعَلَ"), ("X", "اِسْتَفْعَلَ"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space6) {
            WordBar(state: $bar)

            RootTiles(["ن", "ص", "ر"], size: .medium, showsSlots: true)

            FlowLayout {
                ForEach(forms, id: \.0) { id, wazn in
                    Chip(ChipLabel(numeral: id, arabic: wazn), isSelected: form == id) { form = id }
                }
                Chip(ChipLabel(numeral: "IX", arabic: "اِفْعَلَّ"), isSelected: false, isEnabled: false) {}
            }

            SegmentedRow([
                Segment("madi", english: "Past", arabic: "مَاضٍ"),
                Segment("mudari", english: "Present", arabic: "مُضَارِع"),
                Segment("amr", english: "Command", arabic: "أَمْر"),
            ], selection: $tense)

            VStack(alignment: .leading, spacing: Midad.space1) {
                SegmentedRow([
                    Segment("malum", english: "Active", arabic: "مَعْرُوف"),
                    Segment("majhul", english: "Passive", arabic: "مَجْهُول",
                            disabledReason: Self.intransitiveReason, disabledLook: .struckThrough),
                ], selection: $voice, onDisabledTap: { _ in majhulTaps += 1 })
                ReasonNote(Self.intransitiveReason, pulses: majhulTaps)
            }

            // The line that mixes Arabic and English, where the order is most
            // likely to go wrong.
            Text(["Form \(form)", "مَاضٍ", "مَعْرُوف"].bidiJoined() + " · 14 ṣiyagh")
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)

            Button("View the table") {}.buttonStyle(.midadPrimary)

            ParadigmList(Self.sample)
        }
    }

    /// The Arabic word is isolated where it is put into the sentence.
    private static let intransitiveReason =
        "\("خَرَجَ".bidiIsolated) has no majhūl. It is intransitive."

    /// Six of the 14 rows for نصر, Form I, past, active.
    private static let sample: [ParadigmRow] = [
        .init(id: "3ms", english: "he", arabic: "هُوَ", word: "نَصَرَ"),
        .init(id: "3md", english: "they two (m)", arabic: "هُمَا", word: "نَصَرَا"),
        .init(id: "3mp", english: "they (m, 3+)", arabic: "هُمْ", word: "نَصَرُوا"),
        .init(id: "3fs", english: "she", arabic: "هِيَ", word: "نَصَرَتْ"),
        .init(id: "2mp", english: "you (m, 3+)", arabic: "أَنْتُمْ", word: "نَصَرْتُم"),
        .init(id: "1p", english: "we", arabic: "نَحْنُ", word: "نَصَرْنَا"),
    ]
}
