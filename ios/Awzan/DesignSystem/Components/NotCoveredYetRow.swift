// One closed line at the foot of a card, naming what the card leaves out and leading to it.

import SwiftUI

/// A dashed rule and one line under it. The whole row is a button.
///
///     - - - - - - - - - - - - - - - -
///     Not covered yet · 6 tables     ›
///
///     NotCoveredYetRow("Not covered yet", detail: "6 tables") { … }
///
/// It has no side padding of its own: the card that holds it has.
///
/// Used by: DisclosureCard and Practice's PracticeShortCard, at their foot; the gallery's
/// CoverageComponentsBench; NotCoveredYetRowTests.
public struct NotCoveredYetRow: View {
    private let title: String
    private let detail: String
    private let open: () -> Void

    @ScaledMetric(relativeTo: .footnote) private var chevronSize: CGFloat = 12

    /// - Parameter detail: what is left out: `6 tables`.
    public init(_ title: String, detail: String, open: @escaping () -> Void) {
        self.title = title
        self.detail = detail
        self.open = open
    }

    public var body: some View {
        Button(action: open) {
            VStack(spacing: 0) {
                DashedRule()
                    .stroke(Midad.lineStrong, style: StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .frame(height: 1)
                HStack(spacing: Midad.space2) {
                    // One text, so a long detail wraps under the title.
                    Text("\(Text(title.bidiIsolated).foregroundStyle(Midad.selectLine)) · \(Text(detail.bidiIsolated))")
                        .typeStyle(.label)
                        .foregroundStyle(Midad.inkMuted)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: chevronSize, weight: .semibold))
                        .foregroundStyle(Midad.inkFaint)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, Midad.space2)
                .frame(minHeight: Midad.tapTarget)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityLabel("\(title), \(detail)")
    }
}

/// A straight line across the view's middle, to be stroked in dashes.
///
/// Used by: NotCoveredYetRow.
private struct DashedRule: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}

// MARK: - Previews

#Preview("NotCoveredYetRow", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.notCoveredYetRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("NotCoveredYetRow · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.notCoveredYetRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("NotCoveredYetRow · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.notCoveredYetRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
