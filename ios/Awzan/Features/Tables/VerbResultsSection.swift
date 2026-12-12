// The list of verbs under the search field.

import SwiftUI

/// The search's rows, with a line above them when only starters are listed and a line
/// under them when the matches were cut short; or a line saying nothing matched.
/// Tapping a row chooses that verb.
///
///     Search by root letters or meaning to find any of 3,012 verbs.
///     [ نَصَرَ يَنْصُرُ ] … eight starters
///
///     [ 50 rows ]
///     Showing 50 of 812 matches. Type more to narrow it.
///
/// Used by: the Tables screen, while searching; the comparison's editor, for the
/// right verb.
struct VerbResultsSection: View {
    let listing: TablesSearchListing
    /// What was typed, for the line when nothing matches.
    let query: String
    let choose: (TablesModel.SearchResult) -> Void

    var body: some View {
        if listing.rows.isEmpty {
            Text(TablesCopy.nothingMatches(query).bidiIsolated)
                .typeStyle(.caption)
                .foregroundStyle(Midad.inkMuted)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: Midad.space3) {
                if case .starters(let searchableCount) = listing.remainder {
                    line(TablesCopy.searchInstruction(verbCount: searchableCount))
                }
                rows
                if case .cut(let shown, let matched) = listing.remainder {
                    line(TablesCopy.showingFirstMatches(shown: shown, of: matched))
                }
            }
        }
    }

    private func line(_ text: String) -> some View {
        Text(text)
            .typeStyle(.caption)
            .foregroundStyle(Midad.inkMuted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var rows: some View {
        VStack(spacing: 0) {
            ForEach(Array(listing.rows.enumerated()), id: \.element.id) { index, result in
                Row(result: result) { choose(result) }
                if index < listing.rows.count - 1 {
                    Divider().overlay(Midad.line)
                }
            }
        }
        .background(Midad.raised)
        .overlay(
            RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous)
                .strokeBorder(Midad.line, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Midad.radiusMd, style: .continuous))
    }

    private struct Row: View {
        let result: TablesModel.SearchResult
        let action: () -> Void

        var body: some View {
            Button(action: action) {
                HStack(spacing: Midad.space3) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(result.title.bidiIsolated)
                            .typeStyle(.arabicTitle)
                            .foregroundStyle(Midad.ink)
                            .lineLimit(1)
                        Text(result.subtitle.bidiIsolated)
                            .typeStyle(.caption)
                            .foregroundStyle(Midad.inkMuted)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Midad.inkFaint)
                }
                .padding(.horizontal, Midad.space4)
                .padding(.vertical, Midad.space2)
                .frame(minHeight: Midad.tapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
        }
    }
}

#if DEBUG
#Preview("VerbResultsSection · starters, cut, matches, none", traits: .sizeThatFitsLayout) {
    VStack(spacing: Midad.space4) {
        VerbResultsSection(listing: TablesModel.preview().searchListing(matching: ""), query: "") { _ in }
        VerbResultsSection(listing: TablesModel.preview().searchListing(matching: "a"), query: "a") { _ in }
        VerbResultsSection(listing: TablesModel.preview().searchListing(matching: "triumph"), query: "triumph") { _ in }
        VerbResultsSection(listing: TablesSearchListing(rows: [], remainder: .complete), query: "zzzz") { _ in }
    }
    .padding(Midad.space4)
    .background(Midad.ground)
}
#endif
