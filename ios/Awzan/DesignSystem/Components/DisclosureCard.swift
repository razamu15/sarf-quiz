// A card that opens in place: closed, its title, a line and the answer as pills; open, its title over its controls.

import SwiftUI

/// One group of choices as a card. Closed, the whole card is one button: the title
/// with a chevron, an optional line under it, and the current answer as pills. Open,
/// the title is the button that closes it, and the controls sit under a hairline.
/// The screen owns which card is open. A card can be unavailable: it stays in place,
/// muted with a dashed edge, shows its reason where its line sits, keeps its answer,
/// and never opens.
///
///     Which verbs                                  ⌄
///     Tick one or more verb types and forms.
///     ( Sound سَالِم ) ( Forms I, II, X )
///
///     DisclosureCard("Which verbs", line: "Tick one or more verb types and forms.",
///                    answer: [PillLabel("Sound", arabic: "سَالِم"), PillLabel("Forms I, II, X")],
///                    isExpanded: false, disclosure: words, toggle: { … }) { … }
///
///     Which charts                                    (no chevron)
///     Charts do not apply to derived nouns.
///     ( māḍī ) ( muḍāriʿ ) ( maʿrūf ) ( marfūʿ )      (faint)
///
///     DisclosureCard("Which charts", line: nil, answer: […],
///                    availability: .unavailable(reason: "Charts do not apply to derived nouns."), …)
///
/// Used by: the Practice screen's three cards (the charts card is unavailable for a
/// derived noun quiz); the gallery's PracticeHomeBench; and DisclosureCardTests.
public struct DisclosureCard<Content: View>: View {
    private let title: String
    private let line: String?
    private let answer: [PillLabel]
    private let availability: DisclosureAvailability
    private let isExpanded: Bool
    private let disclosure: DisclosureWords
    private let toggle: () -> Void
    private let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// - Parameters:
    ///   - line: the muted line under the title while closed; nil draws none.
    ///   - answer: the pills shown while closed, in order. A screen says in words when
    ///     nothing is chosen, so the row is never empty.
    ///   - availability: `.unavailable` draws the card muted and shut, with its reason in
    ///     the line's place and `isExpanded` ignored.
    ///   - isExpanded: whether the controls show; the screen owns it.
    ///   - disclosure: what a screen reader says for open and closed.
    ///   - toggle: what a tap on the closed card, or on the open card's title, does.
    public init(
        _ title: String,
        line: String?,
        answer: [PillLabel],
        availability: DisclosureAvailability = .available,
        isExpanded: Bool,
        disclosure: DisclosureWords,
        toggle: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.line = line
        self.answer = answer
        self.availability = availability
        self.isExpanded = isExpanded
        self.disclosure = disclosure
        self.toggle = toggle
        self.content = content()
    }

    // CHOICE: the card's own padding and gaps are spacing tokens, roomier than the
    // design's 12 by 14, as the owner asked for more room in and around the cards.
    private static var padding: CGFloat { Midad.space5 }

    public var body: some View {
        let shape = RoundedRectangle(cornerRadius: Midad.radiusLg, style: .continuous)
        Group {
            if let reason = availability.reason {
                unavailableButton(reason: reason)
            } else if isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    headerButton
                    Rectangle()
                        .fill(Midad.line)
                        .frame(height: 1)
                        .padding(.horizontal, Self.padding)
                    content
                        .padding(.horizontal, Self.padding)
                        .padding(.top, Midad.space4)
                        .padding(.bottom, Self.padding)
                        .transition(.opacity)
                }
            } else {
                closedButton
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Midad.raised, in: shape)
        // An open card is ringed in the selection's line, as a chosen option is. An
        // unavailable one is dashed, as a chip is that does not apply.
        .overlay(shape.strokeBorder(isRinged ? Midad.selectLine : Midad.lineStrong, style: borderStyle))
        .environment(\.layoutDirection, .leftToRight)
    }

    /// An unavailable card is never open, whatever the screen holds.
    private var isRinged: Bool { availability.isAvailable && isExpanded }

    private var borderStyle: StrokeStyle {
        if !availability.isAvailable { return StrokeStyle(lineWidth: 1, dash: [4, 3]) }
        return StrokeStyle(lineWidth: isExpanded ? 1.5 : 1)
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
            .padding(Self.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(Self.spokenValue(answer: answer, isExpanded: false, disclosure: disclosure))
        // The line says what the card is for; with none, the hint says what a tap does.
        .accessibilityHint(line ?? disclosure.hint)
    }

    /// The unavailable card: the closed card's title, its reason in the line's place and
    /// its answer, faint, with no chevron. A disabled button, so a screen reader says
    /// "dimmed" and a tap does nothing.
    ///
    /// CHOICE: the reason shows whether or not another card is open, since it explains
    /// the card's state and is not an instruction for a tap.
    private func unavailableButton(reason: String) -> some View {
        Button(action: {}) {
            VStack(alignment: .leading, spacing: 0) {
                titleRow
                Text(reason.leftToRightLine)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, Midad.space1)
                FlowLayout(spacing: Midad.space2, lineSpacing: Midad.space2) {
                    ForEach(answer.indices, id: \.self) { index in
                        Pill(answer[index], isEnabled: false)
                    }
                }
                .padding(.top, Midad.space3)
            }
            .padding(Self.padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(NoSystemDimming())
        .disabled(true)
        .accessibilityLabel(title)
        .accessibilityValue(Self.spokenValue(answer: answer))
        .accessibilityHint(reason)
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

    /// What a screen reader hears after an unavailable card's title: the answer's
    /// English words, with no open or closed.
    ///
    ///     [māḍī, maʿrūf]   →   māḍī, maʿrūf
    ///
    /// Used by: the unavailable button's accessibility value; DisclosureCardTests.
    nonisolated static func spokenValue(answer: [PillLabel]) -> String {
        answer.map(\.english).joined(separator: ", ")
    }

    private var titleRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
            Text(title.bidiIsolated)
                // CHOICE: `headline` (17/600), the nearest style; the design sets the
                // title at 18/24 · 600.
                .typeStyle(.headline)
                .foregroundStyle(availability.isAvailable ? Midad.ink : Midad.inkFaint)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            // No chevron on a card that cannot open.
            if availability.isAvailable {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                    .accessibilityHidden(true)
            }
        }
    }
}

/// A button style that draws its label as given. A disabled plain button dims its
/// label again on top of the faint inks the card already chose.
///
/// Used by: DisclosureCard, for an unavailable card.
private struct NoSystemDimming: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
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
