// Results' vocabulary: each word the session asked about, beside its reading, a rule between rows.

import SwiftUI

/// The words the session asked about, each written word once, in the order
/// first asked: the Arabic at left, its reading at right. The screen leaves the
/// section out when no word has a reading.
///
///     Vocabulary from this session
///     شَرِبَتْ          “she drank”
///     لَمْ يُعَلِّمَا     “they two (m) did not teach”
///
/// Used by: the Results screen, under By question.
struct ResultsVocabularySection: View {
    let entries: [ResultsModel.VocabularyEntry]

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            SectionLabel(ResultsCopy.vocabulary)
            VStack(spacing: 0) {
                ForEach(Array(entries.enumerated()), id: \.offset) { index, entry in
                    row(entry)
                        .overlay(alignment: .bottom) {
                            // A rule under every row but the last.
                            if index < entries.count - 1 {
                                Rectangle().fill(Midad.line).frame(height: 1)
                            }
                        }
                }
            }
        }
    }

    /// One word and its reading, the word at left whichever way the page reads.
    ///
    /// Used by: the body, for each entry.
    private func row(_ entry: ResultsModel.VocabularyEntry) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Midad.space3) {
            Text(entry.word.bidiIsolated)
                .typeStyle(.arabicCell)
                .foregroundStyle(Midad.ink)
                .fixedSize()
            Spacer(minLength: 0)
            Text(entry.readingLine.bidiIsolated)
                .typeStyle(.gloss)
                .foregroundStyle(Midad.inkMuted)
                .multilineTextAlignment(.trailing)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, Midad.space1)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .combine)
    }
}
