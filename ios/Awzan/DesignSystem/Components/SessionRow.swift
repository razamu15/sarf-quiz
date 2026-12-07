// One past session in the History list: its name, when and how it was asked, and its score.

import SwiftUI

/// A row of a session list: a title, a muted line under it, the score at the right and a
/// chevron. The whole row takes the tap. A session this version cannot read is the quiet
/// variant: its title and line in muted ink, no score, no chevron and no tap.
///
///     SessionRow("Sound verbs", subtitle: "Today 21:30 · Break down the word", score: "4 of 5") { … }
///     SessionRow.unreadable("A session this version can't read", subtitle: "Kept in its place")
///
/// It is a row for a ListGroup, which draws the box and the hairlines between rows.
///
/// CHOICE: the two variants are two inits over one internal state, so an unreadable row
/// cannot carry a score or an action.
///
/// Used by: HistoryDaySection and HistoryQuestionListSection (History's session and
/// question rows), the gallery's StatsComponentsBench, and SessionRowTests.
public struct SessionRow: View {
    /// What the row is: a session that opens, or one that cannot be read.
    ///
    /// Used by: SessionRow's body; SessionRowTests, to check each init.
    enum Variant {
        case readable(score: String, action: () -> Void)
        case unreadable
    }

    private let title: String
    private let subtitle: String
    let variant: Variant

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var chevronSize: CGFloat = 14

    /// A session that opens.
    ///
    /// - Parameters:
    ///   - title: what was asked: `Sound verbs`.
    ///   - subtitle: when and how: `Today 21:30 · Break down the word`.
    ///   - score: as the screen words it: `4 of 5`.
    public init(_ title: String, subtitle: String, score: String, action: @escaping () -> Void) {
        self.title = title
        self.subtitle = subtitle
        self.variant = .readable(score: score, action: action)
    }

    private init(unreadableTitle title: String, subtitle: String) {
        self.title = title
        self.subtitle = subtitle
        self.variant = .unreadable
    }

    /// A session this version cannot read: it keeps its place in the list and opens nothing.
    public static func unreadable(_ title: String, subtitle: String) -> SessionRow {
        SessionRow(unreadableTitle: title, subtitle: subtitle)
    }

    public var body: some View {
        switch variant {
        case .readable(let score, let action):
            Button(action: action) { face(score: score) }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
        case .unreadable:
            face(score: nil)
                .accessibilityElement(children: .combine)
        }
    }

    private func face(score: String?) -> some View {
        let isUnreadable = score == nil
        let words = VStack(alignment: .leading, spacing: 2) {
            Text(title.bidiIsolated)
                .typeStyle(.headline)
                .foregroundStyle(isUnreadable ? Midad.inkMuted : Midad.ink)
            Text(subtitle.bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
        }
        let scoreText = score.map {
            Text($0.bidiIsolated)
                .typeStyle(.headline)
                .monospacedDigit()
                .foregroundStyle(Midad.ink)
        }
        return HStack(spacing: Midad.space3) {
            if dynamicTypeSize.isAccessibilitySize {
                // The score goes under the words, so neither is squeezed.
                VStack(alignment: .leading, spacing: Midad.space1) {
                    words
                    scoreText
                }
            } else {
                words
                Spacer(minLength: Midad.space2)
                scoreText
            }
            if !isUnreadable {
                if dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 0) }
                Image(systemName: "chevron.right")
                    .font(.system(size: chevronSize, weight: .semibold))
                    .foregroundStyle(Midad.inkFaint)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space2)
        .frame(maxWidth: .infinity, minHeight: ListRow.minHeight, alignment: .leading)
        // CHOICE: the whole row takes the tap, not only its text.
        .contentShape(Rectangle())
        // Words run English first, the score and chevron on the right.
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - Previews

#Preview("SessionRow · in a list, and one it cannot read", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.sessionsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
}

#Preview("SessionRow · Night", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.sessionsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .preferredColorScheme(.dark)
}

#Preview("SessionRow · largest text", traits: .sizeThatFitsLayout) {
    StatsComponentsBench.sessionsPage.frame(width: 360).padding(Midad.space4).background(Midad.ground)
        .environment(\.dynamicTypeSize, .accessibility5)
}
