// A thin bar that fills from 0 to 1: an accuracy beside its number.

import SwiftUI

/// How heavy a meter is drawn: its height and the colour of its filled part.
///
/// CHOICE: it lives beside Meter, the one view that reads it, as RootTileSize
/// lives beside RootTiles.
///
/// Used by: Meter, and MeterWeightTests.
public enum MeterWeight: CaseIterable, Sendable {
    /// 4pt in `inkMuted`: under a title, such as Home's weakest question.
    case light
    /// 8pt in `ink`: a row of its own, such as a Results row per question.
    case heavy

    var height: CGFloat {
        switch self {
        case .light: 4
        case .heavy: 8
        }
    }

    var ink: Color {
        switch self {
        case .light: Midad.inkMuted
        case .heavy: Midad.ink
        }
    }
}

/// A track in `fill`, filled from the leading edge by `fraction`. Never `sign` or
/// `wrong`: a low score is information, not a rebuke.
///
/// Used by: StatStrip, for the weakest question's accuracy; ResultsByQuestionSection,
/// one per row; and the gallery's SharedPiecesBench.
public struct Meter: View {
    private let fraction: Double
    private let weight: MeterWeight

    /// - Parameter fraction: from 0 to 1. Anything else stops the app: a share
    ///   outside it is a bug in whatever counted it.
    public init(_ fraction: Double, weight: MeterWeight) {
        precondition((0...1).contains(fraction), "A meter's fraction is 0 to 1, not \(fraction)")
        self.fraction = fraction
        self.weight = weight
    }

    public var body: some View {
        Capsule()
            .fill(Midad.fill)
            .frame(height: weight.height)
            .frame(maxWidth: .infinity)
            .overlay(alignment: .leading) {
                GeometryReader { track in
                    Capsule()
                        .fill(weight.ink)
                        .frame(width: track.size.width * fraction)
                }
            }
            // CHOICE: hidden from VoiceOver, because the number beside a meter says the
            // same thing.
            .accessibilityHidden(true)
    }
}

// MARK: - Previews

@MainActor private func meterSamples() -> some View {
    VStack(spacing: Midad.space4) {
        Meter(0.58, weight: .light)
        Meter(0, weight: .light)
        Meter(1, weight: .heavy)
        Meter(0.25, weight: .heavy)
        Meter(0, weight: .heavy)
    }
    .frame(width: 280)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Meter · both weights", traits: .sizeThatFitsLayout) { meterSamples() }

#Preview("Meter · Night", traits: .sizeThatFitsLayout) {
    meterSamples().preferredColorScheme(.dark)
}
