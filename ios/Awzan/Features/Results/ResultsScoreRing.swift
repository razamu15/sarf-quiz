// Results' score ring: the share of words right as a filled arc, with the fraction in its middle.

import SwiftUI

// CHOICE: the arc is `correct` over a `fill` track, as the design draws it; the bars
// under it stay in ink.
/// The words right as a ring that fills clockwise from the top, the fraction in its
/// middle. A nil share draws the track alone.
///
///     ◔  2 / 5
///
/// Used by: ResultsHeadSection, beside the title.
struct ResultsScoreRing: View {
    /// From 0 to 1; nil with nothing answered.
    let share: Double?
    /// `2 / 5`.
    let fraction: String
    /// `2 of 5 words right`, for VoiceOver.
    let spoken: String

    @ScaledMetric(relativeTo: .title3) private var diameter: CGFloat = 88
    @ScaledMetric(relativeTo: .title3) private var thickness: CGFloat = 9

    var body: some View {
        ZStack {
            Circle()
                .inset(by: thickness / 2)
                .stroke(Midad.fill, lineWidth: thickness)
            if let share {
                Circle()
                    .inset(by: thickness / 2)
                    .trim(from: 0, to: share)
                    .stroke(Midad.correct, lineWidth: thickness)
                    .rotationEffect(.degrees(-90))
            }
            Text(fraction)
                .typeStyle(.verdict)
                .monospacedDigit()
                .foregroundStyle(Midad.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, thickness + Midad.space1)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }
}

#Preview("ResultsScoreRing") {
    HStack(spacing: Midad.space4) {
        ResultsScoreRing(share: 0.4, fraction: "2 / 5", spoken: "2 of 5 words right")
        ResultsScoreRing(share: 1, fraction: "10 / 10", spoken: "10 of 10 words right")
        ResultsScoreRing(share: 0, fraction: "0 / 3", spoken: "0 of 3 words right")
    }
    .padding()
    .background(Midad.ground)
}
