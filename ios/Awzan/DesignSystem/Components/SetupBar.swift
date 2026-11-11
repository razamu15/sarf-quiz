// Practice's pinned bar: what this setup asks and how much of it there is, how many to play, and Start.

import SwiftUI

/// The consequences of a Practice setup, read top to bottom as one sentence: what it
/// asks (the count on the same line, each live kind ticked, each retired kind with its
/// reason), then how many to play, then Start. With nothing live, one line says so,
/// every kind gives its reason, and Start is disabled at its full size.
///
///     SetupBar(heading: "This setup asks", count: "≈ 1,400", countLabel: "words",
///              asks: .liveKinds(["Form", "Tense", "Who the doer can be"]),
///              retired: [RetiredQuestionKind("Voice", reason: "only one voice reachable")],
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
    private let lengthLabel: String
    private let lengths: [Segment<Length>]
    @Binding private var length: Length
    private let startLabel: String
    private let start: () -> Void

    /// - Parameters:
    ///   - heading: the panel's label: `This setup asks`.
    ///   - count: how much the pool holds, as the screen words it: `≈ 1,400`, `Nothing`.
    ///     CHOICE: the count and its label are words the screen passes, as on the chart
    ///     scope, so this formats no number.
    ///   - countLabel: the muted words after it: `words`, `questions`, `in scope`.
    ///   - asks: the live kinds, or the line printed when there are none.
    ///   - retired: the kinds not asked, each with its reason, in the rules' order.
    ///   - lengthLabel: the length row's label: `How many`.
    ///   - lengths: the lengths offered: 5, 10, 20, ∞.
    ///   - length: the one chosen; the screen owns it.
    ///   - startLabel: the button's label: `Start`.
    public init(
        heading: String,
        count: String,
        countLabel: String,
        asks: SetupBarAsks,
        retired: [RetiredQuestionKind],
        lengthLabel: String,
        lengths: [Segment<Length>],
        length: Binding<Length>,
        startLabel: String,
        start: @escaping () -> Void
    ) {
        if case .liveKinds(let labels) = asks {
            precondition(!labels.isEmpty, "A setup with no live kind asks .nothing, not .liveKinds([])")
        }
        self.heading = heading
        self.count = count
        self.countLabel = countLabel
        self.asks = asks
        self.retired = retired
        self.lengthLabel = lengthLabel
        self.lengths = lengths
        self._length = length
        self.startLabel = startLabel
        self.start = start
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            asksPanel
            // The length sits apart from the panel above it, under a hairline.
            HStack(spacing: Midad.space3) {
                SectionLabel(lengthLabel).fixedSize()
                Spacer(minLength: 0)
                SegmentedRow(lengths, selection: $length, size: .small)
            }
            .padding(.top, Midad.space3)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(Midad.line)
                    .frame(height: 1)
            }
            Button(startLabel, action: start)
                .buttonStyle(.midadPrimary)
                .disabled(!asks.canStart)
        }
        .padding(Midad.space4)
        .frame(maxWidth: .infinity, alignment: .leading)
        // CHOICE: no border and no radius: the bar spans the screen above the tab bar.
        // The setup bar preview's border belongs to its demo frame.
        .background(Midad.raised)
        .midadShadow(.sheet, in: Rectangle())
        .environment(\.layoutDirection, .leftToRight)
    }

    // CHOICE: the design's own 6pt between the panel's lines, not a spacing token.
    private var asksPanel: some View {
        VStack(alignment: .leading, spacing: 6) {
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
                .accessibilityElement(children: .combine)
            }
            switch asks {
            case .liveKinds(let labels):
                // CHOICE: each live kind is a ticked pill. The design's panel ticks plain
                // labels instead, on one left edge with the reasons.
                FlowLayout(spacing: 6, lineSpacing: 6) {
                    ForEach(labels, id: \.self) { label in
                        Pill(label, isTicked: true)
                    }
                }
            case .nothing(let line):
                // CHOICE: in `wrong`, as the design has it: the setup cannot start.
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
    /// Used by: the asks panel, once for each retired kind.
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

#Preview("SetupBar · asking three kinds", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarAsking.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · one kind left", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.setupBarNarrowed.frame(width: 390).padding(.vertical, Midad.space6).background(Midad.ground)
}

#Preview("SetupBar · nothing to ask", traits: .sizeThatFitsLayout) {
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
