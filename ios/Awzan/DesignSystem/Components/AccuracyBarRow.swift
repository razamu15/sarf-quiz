// One row of a breakdown: a label, a track filled to the accuracy, the percentage, and a chevron when it opens.

import SwiftUI

/// A label (English, with an optional Arabic word after it, and an optional muted detail
/// under it), a track in `fill` filled in `select` to the fraction, and the percentage.
/// With an action the whole row is a button, at least 44pt tall, and shows a chevron;
/// without one it is compact. A long label wraps to two
/// lines in its column, and the percentage and track stay lined up across a group. At the
/// accessibility text sizes the label stacks over the track, so neither is squeezed.
///
///     AccuracyBarRow(AccuracyBar(id: "form", label: "Form", fraction: 0.91, percentText: "91%"))
///
/// One element for a screen reader: the label, then the percentage and detail as its value.
///
/// Used by: AccuracyBarGroup, one per bar; the gallery's StatsComponentsBench; and
/// AccuracyBarTests.
public struct AccuracyBarRow: View {
    private let bar: AccuracyBar
    private let siblings: [AccuracyBar]
    private let action: (() -> Void)?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    /// A row on its own, as wide as its label and percentage need.
    public init(_ bar: AccuracyBar, action: (() -> Void)? = nil) {
        self.init(bar, alignedWith: [bar], action: action)
    }

    /// A row whose label and percentage columns are as wide as the widest of `siblings`, so
    /// the tracks of a stack of rows start and end together.
    ///
    /// Used by: AccuracyBarGroup.
    init(_ bar: AccuracyBar, alignedWith siblings: [AccuracyBar], action: (() -> Void)?) {
        self.bar = bar
        self.siblings = siblings
        self.action = action
    }

    /// The track's height.
    ///
    /// CHOICE: 8pt, as the mock-up draws it and as Meter's heavy weight is.
    ///
    /// Used by: the track; AccuracyBarTests.
    static var trackHeight: CGFloat { 8 }

    /// The least height of a row that opens: a full tap target.
    ///
    /// Used by: the face of a row with an action; AccuracyBarTests.
    static var tappableMinHeight: CGFloat { Midad.tapTarget }

    /// The least height of a row that only shows a number. A label of one line is
    /// shorter than this, so such a row is this tall; an Arabic word or a detail
    /// line makes it taller.
    ///
    /// CHOICE: 32pt, so with the group's 8pt gap a bar is 40pt from the next.
    ///
    /// Used by: the face of a row with no action; AccuracyBarTests.
    static var compactMinHeight: CGFloat { 32 }

    public var body: some View {
        Group {
            if let action {
                Button(action: action) { face(opens: true) }
                    .buttonStyle(.plain)
            } else {
                face(opens: false)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(bar.spokenLabel)
        .accessibilityValue([bar.percentText, bar.detail].compactMap { $0 }.joined(separator: ", "))
    }

    private func face(opens: Bool) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: Midad.space2) {
                    AccuracyBarLabel(bar, lineLimit: nil)
                    HStack(spacing: Midad.space3) {
                        track
                        percentColumn
                        chevron(opens)
                    }
                }
            } else {
                AccuracyBarRowLayout(spacing: Midad.space3) {
                    labelColumn
                    track
                    percentColumn
                    chevron(opens)
                }
            }
        }
        .frame(minHeight: opens ? Self.tappableMinHeight : Self.compactMinHeight)
        // CHOICE: the whole row takes the tap, not only its text.
        .contentShape(Rectangle())
        // The label runs English first, Arabic after; the percentage stays on the right.
        .environment(\.layoutDirection, .leftToRight)
    }

    /// The label, in a column as wide as the widest sibling's label: each sibling's label is
    /// laid out unseen, with no height, behind it to give the column its width.
    private var labelColumn: some View {
        ZStack(alignment: .leading) {
            ForEach(siblings) { AccuracyBarLabel($0).hidden().frame(height: 0) }
            AccuracyBarLabel(bar)
        }
    }

    /// The percentage, right-aligned in a column as wide as the widest sibling's.
    private var percentColumn: some View {
        ZStack(alignment: .trailing) {
            ForEach(siblings) { AccuracyBarPercent($0).hidden().frame(height: 0) }
            AccuracyBarPercent(bar)
        }
    }

    private var track: some View {
        Capsule()
            .fill(Midad.fill)
            .frame(height: Self.trackHeight)
            .frame(minWidth: 48, maxWidth: .infinity)
            .overlay(alignment: .leading) {
                GeometryReader { track in
                    Capsule()
                        .fill(Midad.select)
                        .frame(width: track.size.width * bar.fraction)
                }
            }
            // The percentage beside it says the same thing.
            .accessibilityHidden(true)
    }

    @ViewBuilder private func chevron(_ shown: Bool) -> some View {
        if shown {
            Image(systemName: "chevron.right")
                .font(.system(size: chevronSize, weight: .semibold))
                .foregroundStyle(Midad.inkFaint)
                .accessibilityHidden(true)
        }
    }
}

/// A bar's label: English, its Arabic after it on the same line, and the detail under. The
/// English wraps to `lineLimit` lines when its column is narrower than it.
///
/// Used by: AccuracyBarRow, drawn and, unseen, to size the label column.
struct AccuracyBarLabel: View {
    let bar: AccuracyBar
    let lineLimit: Int?

    /// - Parameter lineLimit: the most lines the English takes; nil for as many as it needs.
    init(_ bar: AccuracyBar, lineLimit: Int? = 2) {
        self.bar = bar
        self.lineLimit = lineLimit
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                Text(bar.label.bidiIsolated)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.ink)
                    .lineLimit(lineLimit)
                    // It takes the height its lines need, not the height it is offered.
                    .fixedSize(horizontal: false, vertical: true)
                if let arabic = bar.arabic {
                    Text(arabic.bidiIsolated)
                        .typeStyle(.arabicLabel)
                        .foregroundStyle(Midad.inkMuted)
                }
            }
            if let detail = bar.detail {
                Text(detail.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// A bar's percentage in tabular figures.
///
/// Used by: AccuracyBarRow, drawn and, unseen, to size the percentage column.
struct AccuracyBarPercent: View {
    let bar: AccuracyBar

    init(_ bar: AccuracyBar) { self.bar = bar }

    var body: some View {
        Text(bar.percentText.bidiIsolated)
            .typeStyle(.label)
            .monospacedDigit()
            .foregroundStyle(Midad.ink)
            .lineLimit(1)
    }
}
