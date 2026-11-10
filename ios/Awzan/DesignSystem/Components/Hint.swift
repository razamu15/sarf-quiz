// The muted line under a control that says why it is the way it is.

import SwiftUI

/// One muted line of explanation under a control: why a segment is disabled, or
/// what a group of chips leaves out. Nil draws nothing, so a screen can pass a
/// reason that only sometimes exists.
///
///     Hint("خَرَجَ is intransitive — it has no majhūl.")
///
/// Used by: Tables' tense, voice and mood pickers (still as `SegmentHint`) and the
/// Tables bench; AxisGroup, for a row's hint; DrillCard, for why Start is off;
/// Results' buttons, when Same setup again drew nothing; and the gallery's
/// SharedPiecesBench.
public struct Hint: View {
    private let text: String?

    public init(_ text: String?) { self.text = text }

    public var body: some View {
        if let text {
            // Forced left to right, because the sentence often starts with an
            // Arabic word.
            Text(text.leftToRightLine)
                // FUTURE FIX, hint type style: the design sets a hint at 13/18
                // regular, which no type token holds, so it borrows `caption`.
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// The name the hint had while only segmented rows used it.
///
/// FUTURE FIX, SegmentHint callers: Tables' ChartPickersSection and the Tables bench
/// still write `SegmentHint`. Rename them to `Hint` and delete this alias.
public typealias SegmentHint = Hint

// MARK: - Previews

@MainActor private func hintSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        Hint("\("خَرَجَ".bidiIsolated) is intransitive — it has no majhūl.")
        Hint("Hamzated and lafīf verbs arrive in a later version.")
        // Nil draws nothing: the line below has no hint above it.
        Hint(nil)
        Text("(no hint above)").typeStyle(.caption).foregroundStyle(Midad.inkFaint)
    }
    .frame(width: 320)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("Hint · with text and nil", traits: .sizeThatFitsLayout) { hintSamples() }

#Preview("Hint · Night", traits: .sizeThatFitsLayout) {
    hintSamples().preferredColorScheme(.dark)
}

#Preview("Hint · largest text", traits: .sizeThatFitsLayout) {
    hintSamples().environment(\.dynamicTypeSize, .accessibility5)
}
