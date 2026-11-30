// Practice's pinned bar: one line saying what this setup asks, the length and Start beside it, and the full panel on a tap.

import SwiftUI

/// The consequences of a Practice setup. Collapsed it is two rows: a line with the
/// count and the live kinds (the one line saying why when nothing can start), and
/// the length with Start beside it. Expanded, the line becomes today's panel: the
/// heading and count, each live kind ticked, each retired kind with its reason.
///
///     ≈ 1,400 words · Form · Tense · Who the doer can be · 2 not asked     ⌃
///     [ 5 | 10 | 20 | ∞ ]                        [        Start        ]
///
///     SetupBar(heading: "This setup asks", count: "≈ 1,400", countLabel: "words",
///              asks: .liveKinds([.init(label: "Form", shortLabel: "Form"),
///                                .init(label: "Tense", shortLabel: "Tense")]),
///              retired: [RetiredQuestionKind("Voice", reason: "only one voice reachable")],
///              notAsked: "1 not asked", disclosure: words, isExpanded: $isExpanded,
///              lengthLabel: "How many", lengths: […], length: $length,
///              startLabel: "Start") { … }
///
/// Used by: PracticeSetupBarSection, pinned above the tab bar; the gallery's
/// PracticeHomeBench; and SetupBarTests.
public struct SetupBar<Length: Hashable>: View {
    private let heading: String
    private let count: String
    private let countLabel: String
    private let asks: SetupBarAsks
    private let retired: [RetiredQuestionKind]
    private let notAsked: String?
    private let disclosure: SetupBarDisclosureWords
    @Binding private var isExpanded: Bool
    private let lengthLabel: String
    private let lengths: [Segment<Length>]
    @Binding private var length: Length
    private let startLabel: String
    private let start: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - heading: the expanded panel's label: `This setup asks`.
    ///   - count: how much the pool holds, as the screen words it: `≈ 1,400`, `Nothing`.
    ///     CHOICE: the count and its label are words the screen passes, as on the chart
    ///     scope, so this formats no number.
    ///   - countLabel: the muted words after it: `words`, `questions`, `in scope`.
    ///   - asks: the live kinds, or the line printed when there are none.
    ///   - retired: the kinds not asked, each with its reason, in the rules' order.
    ///   - notAsked: the collapsed line's note for them: `2 not asked`; nil when none.
    ///   - disclosure: what a screen reader says for open and closed.
    ///   - isExpanded: whether the panel is open; the screen owns it, and starts it closed.
    ///   - lengthLabel: the length row's spoken label: `How many`.
    ///   - lengths: the lengths offered: 5, 10, 20, ∞.
    ///   - length: the one chosen; the screen owns it.
    ///   - startLabel: the button's label: `Start`.
    public init(
        heading: String,
        count: String,
        countLabel: String,
        asks: SetupBarAsks,
        retired: [RetiredQuestionKind],
        notAsked: String?,
        disclosure: SetupBarDisclosureWords,
        isExpanded: Binding<Bool>,
        lengthLabel: String,
        lengths: [Segment<Length>],
        length: Binding<Length>,
        startLabel: String,
        start: @escaping () -> Void
    ) {
        if case .liveKinds(let kinds) = asks {
            precondition(!kinds.isEmpty, "A setup with no live kind asks .nothing, not .liveKinds([])")
        }
        self.heading = heading
        self.count = count
        self.countLabel = countLabel
        self.asks = asks
        self.retired = retired
        self.notAsked = notAsked
        self.disclosure = disclosure
        self._isExpanded = isExpanded
        self.lengthLabel = lengthLabel
        self.lengths = lengths
        self._length = length
        self.startLabel = startLabel
        self.start = start
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            firstRow
            if isExpanded {
                asksPanel
                    .padding(.bottom, Midad.space3)
                    .transition(.opacity)
            }
            controlsRow
                .padding(.top, isExpanded ? Midad.space3 : 0)
                .overlay(alignment: .top) {
                    // The hairline only parts the controls from an open panel.
                    if isExpanded {
                        Rectangle().fill(Midad.line).frame(height: 1)
                    }
                }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.top, Midad.space1)
        .padding(.bottom, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        // CHOICE: no border and no radius: the bar spans the screen above the tab bar.
        // The setup bar preview's border belongs to its demo frame.
        .background(Midad.raised)
        .midadShadow(.sheet, in: Rectangle())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isExpanded)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var summary: SetupBarSummary {
        SetupBarSummary(count: count, countLabel: countLabel, asks: asks, notAsked: notAsked)
    }

    // MARK: The first row

