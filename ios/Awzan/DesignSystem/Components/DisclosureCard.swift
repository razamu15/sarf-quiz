// A card that opens in place: closed, its title, a line and the answer as pills; open, its title over its controls.

import SwiftUI

/// One group of choices as a card. Closed, the whole card is one button: the title
/// with a chevron, an optional line under it, and the current answer as pills. Open,
/// the title is the button that closes it, and the controls sit under a hairline.
/// The screen owns which card is open.
///
///     Which verbs                                  ⌄
///     Tick one or more verb types and forms.
///     ( Sound سَالِم ) ( Forms I, II, X )
///
///     DisclosureCard("Which verbs", line: "Tick one or more verb types and forms.",
///                    answer: [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")],
///                    isExpanded: false, disclosure: words, toggle: { … }) { … }
///
/// A card that leaves something out ends with a line naming it, open or closed. The line
/// is a button of its own, outside the card's.
///
/// Used by: the Practice screen's three cards; the gallery's PracticeHomeBench; and
/// DisclosureCardTests.
public struct DisclosureCard<Content: View>: View {
    private let title: String
    private let line: String?
    private let answer: [PillLabel]
    private let isExpanded: Bool
    private let disclosure: DisclosureWords
    private let notCoveredYet: NotCoveredYetRow?
    private let toggle: () -> Void
    private let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - line: the muted line under the title while closed; nil draws none.
    ///   - answer: the pills shown while closed, in order. A screen says in words when
    ///     nothing is chosen, so the row is never empty.
    ///   - isExpanded: whether the controls show; the screen owns it.
    ///   - disclosure: what a screen reader says for open and closed.
    ///   - notCoveredYet: the line at the card's foot; nil draws none.
    ///   - toggle: what a tap on the closed card, or on the open card's title, does.
    public init(
        _ title: String,
        line: String?,
        answer: [PillLabel],
        isExpanded: Bool,
        disclosure: DisclosureWords,
        notCoveredYet: NotCoveredYetRow? = nil,
        toggle: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.line = line
        self.answer = answer
        self.isExpanded = isExpanded
        self.disclosure = disclosure
        self.notCoveredYet = notCoveredYet
        self.toggle = toggle
        self.content = content()
    }

    // CHOICE: the card's own padding and gaps are spacing tokens, roomier than the
    // design's 12 by 14, as the owner asked for more room in and around the cards.
    private static var padding: CGFloat { Midad.space5 }

    /// Under the pills or the controls: a little less over the line at the foot.
    private var bottomPadding: CGFloat { notCoveredYet == nil ? Self.padding : Midad.space4 }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        VStack(alignment: .leading, spacing: 0) {
            if isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    headerButton
                    Rectangle()
                        .fill(Midad.line)
                        .frame(height: 1)
                        .padding(.horizontal, Self.padding)
                    content
                        .padding(.horizontal, Self.padding)
                        .padding(.top, Midad.space4)
                        .padding(.bottom, bottomPadding)
                        .transition(.opacity)
                }
            } else {
                closedButton
            }
            if let notCoveredYet {
                notCoveredYet
                    .padding(.horizontal, Self.padding)
                    .padding(.bottom, Midad.space1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        // An open card is ringed in the selection's line, as a chosen option is.
        .overlay(shape.strokeBorder(isExpanded ? Midad.selectLine : Midad.lineStrong,
                                    style: StrokeStyle(lineWidth: isExpanded ? 1.5 : 1)))
        .environment(\.layoutDirection, .leftToRight)
    }

    // CHOICE: the app's 0.2 s ease; none with Reduce Motion.
    /// How a card opens and closes.
    ///
    /// Used by: both buttons; DisclosureCardTests.
    nonisolated static func motion(reduceMotion: Bool) -> Animation? {
        reduceMotion ? nil : .easeInOut(duration: 0.2)
    }

    private func tapped() {
        withAnimation(Self.motion(reduceMotion: reduceMotion)) { toggle() }
    }

    /// The whole closed card: the title row, the line, the pills.
    private var closedButton: some View {
        Button(action: tapped) {
            VStack(alignment: .leading, spacing: 0) {
                titleRow
                if let line {
                    Text(line.leftToRightLine)
                        // CHOICE: `caption`, as a hint is set; the design sets the line at 13/18.
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, Midad.space1)
                }
                FlowLayout(spacing: Midad.space2, lineSpacing: Midad.space2) {
                    ForEach(answer.indices, id: \.self) { index in
                        Pill(answer[index])
                    }
                }
                .padding(.top, Midad.space3)
            }
            .padding([.horizontal, .top], Self.padding)
            .padding(.bottom, bottomPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(Self.spokenValue(answer: answer, isExpanded: false, disclosure: disclosure))
        // The line says what the card is for; with none, the hint says what a tap does.
        .accessibilityHint(line ?? disclosure.hint)
    }

    /// The open card's title, which closes it.
    private var headerButton: some View {
        Button(action: tapped) {
            titleRow
                .padding([.horizontal, .top], Self.padding)
                .padding(.bottom, Midad.space3)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(Self.spokenValue(answer: answer, isExpanded: true, disclosure: disclosure))
        .accessibilityHint(disclosure.hint)
    }

    /// What a screen reader hears after a card's title: the answer's English words,
    /// then whether it is open.
    ///
    ///     [Sound سَالِم, Forms I, II, X], closed   →   Sound, Forms I, II, X, Collapsed
    ///
    /// Used by: both buttons' accessibility value; DisclosureCardTests.
    nonisolated static func spokenValue(answer: [PillLabel], isExpanded: Bool, disclosure: DisclosureWords) -> String {
        (answer.map(\.english) + [disclosure.state(isExpanded: isExpanded)]).joined(separator: ", ")
    }

    private var titleRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Text(title.bidiIsolated)
                // CHOICE: `headline` (17/600), the nearest style; the design sets the
                // title at 18/24 · 600.
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .typeStyle(.label)
                .foregroundStyle(Midad.inkMuted)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Previews

#Preview("DisclosureCard · closed and open", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.disclosureCards.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("DisclosureCard · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.disclosureCards.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("DisclosureCard · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.disclosureCards.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
