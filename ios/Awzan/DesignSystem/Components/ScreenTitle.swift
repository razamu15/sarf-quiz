// A tab's title in the serif, with an optional Arabic name beside it.

import SwiftUI

/// The title at the top of a tab, in the serif, with the screen's Arabic name in its
/// own slot after it when it has one: `Sarf Quiz الصَّرْف`, `Practice`.
///
///     ScreenTitle("Sarf Quiz", arabic: "الصَّرْف")
///
/// Used by: PracticeScreen, the Results screen's Done, the gallery's
/// PracticeHomeBench, and ScreenTitleTests. Built for Home too.
public struct ScreenTitle: View {
    private let title: String
    private let arabic: String?

    /// - Parameters:
    ///   - title: the English title: `Practice`.
    ///   - arabic: the Arabic beside it, if the screen has one: `الصَّرْف`.
    public init(_ title: String, arabic: String? = nil) {
        self.title = title
        self.arabic = arabic
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Text(title.bidiIsolated)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
            if let arabic {
                Text(arabic.bidiIsolated)
                    // CHOICE: `arabicTitle` (28/50), the nearest Arabic style; the design
                    // sets the title's Arabic at 30, which no style holds.
                    .typeStyle(.arabicTitle)
                    .foregroundStyle(Midad.inkMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The English always comes first, the Arabic after it.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - Previews

@MainActor private func titleSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space4) {
        ScreenTitle("Sarf Quiz", arabic: "الصَّرْف")
        ScreenTitle("Practice")
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("ScreenTitle · with Arabic, without", traits: .sizeThatFitsLayout) { titleSamples() }

#Preview("ScreenTitle · Night", traits: .sizeThatFitsLayout) {
    titleSamples().preferredColorScheme(.dark)
}

#Preview("ScreenTitle · largest text", traits: .sizeThatFitsLayout) {
    titleSamples().environment(\.dynamicTypeSize, .accessibility5)
}
