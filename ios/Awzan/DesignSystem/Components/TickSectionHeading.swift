// The heading row of a tick section: its title, its select-all, and the control that opens it.

import SwiftUI

/// `Kinds of verb     [✓] All  ⌃`, or `Charts     [✓] All   Customize ›`.
///
/// Used by: TickSection.
struct TickSectionHeading: View {
    let title: String
    let selectAll: TickSectionSelectAll?
    let opener: TickSectionOpener?
    let isExpanded: Bool

    /// The least a heading is high.
    ///
    /// Used by: the body; TickRow's row that leads somewhere, which stands in a heading's place.
    static let minHeight: CGFloat = 52

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        // The controls go under the title when they do not fit beside it.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Midad.space4) {
                titlePart
                controls
            }
            .padding(.vertical, Midad.space1)
            VStack(alignment: .leading, spacing: 0) {
                titlePart
                HStack(spacing: Midad.space4) { controls }
            }
            .padding(.vertical, Midad.space2)
            VStack(alignment: .leading, spacing: 0) {
                titlePart
                controls
            }
            .padding(.vertical, Midad.space2)
        }
        .frame(minHeight: Self.minHeight)
    }

    /// The title, which folds the section when a chevron does.
    @ViewBuilder private var titlePart: some View {
        if case .fold(let words, let toggle) = opener {
            Button { fold(toggle) } label: {
                titleText
                    .frame(maxWidth: .infinity, minHeight: Midad.tapTarget, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(.isHeader)
            .accessibilityValue(words.state(isExpanded: isExpanded))
            .accessibilityHint(words.hint)
        } else {
            titleText
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
        }
    }

    private var titleText: some View {
        Text(title.bidiIsolated)
            .typeStyle(.headline)
            .foregroundStyle(Midad.ink)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder private var controls: some View {
        if let selectAll {
            Button(action: selectAll.toggle) {
                HStack(spacing: Midad.space2) {
                    TickBox(isTicked: selectAll.isTicked, surface: .option)
                    Text(selectAll.label.bidiIsolated)
                        .typeStyle(.label)
                        .foregroundStyle(Midad.inkMuted)
                }
                .frame(minHeight: Midad.tapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // Several sections may each have one, so a screen reader hears which.
            .accessibilityLabel("\(title), \(selectAll.label)")
            .accessibilityAddTraits(selectAll.isTicked ? [.isToggle, .isSelected] : .isToggle)
        }
        switch opener {
        case .fold(_, let toggle):
            Button { fold(toggle) } label: {
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .typeStyle(.label)
                    .foregroundStyle(Midad.inkMuted)
                    .frame(minWidth: Midad.space6, minHeight: Midad.tapTarget, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // The title is the same button, and says whether the section is open.
            .accessibilityHidden(true)
        case .link(let label, let action):
            Button(action: action) {
                HStack(spacing: Midad.space1) {
                    Text(label.bidiIsolated)
                    Image(systemName: "chevron.right").imageScale(.small)
                }
                .typeStyle(.label)
                .foregroundStyle(Midad.selectLine)
                .frame(minHeight: Midad.tapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(label), \(title)")
        case nil:
            EmptyView()
        }
    }

    /// Folds as Practice's cards do.
    private func fold(_ toggle: () -> Void) {
        withAnimation(DisclosureCard<EmptyView>.motion(reduceMotion: reduceMotion)) { toggle() }
    }
}
