// Results' head: the line saying where a quit quiz stopped, then the score ring beside the title, the setup and the streak.

import SwiftUI

/// The top of Results. A quiz quit before its last question first says where it
/// stopped, on a tinted line. Then the score ring, and beside it the title, the setup
/// that produced the score and the streak. At the accessibility text sizes the ring
/// sits over the words.
///
///     ┌ You stopped after 3 of 5. ┐
///     ◔ 1 / 3   Stopped
///               Custom setup · Break down the word
///               Added to your streak — one day.
///
/// Used by: the Results screen, at the top.
struct ResultsHeadSection: View {
    /// `Done` or `Stopped`.
    let title: String
    /// `Custom setup · Break down the word`.
    let setupLabel: String
    /// `You stopped after 3 of 5.`; nil for a quiz finished, or an endless one.
    let stoppedEarlyLine: String?
    /// `Added to your streak — five days.`; nil when there is no streak to tell.
    let streakLine: String?
    /// The ring's fill, fraction and spoken score.
    let scoreShare: Double?
    let scoreFraction: String
    let scoreSpoken: String

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let stoppedEarlyLine {
                Text(stoppedEarlyLine)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.selectLine)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, Midad.space2)
                    .padding(.horizontal, Midad.space3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Midad.selectSoft, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
            }
            ringAndWords
        }
    }

    /// The ring beside the title and the lines under it, or over them at the largest sizes.
    ///
    /// Used by: the body.
    private var ringAndWords: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Midad.space3))
            : AnyLayout(HStackLayout(alignment: .center, spacing: Midad.space4))
        return layout {
            ResultsScoreRing(share: scoreShare, fraction: scoreFraction, spoken: scoreSpoken)
            VStack(alignment: .leading, spacing: Midad.space1) {
                ScreenTitle(title, line: setupLabel.bidiIsolated)
                if let streakLine {
                    Text(streakLine)
                        // FUTURE FIX, hint type style: the design sets the line at 13/18
                        // regular, which no type token holds, so it borrows `caption`.
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
