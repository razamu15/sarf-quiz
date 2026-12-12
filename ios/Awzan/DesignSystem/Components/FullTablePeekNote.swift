// The tinted line between the table peek's heading and its grid.

import SwiftUI

/// A note on the soft select tint, the colour of the outlined cells it is about, with
/// an info icon. It is quieter than a ReasonNote, whose tint and icon are the sign's.
///
///     ⓘ أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.
///
/// Used by: FullTablePeek.
struct FullTablePeekNote: View {
    private let text: String

    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 15

    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Image(systemName: "info.circle")
                .font(.system(size: iconSize))
                .foregroundStyle(Midad.inkMuted)
                .accessibilityHidden(true)
            RunningText(text, style: .body, arabicStyle: .arabicLabel, arabicInk: Midad.ink)
                .foregroundStyle(Midad.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        // The Arabic face leaves more room over a line than under it.
        .padding(.top, Midad.space1)
        .padding(.bottom, Midad.space2)
        .padding(.horizontal, Midad.space3)
        .background(Midad.selectSoft, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
    }
}

// MARK: - Previews

@MainActor private func noteSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space3) {
        FullTablePeekNote("أَنْتُنَّ is mabnī: تُحَلَّيْنَ is the same word in marfūʿ, manṣūb and majzūm.")
        FullTablePeekNote("هِيَ and أَنْتَ are تُسَامِي too, in marfūʿ.")
    }
    .frame(width: 362)
    .padding(Midad.space4)
    .background(Midad.raised)
}

#Preview("FullTablePeekNote", traits: .sizeThatFitsLayout) { noteSamples() }

#Preview("FullTablePeekNote · Night", traits: .sizeThatFitsLayout) {
    noteSamples().preferredColorScheme(.dark)
}

#Preview("FullTablePeekNote · largest text", traits: .sizeThatFitsLayout) {
    noteSamples().environment(\.dynamicTypeSize, .accessibility5)
}
