// One tappable row of a list group: a title, a line under it and a chevron; or an icon, a title and a chevron.

import SwiftUI

/// A row that leads somewhere, in one of two kinds. A described row has a title and a
/// muted line of description under it. A one-line row has an icon on a tile and a title. Both end in a chevron, and the
/// whole row takes the tap.
///
///     ListRow("Default quiz length", subtitle: "15") { … }
///     ListRow("Look up a verb", systemImage: "tablecells") { … }
///
/// Used by: More's Licences, Debug and Stats and history rows (described), HomeDestinationsSection
/// (Home's one-line rows to Practice, Tables and Stats, inside a ListGroup), the gallery's
/// PracticeHomeBench, and ListRowTests and ListGroupTests.
public struct ListRow: View {
    private let title: String
    /// The icon's SF Symbol name; nil for a described row.
    private let systemImage: String?
    /// The line under the title; nil for a one-line row.
    private let subtitle: String?
    private let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    /// A described row: the title, and one line about it under it.
    ///
    /// - Parameters:
    ///   - title: what the row is: `Default quiz length`.
    ///   - subtitle: one line about it: `15`.
    // CHOICE: a described row's subtitle is required, as every row on More has a line under it.
    public init(_ title: String, subtitle: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = nil
        self.subtitle = subtitle
        self.action = action
    }

    /// A one-line row: an icon on a tile, the title, and nothing under it.
    ///
    /// - Parameters:
    ///   - title: where the row leads: `Look up a verb`.
    ///   - systemImage: the SF Symbol drawn on the tile: `tablecells`.
    public init(_ title: String, systemImage: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.subtitle = nil
        self.action = action
    }

    /// The least a row is high.
    ///
    /// CHOICE: the design's 64pt row, taller than the 44pt a tap needs, so a title and
    /// its line sit with room around them. A one-line row keeps it too.
    ///
    /// Used by: ListRow's body; ListRowTests.
    static var minHeight: CGFloat { 64 }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Midad.space3) {
                if let systemImage {
                    // CHOICE: the tile stops growing at the largest non-accessibility size, so at the
                    // accessibility sizes the room goes to the title.
                    ListRowIconTile(systemImage: systemImage)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title.bidiIsolated)
                        .typeStyle(.headline)
                        .foregroundStyle(Midad.ink)
                    if let subtitle {
                        Text(subtitle.bidiIsolated)
                            // CHOICE: `caption` (12/500), the nearest style; the design sets
                            // the line at 13/18 regular, which no style holds.
                            .typeStyle(.caption)
                            .foregroundStyle(Midad.inkMuted)
                    }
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
        // The icon stays on the left and the chevron on the right.
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
    }
}

/// A one-line row's icon on its tile: `tablecells` on a 38pt square.
///
/// Used by: ListRow's one-line kind.
private struct ListRowIconTile: View {
    let systemImage: String

    @ScaledMetric(relativeTo: .body) private var tileSize: CGFloat = 38
    @ScaledMetric(relativeTo: .body) private var iconSize: CGFloat = 20

    var body: some View {
        Image(systemName: systemImage)
            // CHOICE: the design's 38pt tile and 22pt icon; a symbol at 20 fills the same box.
            .font(.system(size: iconSize, weight: .regular))
            .foregroundStyle(Midad.ink)
            .frame(width: tileSize, height: tileSize)
            .background(Midad.fill, in: RoundedRectangle(cornerRadius: Midad.radiusSm, style: .continuous))
            .accessibilityHidden(true)
    }
}

// MARK: - Previews

#Preview("ListRow · described", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.describedRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ListRow · Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.describedRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ListRow · largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.describedRows.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}

#Preview("ListRow · one line, with an icon", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.homeDestinations.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("ListRow · one line, Night", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.homeDestinations.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("ListRow · one line, largest text", traits: .sizeThatFitsLayout) {
    PracticeHomeBench.homeDestinations.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
