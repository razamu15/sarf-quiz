// One square of an accuracy grid: no answers, too few to weigh, or a share right with its tint.

import SwiftUI

/// What one square of the Stats map or pronoun chart holds, already worded.
///
///     unanswered                                  blank
///     tooFew(spoken: "Voice in Form IX: only 4 answers")      a dashed square
///     measured(fraction: 0.39, percentText: "39", spoken: …)  "39" on a strong red
///
/// Used by: AccuracyMap and PronounChart, which draw it; AccuracyCellSquare.
public enum AccuracyCell: Equatable, Sendable {
    /// Nothing answered here.
    case unanswered
    /// Answered, but too few times to say a share.
    case tooFew(spoken: String)
    /// Right this share of the time.
    case measured(fraction: Double, percentText: String, spoken: String)

    // CHOICE: 90% and above reads as strong, in the soft green; below it the red
    // deepens to its fullest at 40%. One ramp for both grids, so a colour means
    // the same share on each.
    /// The share at and above which a square is strong.
    static let strongFrom = 0.9
    /// The share at and below which the red is at its fullest.
    static let weakestAt = 0.4
    /// How much of `sign` the weakest square takes: ink stays readable on it in Paper and Night.
    static let fullestTint = 0.55

    /// The square's fill.
    ///
    /// Used by: AccuracyCellSquare.
    var fill: Color {
        switch self {
        case .unanswered, .tooFew:
            return .clear
        case .measured(let fraction, _, _):
            guard fraction < Self.strongFrom else { return Midad.correctSoft }
            let weakness = min(1, (Self.strongFrom - fraction) / (Self.strongFrom - Self.weakestAt))
            return Midad.sign.opacity(0.1 + (Self.fullestTint - 0.1) * weakness)
        }
    }

    /// What a screen reader says for the square; nil for one with no answer.
    ///
    /// Used by: AccuracyCellSquare.
    var spoken: String? {
        switch self {
        case .unanswered:                return nil
        case .tooFew(let spoken):        return spoken
        case .measured(_, _, let spoken): return spoken
        }
    }
}

/// One square drawn: its tint and its figure, a dashed outline when it has too few
/// answers, and Arabic above the figure when the square names a pronoun.
///
/// Used by: AccuracyMap (no Arabic), PronounChart (each pronoun's Arabic).
struct AccuracyCellSquare: View {
    let cell: AccuracyCell
    let arabic: String?
    let height: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusXs, style: .continuous)
        VStack(spacing: 0) {
            if let arabic {
                Text(arabic)
                    .typeStyle(.arabicLabel)
                    .foregroundStyle(Midad.ink)
                    .environment(\.layoutDirection, .rightToLeft)
            }
            if case .measured(_, let percentText, _) = cell {
                Text(percentText)
                    .typeStyle(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Midad.ink)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, minHeight: height)
        // The tint sits under the figure: the strong green is opaque.
        .background {
            ZStack {
                shape.fill(Midad.raised)
                shape.fill(cell.fill)
            }
        }
        .overlay {
            if case .tooFew = cell {
                shape.strokeBorder(Midad.line, style: StrokeStyle(lineWidth: 1, dash: [3, 2]))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(cell.spoken ?? "")
        .accessibilityHidden(cell.spoken == nil)
    }
}
