// The gallery's bench for the pieces every screen shares: answer states, pills,
// meters, the sign, hints, labels, the small buttons and the small segmented row.

import SwiftUI

/// Every shared piece in every state, packed to fit one screen so a screenshot shows
/// all of it.
///
/// Used by: DesignSystemGallery, as the `shared-pieces` bench.
struct SharedPiecesBench: View {
    @State private var length = "10"
    @State private var voice = "malum"

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            AnswerStateSwatch.table

            FlowLayout {
                Pill("Form I")
                Pill("present", arabic: "مُضَارِع")
                Pill("Tense", isTicked: true)
            }

            HStack(spacing: Midad.space3) {
                Meter(0.58, weight: .light)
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

            SectionLabel("Voice", note: "select all that apply")
            HStack(spacing: Midad.space4) {
                SectionLabel("Tense", mark: .tick)
                SectionLabel("Who the doer can be", mark: .cross)
            }

            HStack(spacing: Midad.space3) {
                Button("Edit") {}.buttonStyle(.midadSmall)
                Button("Edit") {}.buttonStyle(.midadSmall).disabled(true)
                Button("See the table") {}.buttonStyle(.midadLink)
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
                            disabledReason: Self.intransitiveReason),
                ], selection: $voice)
                Hint(Self.intransitiveReason)
            }
        }
    }

    /// The Arabic word is isolated where it is put into the sentence.
    private static let intransitiveReason =
        "\("خَرَجَ".bidiIsolated) is intransitive — it has no majhūl."
}
