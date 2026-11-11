// The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.

import SwiftUI

/// A panel docked to the bottom edge: `raised`, its top corners rounded, the sheet
/// shadow above it, and a grab bar at the top, still or a handle. Its fill runs on
/// under the home indicator.
///
/// CHOICE: one panel for both, as the design draws both with one class (`sq-sheet`).
///
/// CHOICE: a panel with no bar keeps 20pt above its first block, as at its sides,
/// where the bar's 29pt would leave an empty band.
///
/// Used by: AnswerSheet and FullTablePeek, which put their blocks in it.
public struct SheetSurface<Content: View>: View {
    private let grabBar: SheetGrabBar?
    private let content: Content

    /// A panel whose bar is drawn and still, as the table peek's is.
    public init(@ViewBuilder content: () -> Content) {
        self.init(grabBar: .drawn, content: content)
    }

    /// - Parameter grabBar: the bar at the top, drawn or a handle; nil for none.
    public init(grabBar: SheetGrabBar?, @ViewBuilder content: () -> Content) {
        self.grabBar = grabBar
        self.content = content()
    }

    public var body: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Midad.radiusLg, topTrailingRadius: Midad.radiusLg, style: .continuous
        )
        VStack(alignment: .leading, spacing: 0) {
            topOfThePanel
            VStack(alignment: .leading, spacing: Midad.space3) {
                content
            }
        }
        .padding(.horizontal, Midad.space5)
        .padding(.bottom, Midad.space5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { shape.fill(Midad.raised).ignoresSafeArea(edges: .bottom) }
        .midadShadow(.sheet, in: shape)
    }

    /// The bar and the room around it, the whole width of the panel; a handle takes a
    /// tap or a drag anywhere in that strip. With no bar, the panel's top padding.
    ///
    /// Used by: the body.
    @ViewBuilder
    private var topOfThePanel: some View {
        switch grabBar {
        case .drawn?:
            barStrip.accessibilityHidden(true)
        case .handle(let label, let edge, let action)?:
            Button(action: action) {
                barStrip.contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // A drag the other way, or one too short to count, does nothing.
            .highPriorityGesture(DragGesture(minimumDistance: Self.dragDistance).onEnded { drag in
                let draggedUp = drag.translation.height < 0
                if draggedUp == (edge == .top) { action() }
            })
            .accessibilityLabel(label)
        case nil:
            Color.clear.frame(height: Midad.space5)
        }
    }

    /// The bar, with the design's 8pt above it and 4pt below, then the 12pt the
    /// blocks keep between them.
    ///
    /// Used by: topOfThePanel.
    private var barStrip: some View {
        // CHOICE: the design's own grab bar, 36 by 5, not rounded to the spacing scale.
        Capsule()
            .fill(Midad.lineStrong)
            .frame(width: 36, height: 5)
            .frame(maxWidth: .infinity)
            .padding(.top, Midad.space2)
            .padding(.bottom, Midad.space1 + Midad.space3)
    }

    /// How far a finger must move on the handle before it is a drag and not a tap.
    private static var dragDistance: CGFloat { 10 }
}

// MARK: - Previews

@MainActor private func surfaceSample() -> some View {
    VStack(spacing: Midad.space6) {
        Spacer(minLength: 60)
        SheetSurface {
            Text("A drawn bar").typeStyle(.body).foregroundStyle(Midad.ink)
            Text("Another block").typeStyle(.body).foregroundStyle(Midad.inkMuted)
        }
        SheetSurface(grabBar: .handle(label: "Show more", dragTowards: .top) {}) {
            Text("A handle").typeStyle(.body).foregroundStyle(Midad.ink)
        }
        SheetSurface(grabBar: nil) {
            Text("No bar").typeStyle(.body).foregroundStyle(Midad.ink)
        }
    }
    .frame(width: 370)
    .background(Midad.ground)
}

#Preview("SheetSurface", traits: .sizeThatFitsLayout) { surfaceSample() }

#Preview("SheetSurface · Night", traits: .sizeThatFitsLayout) {
    surfaceSample().preferredColorScheme(.dark)
}
