// The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.

import SwiftUI

/// A panel docked to the bottom edge: `raised`, its top corners rounded, the sheet
/// shadow above it, and a grab bar at the top, still or a pull bar. Its fill runs on
/// under the home indicator. A drag, when it has one, starts anywhere on it.
///
/// CHOICE: one panel for both, as the design draws both with one class (`sq-sheet`).
///
/// CHOICE: a panel with no bar keeps 20pt above its first block, as at its sides,
/// where the bar's 29pt would leave an empty band.
///
/// CHOICE: the drag beats the buttons in the panel once the finger has moved 10pt, so
/// a drag that starts on Back moves the panel; a tap still reaches them.
///
/// Used by: AnswerSheet, which drags it with its own AnswerSheetPan, and FullTablePeek,
/// which drags it with a SheetDrag; both put their blocks in it.
public struct SheetSurface<Content: View>: View {
    private let grabBar: SheetGrabBar?
    private let drag: SheetDrag?
    private let content: Content

    /// - Parameters:
    ///   - grabBar: the bar at the top, still or a pull bar; nil for none.
    ///   - drag: what a drag on the panel follows; nil for none.
    public init(grabBar: SheetGrabBar?, drag: SheetDrag?, @ViewBuilder content: () -> Content) {
        self.grabBar = grabBar
        self.drag = drag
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
        .highPriorityGesture(dragGesture, including: drag == nil ? .subviews : .all)
        .midadShadow(.sheet, in: shape)
    }

    /// The drag's gesture. With no drag, one that is never switched on, so the panel's
    /// views keep their places whether it has a drag or not.
    ///
    /// Used by: the body, on the whole panel.
    private var dragGesture: AnyGesture<Void> {
        drag?.gesture ?? AnyGesture(DragGesture().map { _ in })
    }

    /// The bar and the room around it, the whole width of the panel. A pull bar is a band
    /// across the panel's top edge, out to its sides and under its rounded corners. With no
    /// bar, the panel's top padding.
    ///
    /// Used by: the body.
    @ViewBuilder
    private var topOfThePanel: some View {
        switch grabBar {
        case .drawn?:
            barStrip
                .contentShape(Rectangle())
                .accessibilityHidden(true)
        case .pullBar(let pullBar)?:
            pullBar
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: Midad.radiusLg, topTrailingRadius: Midad.radiusLg,
                                                  style: .continuous))
                // Out past the panel's side padding, to its edges.
                .padding(.horizontal, -Midad.space5)
                .padding(.bottom, Midad.space3)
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
}

// MARK: - Previews

@MainActor private func surfaceSample() -> some View {
    VStack(spacing: Midad.space6) {
        Spacer(minLength: 60)
        SheetSurface(grabBar: .drawn, drag: nil) {
            Text("A drawn bar").typeStyle(.body).foregroundStyle(Midad.ink)
            Text("Another block").typeStyle(.body).foregroundStyle(Midad.inkMuted)
        }
        SheetSurface(grabBar: .pullBar(SheetPullBar(words: "See why", openness: 0, label: "See why") {}), drag: nil) {
            Text("A pull bar").typeStyle(.body).foregroundStyle(Midad.ink)
        }
        SheetSurface(grabBar: nil, drag: nil) {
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
