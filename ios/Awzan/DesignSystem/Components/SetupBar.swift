// Practice's pinned bar: the length and a large Start, with the count on Start or in a line above saying what the setup asks.

import SwiftUI

/// The consequences of a Practice setup, and Start. It has two layouts (see
/// SetupBarMode). With the count on Start it is one row: the length, then Start with
/// the count under its label. With the asks line, a line above the row gives the count
/// and the live kinds, and a tap opens it to the heading, each live kind ticked and
/// each retired kind with its reason. Either way, a setup that gives no question says
/// why above the row, and Start is off.
///
///     [ 5 | 15 | ∞ ]   [      Start      ]
///                      [  ≈ 1,400 words  ]
///
///     SetupBar(count: "≈ 1,400", countLabel: "words",
///              asks: .liveKinds([.init(label: "Form", shortLabel: "Form")]),
///              mode: .countOnStart, lengthLabel: "How many", lengths: […], length: $length,
///              startLabel: "Start") { … }
///
/// Used by: PracticeSetupBarSection, pinned above the tab bar; the gallery's
/// PracticeHomeBench; and SetupBarTests.
public struct SetupBar<Length: Hashable>: View {
    private let count: String
    private let countLabel: String
    private let asks: SetupBarAsks
    private let mode: SetupBarMode
    private let lengthLabel: String
    private let lengths: [Segment<Length>]
    @Binding private var length: Length
    private let startLabel: String
    private let start: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - count: how much the pool holds, as the screen words it: `≈ 1,400`, `Nothing`.
    ///     CHOICE: the count and its label are words the screen passes, so this
    ///     formats no number.
    ///   - countLabel: the words after it: `words`, `questions`, `in scope`.
    ///   - asks: the live kinds, or the line printed when there are none.
    ///   - mode: the count on Start, or the asks line above the row.
    ///   - lengthLabel: the length row's spoken label: `How many`.
    ///   - lengths: the lengths offered: 5, 15, ∞.
    ///   - length: the one chosen; the screen owns it.
    ///   - startLabel: the button's label: `Start`.
    public init(
        count: String,
        countLabel: String,
        asks: SetupBarAsks,
        mode: SetupBarMode,
        lengthLabel: String,
        lengths: [Segment<Length>],
        length: Binding<Length>,
        startLabel: String,
        start: @escaping () -> Void
    ) {
        if case .liveKinds(let kinds) = asks {
            precondition(!kinds.isEmpty, "A setup with no live kind asks .nothing, not .liveKinds([])")
        }
        self.count = count
        self.countLabel = countLabel
        self.asks = asks
        self.mode = mode
        self.lengthLabel = lengthLabel
        self.lengths = lengths
        self._length = length
        self.startLabel = startLabel
        self.start = start
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            switch mode {
            case .countOnStart:
                if let reason = mode.reasonAboveTheRow(asks: asks) {
                    reasonLine(reason)
                        .padding(.bottom, Midad.space3)
                }
                controlsRow
            case .asksLine(let line):
                asksLineRows(line)
            }
        }
        .padding(.horizontal, Midad.space4)
        // The asks line is a 44pt tap target, so less above it.
        .padding(.top, isCountOnStart ? Midad.space3 : Midad.space1)
        .padding(.bottom, Midad.space3)
        .frame(maxWidth: .infinity, alignment: .leading)
        // CHOICE: no border and no radius: the bar spans the screen above the tab bar.
        .background(Midad.raised)
        .midadShadow(.sheet, in: Rectangle())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.2), value: isExpanded)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var isCountOnStart: Bool {
        if case .countOnStart = mode { true } else { false }
    }

    private var isExpanded: Bool {
        if case .asksLine(let line) = mode { line.isExpanded.wrappedValue } else { false }
    }

    /// Why Start is off, in `wrong`.
    private func reasonLine(_ line: String) -> some View {
        Text(line.bidiIsolated)
            .typeStyle(.label)
            .foregroundStyle(Midad.wrong)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: The controls

    /// The length segments and Start on one line; stacked when they do not fit, as at
    /// the largest text sizes. Start stays off exactly when nothing can be asked.
    ///
    /// Used by: body, in both layouts.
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
        Button(action: start) {
            VStack(spacing: 2) {
                Text(startLabel.bidiIsolated)
                if let startCount = mode.startCount(count: count, countLabel: countLabel, asks: asks) {
                    Text(startCount.bidiIsolated)
                        .typeStyle(.caption)
                        .monospacedDigit()
                        // The design's count on Start: the label's ink at 72%.
                        .opacity(0.72)
                }
            }
            .multilineTextAlignment(.center)
            .padding(.vertical, Midad.space2)
            // CHOICE: 60pt at least, so Start is as tall with one line as with two and
            // the row does not jump when the count leaves it. Not scaled: at the
            // largest text sizes the two lines set the height themselves.
            .frame(minHeight: 60)
        }
        .buttonStyle(.midadPrimary)
        .disabled(!asks.canStart)
    }

    // MARK: The asks line

    /// The line, the panel under it while open, then the controls under a hairline.
    ///
    /// Used by: body, in the asks-line layout.
    private func asksLineRows(_ line: SetupBarAsksLine) -> some View {
        let isExpanded = line.isExpanded.wrappedValue
        return VStack(alignment: .leading, spacing: 0) {
            firstRow(line)
            if isExpanded {
                asksPanel(line)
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
    }

    private func summary(_ line: SetupBarAsksLine) -> SetupBarSummary {
        SetupBarSummary(count: count, countLabel: countLabel, asks: asks, notAsked: line.notAsked)
    }

    /// The tap that opens and closes the panel: the one line when closed, the heading
    /// and count when open, and a chevron either way.
    private func firstRow(_ line: SetupBarAsksLine) -> some View {
        let isExpanded = line.isExpanded.wrappedValue
        return Button { line.isExpanded.wrappedValue.toggle() } label: {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                if isExpanded {
                    expandedHeading(line.heading)
                } else {
                    collapsedLine(summary(line))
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
        .accessibilityLabel(summary(line).spoken(heading: line.heading))
        .accessibilityValue(line.disclosure.state(isExpanded: isExpanded))
        .accessibilityHint(line.disclosure.hint)
    }

    /// `≈ 1,400 words · Form · Tense`, then `· 2 not asked`. The line truncates; the note
    /// does not, so a student always sees that kinds were left out. A blocked setup's
    /// line is in `wrong`: it is why Start is off.
    private func collapsedLine(_ summary: SetupBarSummary) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        return HStack(alignment: .firstTextBaseline, spacing: Midad.space1) {
            lineText(summary)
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

    private func lineText(_ summary: SetupBarSummary) -> some View {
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
    private func expandedHeading(_ heading: String) -> some View {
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

    // CHOICE: the design's own 6pt between the panel's lines, not a spacing token.
    private func asksPanel(_ line: SetupBarAsksLine) -> some View {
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
            case .nothing(let reason):
                reasonLine(reason)
            }
            ForEach(line.retired.indices, id: \.self) { index in
                retiredLine(line.retired[index])
            }
        }
    }

    /// `Voice — only one voice reachable`: one paragraph, the label in the heavier weight.
    ///
    /// CHOICE: one paragraph, as the design sets it, so a long reason wraps under the
    /// label rather than hanging beside it.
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

#Preview("SetupBar · count on Start", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarCountOnStart.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · count on Start, nothing to ask", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarCountOnStartWithNothing.frame(width: 390).padding(.vertical, Midad.space6)
        .background(Midad.ground)
}

#Preview("SetupBar · asks line, closed", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAsking.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · asks line, open", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAskingOpen.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarCountOnStart.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("SetupBar · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarCountOnStart.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
