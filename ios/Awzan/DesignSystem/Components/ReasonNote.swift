// A tinted note with an info icon, for a reason under a control that must not be missed.

import SwiftUI

/// A reason on a `signSoft` tint with an info icon: why a control is off, where a
/// muted `Hint` would be passed over. Nil draws nothing. Each change of `pulses`
/// pulses the note once, so a tap on the control it explains can point at it.
///
///     ReasonNote("خَرَجَ has no majhūl. It is intransitive.", pulses: taps)
///
/// Used by: Tables' voice row, for a verb with no majhūl; SegmentedRow's preview; the
/// gallery's TablesComponentsBench and SharedPiecesBench.
public struct ReasonNote: View {
    private let text: String?
    private let pulses: Int

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPulsing = false

    /// - Parameter pulses: how many times the note has been asked to pulse; it
    ///   pulses once each time this changes.
    public init(_ text: String?, pulses: Int) {
        self.text = text
        self.pulses = pulses
    }

    public var body: some View {
        if let text {
            let shape = RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous)
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                Image(systemName: "info.circle")
                    .typeStyle(.label)
                    .foregroundStyle(Midad.sign)
                    .accessibilityHidden(true)
                // Forced left to right, because the sentence often starts with an Arabic word.
                Text(text.leftToRightLine)
                    // CHOICE: `label` (13/18 at 600). The design's note is 13/18 at 500,
                    // which no type style holds, and `caption`'s 12pt is easy to pass over.
                    .typeStyle(.label)
                    .foregroundStyle(Midad.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, Midad.space2)
            .padding(.horizontal, Midad.space3)
            .background(Midad.signSoft, in: shape)
            .overlay(shape.strokeBorder(Midad.sign, lineWidth: 1.5).opacity(isPulsing ? 1 : 0))
            // With Reduce Motion the pulse is the outline alone, with no movement.
            .scaleEffect(isPulsing && !reduceMotion ? 1.03 : 1)
            .onChange(of: pulses) {
                withAnimation(.easeOut(duration: 0.15)) {
                    isPulsing = true
                } completion: {
                    withAnimation(.easeIn(duration: 0.3)) { isPulsing = false }
                }
            }
        }
    }
}

// MARK: - Previews

@MainActor private func reasonNoteSamples(pulses: Binding<Int>) -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        ReasonNote("\("خَرَجَ".bidiIsolated) has no majhūl. It is intransitive.", pulses: pulses.wrappedValue)
        Button("Pulse") { pulses.wrappedValue += 1 }
        // Nil draws nothing: the line below has no note above it.
        ReasonNote(nil, pulses: 0)
        Text("(no note above)").typeStyle(.caption).foregroundStyle(Midad.inkFaint)
    }
    .frame(width: 320)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("ReasonNote · with text and nil", traits: .sizeThatFitsLayout) {
    @Previewable @State var pulses = 0
    reasonNoteSamples(pulses: $pulses)
}

#Preview("ReasonNote · Night", traits: .sizeThatFitsLayout) {
    @Previewable @State var pulses = 0
    reasonNoteSamples(pulses: $pulses).preferredColorScheme(.dark)
}

#Preview("ReasonNote · largest text", traits: .sizeThatFitsLayout) {
    @Previewable @State var pulses = 0
    reasonNoteSamples(pulses: $pulses).environment(\.dynamicTypeSize, .accessibility5)
}
