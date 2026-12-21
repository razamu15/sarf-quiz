// One row of a list of ticks: a tick box, a name and an Arabic word; or a name, a value and a chevron.

import SwiftUI

/// A row in one of three kinds: one the student ticks, one that is always in, and one
/// that leads to another list. The whole row takes the tap.
///
///     [✓] Sound                    سَالِم    TickRow("Sound", detail: nil, trailing: .arabic("سَالِم"), isTicked: true) { … }
///     [✓] The past              Included    TickRow(included: "The past", detail: nil, trailing: .note("Included"))
///     Forms  Form I                    ›    TickRow("Forms", value: "Form I") { … }
///
/// It has no side padding of its own: the TickSection that holds it has.
///
/// Used by: the coverage list's charts, kinds of verb and forms; the gallery's
/// CoverageComponentsBench; TickRowTests.
public struct TickRow: View {
    private enum Content {
        case ticking(detail: String?, trailing: TickRowTrailing?, isTicked: Bool, toggle: () -> Void)
        case included(detail: String?, trailing: TickRowTrailing?)
        case leading(value: String, open: () -> Void)
    }

    private let name: String
    private let content: Content

    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    /// A row the student ticks and unticks.
    ///
    /// - Parameters:
    ///   - detail: a small line under the name, `with iʿrāb`; nil draws none.
    ///   - trailing: the word at the far end; nil draws none.
    public init(
        _ name: String,
        detail: String?,
        trailing: TickRowTrailing?,
        isTicked: Bool,
        toggle: @escaping () -> Void
    ) {
        self.name = name
        self.content = .ticking(detail: detail, trailing: trailing, isTicked: isTicked, toggle: toggle)
    }

    /// A row that is always in: its tick is muted and it takes no tap. Say so in
    /// `trailing`, as a screen reader hears nothing of the tick.
    public init(included name: String, detail: String?, trailing: TickRowTrailing?) {
        self.name = name
        self.content = .included(detail: detail, trailing: trailing)
    }

    /// A row that leads to a list of its own: its name, what is chosen there, and a chevron.
    public init(_ name: String, value: String, open: @escaping () -> Void) {
        self.name = name
        self.content = .leading(value: value, open: open)
    }

    public var body: some View {
        Group {
            switch content {
            case .ticking(let detail, let trailing, let isTicked, let toggle):
                Button(action: toggle) {
                    tickFace(detail: detail, trailing: trailing, ink: Midad.ink) {
                        TickBox(isTicked: isTicked, surface: .option)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isTicked ? [.isToggle, .isSelected] : .isToggle)
            case .included(let detail, let trailing):
                tickFace(detail: detail, trailing: trailing, ink: Midad.inkMuted) { IncludedTick() }
                    .accessibilityElement(children: .combine)
            case .leading(let value, let open):
                Button(action: open) { leadingFace(value: value) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(name)
                    .accessibilityValue(value)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func tickFace(
        detail: String?,
        trailing: TickRowTrailing?,
        ink: Color,
        @ViewBuilder tick: () -> some View
    ) -> some View {
        HStack(spacing: Midad.space2) {
            tick()
            // The far word goes under the name when the two do not fit on one line.
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Midad.space2) {
                    names(detail: detail, ink: ink)
                    Spacer(minLength: 0)
                    trailingWord(trailing)
                }
                VStack(alignment: .leading, spacing: 0) {
                    names(detail: detail, ink: ink)
                    trailingWord(trailing)
                }
                .padding(.vertical, Midad.space2)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(minHeight: Midad.tapTarget)
        .contentShape(Rectangle())
    }

    private func names(detail: String?, ink: Color) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name.bidiIsolated)
                .typeStyle(.body)
                .foregroundStyle(ink)
            if let detail {
                Text(detail.bidiIsolated)
                    .typeStyle(.caption)
                    .foregroundStyle(Midad.inkMuted)
                    .padding(.bottom, Midad.space1)
            }
        }
        .padding(.top, detail == nil ? 0 : Midad.space1)
        .multilineTextAlignment(.leading)
    }

    @ViewBuilder private func trailingWord(_ trailing: TickRowTrailing?) -> some View {
        switch trailing {
        case .arabic(let word):
            Text(word.bidiIsolated)
                .typeStyle(.arabicBody)
                .foregroundStyle(Midad.inkMuted)
                .fixedSize()
        case .note(let word):
            Text(word.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        case nil:
            EmptyView()
        }
    }

    private func leadingFace(value: String) -> some View {
        HStack(spacing: Midad.space2) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) { nameAndValue(value) }
                VStack(alignment: .leading, spacing: 0) { nameAndValue(value) }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.system(size: chevronSize, weight: .semibold))
                .foregroundStyle(Midad.inkFaint)
                .accessibilityHidden(true)
        }
        .padding(.vertical, Midad.space1)
        // As high as a section's heading, whose place it takes.
        .frame(minHeight: TickSectionHeading.minHeight)
        .contentShape(Rectangle())
    }

    @ViewBuilder private func nameAndValue(_ value: String) -> some View {
        Text(name.bidiIsolated)
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
        Text(value.bidiIsolated)
            .typeStyle(.body)
            .foregroundStyle(Midad.inkMuted)
    }
}

// MARK: - Previews

#Preview("TickRow", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("TickRow · Night", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("TickRow · largest text", traits: .sizeThatFitsLayout) {
    CoverageComponentsBench.tickRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
