// One tappable row of a list group: a title with an optional Arabic name, a line under it, and a chevron.

import SwiftUI

/// A row that leads somewhere: a title, its Arabic in its own slot when it has one, a
/// muted line of description under it, and a chevron. The whole row takes the tap.
///
///     ListRow("Sound verbs", arabic: "سَالِم", subtitle: "No weak letters — the foundation.") { … }
///
/// Used by: More's Licences, Debug and Stats and history rows, HomeDrillListSection (Home's other
/// drills, inside a ListGroup), the gallery's PracticeHomeBench, and ListRowTests
/// and ListGroupTests.
public struct ListRow: View {
    private let title: String
    private let arabic: String?
    private let subtitle: String
    private let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    /// - Parameters:
    ///   - title: what the row is: `Sound verbs`.
    ///   - arabic: its Arabic name, if it has one: `سَالِم`.
    ///   - subtitle: one line about it: `No weak letters — the foundation.`
    // CHOICE: the subtitle is required, as every row on Home and More has a line under it.
    public init(_ title: String, arabic: String? = nil, subtitle: String, action: @escaping () -> Void) {
        self.title = title
        self.arabic = arabic
        self.subtitle = subtitle
        self.action = action
    }

    /// The least a row is high.
    ///
    /// CHOICE: the design's 64pt row, taller than the 44pt a tap needs, so a title and
    /// its line sit with room around them.
    ///
    /// Used by: ListRow's body; ListRowTests.
    static var minHeight: CGFloat { 64 }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Midad.space3) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                        Text(title.bidiIsolated)
                            .typeStyle(.headline)
                            .foregroundStyle(Midad.ink)
                        if let arabic {
                            Text(arabic.bidiIsolated)
                                // CHOICE: `arabicBody` (21/36); the design sets it at
                                // 21/30, which no style holds.
                                .typeStyle(.arabicBody)
                                .foregroundStyle(Midad.inkMuted)
                        }
                    }
                    Text(subtitle.bidiIsolated)
                        // CHOICE: `caption` (12/500), the nearest style; the design sets
                        // the line at 13/18 regular, which no style holds.
                        .typeStyle(.caption)
                        .foregroundStyle(Midad.inkMuted)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .foregroundStyle(Midad.inkFaint)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.vertical, Midad.space2)
            .frame(minHeight: Self.minHeight)
            // CHOICE: the whole row takes the tap, not only its text.
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // The title runs English first, Arabic after; the chevron stays on the right.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Previews

#Preview("ListRow · with Arabic, without", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.otherDrills.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ListRow · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.otherDrills.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ListRow · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.otherDrills.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
