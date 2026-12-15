// A tab's title in the serif, with an optional Arabic name beside it and an optional line under it.

import SwiftUI

/// The title at the top of a tab, in the serif, with the screen's Arabic name in its
/// own slot after it when it has one: `Sarf Quiz الصَّرْف`, `Practice`. A tab that
/// says what it is for has one muted line under the title. A tab can put one control at
/// the trailing end of the title's row.
///
///     ScreenTitle("Sarf Quiz", arabic: "الصَّرْف")
///     ScreenTitle("Practice", line: "Build a quiz on exactly the ṣarf you want to practise.")
///     ScreenTitle("Practice") { Button { … } label: { … } }   a button at the row's end; no screen has one today
///
/// Used by: HomeScreen; PracticeScreen, with its line; ResultsHeadSection, with the setup as its line; the
/// gallery's PracticeHomeBench; and ScreenTitleTests.
public struct ScreenTitle<Trailing: View>: View {
    private let title: String
    private let arabic: String?
    private let line: String?
    private let trailing: Trailing

    /// - Parameters:
    ///   - title: the English title: `Practice`.
    ///   - arabic: the Arabic beside it, if the screen has one: `الصَّرْف`.
    ///   - line: one sentence under the title, if the screen has one.
    ///   - trailing: a control at the trailing end of the title's row.
    public init(_ title: String, arabic: String? = nil, line: String? = nil,
                @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.arabic = arabic
        self.line = line
        self.trailing = trailing()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            HStack(alignment: .center, spacing: Midad.space2) {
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
                .accessibilityElement(children: .combine)
                .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                trailing
            }
            if let line {
                // CHOICE: `body` (15/22), the nearest style to the 16pt asked for.
                Text(line)
                    .typeStyle(.body)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // The English always comes first, the Arabic after it.
        .environment(\.layoutDirection, .leftToRight)
    }
}

extension ScreenTitle where Trailing == EmptyView {
    /// A title with nothing at the end of its row.
    public init(_ title: String, arabic: String? = nil, line: String? = nil) {
        self.init(title, arabic: arabic, line: line) { EmptyView() }
    }
}

// MARK: - Previews

@MainActor private func titleSamples() -> some View {
    VStack(alignment: .leading, spacing: Midad.space4) {
        ScreenTitle("Sarf Quiz", arabic: "الصَّرْف")
        ScreenTitle("Practice")
        ScreenTitle("Practice", line: "Build a quiz on exactly the ṣarf you want to practise.")
    }
    .frame(width: 360)
    .padding(Midad.space4)
    .background(Midad.ground)
}

#Preview("ScreenTitle · with Arabic, without, with a line", traits: .sizeThatFitsLayout) { titleSamples() }

#Preview("ScreenTitle · Night", traits: .sizeThatFitsLayout) {
    titleSamples().preferredColorScheme(.dark)
}

#Preview("ScreenTitle · largest text", traits: .sizeThatFitsLayout) {
    titleSamples().environment(\.dynamicTypeSize, .accessibility5)
}
