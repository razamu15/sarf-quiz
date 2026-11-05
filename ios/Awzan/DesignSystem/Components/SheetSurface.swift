// The raised panel that rises from the bottom of the quiz: the answer sheet's and the table peek's.

import SwiftUI

/// A panel docked to the bottom edge: `raised`, its top corners rounded, the sheet
/// shadow above it, and a grab bar at the top. Its fill runs on under the home
/// indicator.
///
/// CHOICE: one panel for both, as the design draws both with one class (`sq-sheet`).
///
/// CHOICE: the grab bar is drawn, as the design draws it, though the panel does not
/// drag. VoiceOver skips it.
///
/// Used by: AnswerSheet and FullTablePeek, which put their blocks in it.
public struct SheetSurface<Content: View>: View {
    private let content: Content

    public init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    public var body: some View {
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: Midad.radiusLg, topTrailingRadius: Midad.radiusLg, style: .continuous
        )
        VStack(alignment: .leading, spacing: Midad.space3) {
            // CHOICE: the design's own grab bar, 36 by 5, not rounded to the spacing scale.
            Capsule()
                .fill(Midad.lineStrong)
                .frame(width: 36, height: 5)
                .frame(maxWidth: .infinity)
                .padding(.bottom, Midad.space1)
                .accessibilityHidden(true)
            content
        }
        .padding(.top, Midad.space2)
        .padding(.horizontal, Midad.space5)
        .padding(.bottom, Midad.space5)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { shape.fill(Midad.raised).ignoresSafeArea(edges: .bottom) }
        .midadShadow(.sheet, in: shape)
    }
}

// MARK: - Previews

@MainActor private func surfaceSample() -> some View {
    VStack(spacing: 0) {
        Spacer(minLength: 120)
        SheetSurface {
            Text("A block").typeStyle(.body).foregroundStyle(Midad.ink)
            Text("Another block").typeStyle(.body).foregroundStyle(Midad.inkMuted)
        }
    }
    .frame(width: 370)
    .background(Midad.ground)
}

#Preview("SheetSurface", traits: .sizeThatFitsLayout) { surfaceSample() }

#Preview("SheetSurface · Night", traits: .sizeThatFitsLayout) {
    surfaceSample().preferredColorScheme(.dark)
}
