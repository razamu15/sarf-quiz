// The gallery's bench for the pieces every screen shares: answer states, pills,
// meters, the sign, hints, labels, the small buttons and the small segmented row.

import SwiftUI

/// Every shared piece in every state, packed to fit one screen so a screenshot shows
/// all of it.
///
/// CHOICE: its id is `shared-pieces` and its title "Shared components", after what
/// it holds; SharedPiecesBenchTests pins the id, which the screenshot script takes.
///
/// Used by: DesignSystemGallery, as the `shared-pieces` bench.
struct SharedPiecesBench: View {
    @State private var length = "10"
    @State private var voice = "malum"

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            AnswerStateSwatch.table

            // English only, with Arabic, ticked, and ticked with Arabic.
            FlowLayout {
                Pill("Form I")
                Pill("he", arabic: "هُوَ")
                Pill("Tense", isTicked: true)
                Pill("past", arabic: "مَاضٍ", isTicked: true)
            }

            // Light at 58% and empty; heavy full and at a quarter.
            HStack(spacing: Midad.space3) {
                Meter(0.58, weight: .light)
                Meter(0, weight: .light)
                Meter(1, weight: .heavy)
                Meter(0.25, weight: .heavy)
            }

            // Particle, typed-answer diff, and nothing marked before the answer.
            HStack(spacing: Midad.space4) {
                SignText("لَمْ يُعَلِّمَا", marking: [0, 1], style: .arabicTitle)
                SignText("يَظْهَرُ", marking: [3], style: .arabicTitle, signStyle: .lettersOnTint)
                SignText("تَنْصُرُ", marking: [], style: .arabicTitle)
            }
            .foregroundStyle(Midad.ink)
            .environment(\.layoutDirection, .rightToLeft)

            // A note, a tick, and a note with a cross.
            HStack(spacing: Midad.space4) {
                SectionLabel("Voice", note: "select all that apply")
                SectionLabel("Tense", mark: .tick)
            }
            SectionLabel("Who the doer can be", note: "select all that apply", mark: .cross)

            // Each enabled, then disabled.
            HStack(spacing: Midad.space3) {
                Button("Edit") {}.buttonStyle(.midadSmall)
                Button("Edit") {}.buttonStyle(.midadSmall).disabled(true)
                Button("See the table") {}.buttonStyle(.midadLink)
                Button("See the table") {}.buttonStyle(.midadLink).disabled(true)
            }

            HStack {
                SectionLabel("How many").fixedSize()
                Spacer()
                SegmentedRow([
                    Segment("5", english: "5"),
                    Segment("10", english: "10"),
                    Segment("20", english: "20"),
                    Segment("endless", english: "∞"),
                ], selection: $length, size: .small)
            }

            VStack(alignment: .leading, spacing: Midad.space1) {
                SegmentedRow([
                    Segment("malum", english: "Active", arabic: "مَعْرُوف"),
                    Segment("majhul", english: "Passive", arabic: "مَجْهُول",
                            disabledReason: Self.intransitiveReason, disabledLook: .struckThrough),
                ], selection: $voice)
                ReasonNote(Self.intransitiveReason, pulses: 0)
                Hint("The amr has neither voice nor iʿrāb.")
            }
        }
    }

    /// The Arabic word is isolated where it is put into the sentence.
    private static let intransitiveReason =
        "\("خَرَجَ".bidiIsolated) has no majhūl. It is intransitive."
}
