// The muted line under a control that says why it is the way it is.

import SwiftUI

/// One muted line of explanation under a control: why a segment is disabled, or
/// what a group of chips leaves out. Nil draws nothing, so a screen can pass a
/// reason that only sometimes exists.
///
///     Hint("The amr has neither voice nor iʿrāb.")
///
/// Used by: Tables' pickers, for the command's missing voice and mood; AxisGroup, for a row's hint; DrillCard and TopicsStartCard, for why Start is off;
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

// MARK: - Previews

@MainActor private func hintSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        Hint("The amr has neither voice nor iʿrāb.")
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
