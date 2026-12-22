// A bordered card of tick rows under a heading, which may select them all and fold them away.

import SwiftUI

/// One group of a list of ticks. Open, its rows sit under the heading; closed, an
/// optional line sums them up. The screen owns which sections are open.
///
///     Kinds of verb                 [✓] All   ⌃
///     ─────────────────────────────────────────
///     [✓] Sound                           سَالِم
///     [✓] Doubled                       مُضَاعَف
///
///     TickSection("Kinds of verb", selectAll: TickSectionSelectAll("All", isTicked: true) { … },
///                 opener: .fold(words: words) { … }, summary: nil, isExpanded: true, layout: .list) {
///         TickRow("Sound", detail: nil, trailing: .arabic("سَالِم"), isTicked: true) { … }
///         TickRow("Doubled", detail: nil, trailing: .arabic("مُضَاعَف"), isTicked: true) { … }
///     }
///
/// Used by: the coverage list's three sections; the gallery's CoverageComponentsBench;
/// TickSectionTests.
public struct TickSection<Rows: View>: View {
    private let heading: TickSectionHeading?
    private let summary: String?
    private let isExpanded: Bool
    private let layout: TickSectionLayout
    private let rows: Rows

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// - Parameters:
    ///   - selectAll: the heading's `All` tick; nil draws none.
    ///   - opener: the heading's chevron or link; nil draws none.
    ///   - summary: one line shown in the rows' place while closed,
    ///     `Past · Present · Command · Passive`; nil draws none.
    ///   - isExpanded: whether the rows show; true for a section that never folds.
    public init(
        _ title: String,
        selectAll: TickSectionSelectAll?,
        opener: TickSectionOpener?,
        summary: String?,
        isExpanded: Bool,
        layout: TickSectionLayout,
        @ViewBuilder rows: () -> Rows
    ) {
        self.heading = TickSectionHeading(title: title, selectAll: selectAll, opener: opener, isExpanded: isExpanded)
        self.summary = summary
        self.isExpanded = isExpanded
        self.layout = layout
        self.rows = rows()
    }

    /// The same card with no heading, for a row that stands alone: `Forms  Form I  ›`.
    public init(@ViewBuilder rows: () -> Rows) {
        self.heading = nil
        self.summary = nil
        self.isExpanded = true
        self.layout = .list
        self.rows = rows()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let heading {
                heading
            }
            if isExpanded {
                if heading != nil {
                    hairline
                }
                laidOutRows
                    .transition(.opacity)
            } else if let summary {
                hairline
                Text(summary.leftToRightLine)
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, Midad.space2)
                    .frame(minHeight: Midad.tapTarget)
                    .transition(.opacity)
            }
        }
        .padding(.horizontal, Midad.space4)
        .outlinedCardSurface(isPicked: false)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder private var laidOutRows: some View {
        if layout == .twoColumns, !dynamicTypeSize.isAccessibilitySize {
            twoColumns
        } else {
            list
        }
    }

    private var list: some View {
        VStack(spacing: 0) {
            Group(subviews: rows) { subviews in
                ForEach(subviews) { row in
                    row
                    if row.id != subviews.last?.id {
                        hairline
                    }
                }
            }
        }
    }

    private var twoColumns: some View {
        VStack(spacing: 0) {
            Group(subviews: rows) { subviews in
                ForEach(Array(stride(from: 0, to: subviews.count, by: 2)), id: \.self) { index in
                    HStack(spacing: Midad.space5) {
                        subviews[index].frame(maxWidth: .infinity)
                        // An odd last row keeps to its own half.
                        Group {
                            if index + 1 < subviews.count {
                                subviews[index + 1]
                            } else {
                                Color.clear.frame(height: 0)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .padding(.vertical, Midad.space1)
    }

    private var hairline: some View {
        Rectangle()
            .fill(Midad.line)
            .frame(height: 1)
    }
}

// MARK: - Previews

#Preview("TickSection", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickSections.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("TickSection · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickSections.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("TickSection · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickSections.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
