// The beginner's list: the past and the present as big cards, and the verbs they start on.

import SarfQuiz
import SwiftUI

/// The past and The present, each with its first three words and a tick, then a card saying
/// that the verbs are the common ones.
///
/// Used by: StartingPointCoverageList.
struct StartingPointFirstTables: View {
    let list: CoverageList
    let tables: CoverageExamples
    let change: ((inout CoverageList) -> Void) -> Void

    var body: some View {
        ForEach(CoverageList.firstTables, id: \.self) { table in
            TopicCard(table.term.english, termLatin: table.latinName, termArabic: table.term.arabic,
                      words: tables.words(for: table),
                      accessory: .tick(isTicked: list.coverage.tables.contains(table)) {
                          change { $0.toggle(table) }
                      })
        }
        VStack(alignment: .leading, spacing: Midad.space2) {
            Text(StartingPointWording.verbsCard)
                .typeStyle(.headline)
                .foregroundStyle(Midad.ink)
                .accessibilityAddTraits(.isHeader)
            Pill(StartingPointWording.commonVerbs,
                 arabic: tables.commonVerbs.isEmpty ? nil : tables.commonVerbs.joined(separator: " "))
        }
        .padding(Midad.space4)
        .outlinedCardSurface(isPicked: false)
    }
}