    /// The tap that opens and closes the panel: the one line when closed, the heading
    /// and count when open, and a chevron either way.
    ///
    /// Used by: body.
    private var firstRow: some View {
        Button { isExpanded.toggle() } label: {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                if isExpanded {
                    expandedHeading
                } else {
                    collapsedLine
                }
                Spacer(minLength: 0)
                Image(systemName: isExpanded ? "chevron.down" : "chevron.up")
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .frame(minHeight: Midad.tapTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(summary.spoken(heading: heading))
        .accessibilityValue(isExpanded ? disclosure.expanded : disclosure.collapsed)
        .accessibilityHint(disclosure.hint)
    }

    /// `≈ 1,400 words · Form · Tense`, then `· 2 not asked`. The line truncates; the note
    /// does not, so a student always sees that kinds were left out. A blocked setup's
    /// line is in `wrong`: it is why Start is off.
    ///
    /// Used by: firstRow, while the panel is closed.
    private var collapsedLine: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        return HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
            lineText
                // At accessibility sizes the line wraps rather than clip.
                .lineLimit(isLarge ? nil : 1)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: isLarge)
            if let note = summary.noteText {
                Text(note.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize()
            }
        }
    }

    private var lineText: some View {
        Group {
            if let countPhrase = summary.countPhrase, let kinds = summary.kindsPhrase {
                // The count in ink and heavier, the kinds muted after it.
                Text("\(Text(countPhrase.bidiIsolated).fontWeight(.semibold).foregroundStyle(Midad.ink))\(Text(kinds.bidiIsolated).foregroundStyle(Midad.inkMuted))")
            } else {
                // CHOICE: in `wrong`, as the design has it: the setup cannot start.
                Text(summary.line.bidiIsolated).foregroundStyle(Midad.wrong)
            }
        }
        .typeStyle(.label)
    }

    /// The heading with the count after it, as the open panel starts.
    ///
    /// Used by: firstRow, while the panel is open.
    private var expandedHeading: some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            // CHOICE: the heading is a section label in sentence case, as the type
            // tokens ask; the design sets it in tracked capitals at 10pt.
            SectionLabel(heading)
            HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
                Text(count.bidiIsolated)
                    // CHOICE: `headline` (17/600), the nearest style; the design sets
                    // the count at 17/700.
                    .typeStyle(.headline)
                    .monospacedDigit()
                    .foregroundStyle(Midad.ink)
                Text(countLabel.bidiIsolated)
                    // CHOICE: `caption` (12/500), the nearest style; the design sets
                    // the count's words at 13/500.
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
            }
            .fixedSize()
        }
    }

    // MARK: The controls

    /// The length segments and Start on one line; stacked when they do not fit, as at
    /// the largest text sizes. Start stays off exactly when nothing can be asked.
    ///
    /// Used by: body.
    private var controlsRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Midad.space3) {
                lengthRow
                startButton
            }
            VStack(alignment: .leading, spacing: Midad.space3) {
                lengthRow
                startButton
            }
        }
    }

    private var lengthRow: some View {
        SegmentedRow(lengths, selection: $length, size: .small)
            .fixedSize()
            // CHOICE: no visible label; the segments say how many, and a reader hears it.
            .accessibilityElement(children: .contain)
            .accessibilityLabel(lengthLabel)
    }

    private var startButton: some View {
        Button(startLabel, action: start)
            .buttonStyle(.midadPrimary)
            .disabled(!asks.canStart)
    }

    // MARK: The open panel

    // CHOICE: the design's own 6pt between the panel's lines, not a spacing token.
    private var asksPanel: some View {
        VStack(alignment: .leading, spacing: 6) {
            switch asks {
            case .liveKinds(let kinds):
                // CHOICE: each live kind is a ticked pill, by its full label. The design's
                // panel ticks plain labels instead, on one left edge with the reasons.
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(kinds.map(\.label), id: \.self) { label in
                        Pill(label, isTicked: true)
                    }
                }
            case .nothing(let line):
                Text(line.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.wrong)
            }
            ForEach(retired.indices, id: \.self) { index in
                retiredLine(retired[index])
            }
        }
    }

    /// `Voice — only one voice reachable`: one paragraph, the label in the heavier weight.
    ///
    /// CHOICE: one paragraph, as the design sets it, so a long reason wraps under the
    /// label rather than hanging beside it.
    ///
    /// Used by: the open panel, once for each retired kind.
    private func retiredLine(_ kind: RetiredQuestionKind) -> some View {
        Text("\(Text(kind.label.bidiIsolated).fontWeight(.semibold)) — \(kind.reason.bidiIsolated)")
            // CHOICE: `caption` (12/500), the nearest style; the design sets a reason at
            // 13/18 regular, which no style holds.
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkMuted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Previews

#Preview("SetupBar · closed", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAsking.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · open", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAskingOpen.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · one kind left, open", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarNarrowed.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · nothing to ask, closed", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarWithNothing.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAsking.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("SetupBar · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAsking.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
