// The stats segment's most common mistakes, as cards: what was said against what it was, how often, a word it was made on and the tip.

import SwiftUI

/// The mistakes made most often, the first few as cards and the rest behind Show
/// all. A line says when there is none, when some questions couldn't be read, and
/// when only the latest questions were counted.
///
///     VOICE  maʿrūf → majhūl   14× of 38 voice mistakes   يُنْصَرُ …
///     DOER   she → she and you (m)   9× of 31 doer mistakes
///     Show all 12 mistakes
///
/// Used by: StatsSegment.
struct StatsMistakesSection: View {
    let cards: [StatsModel.MistakeCardEntry]
    /// Whether every card shows, or only the first few.
    let showsAll: Bool
    let showAll: () -> Void
    let emptyLine: String?
    let unreadableLine: String?
    let windowLine: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space1) {
            SectionLabel(StatsWording.mistakesHeading)
            VStack(alignment: .leading, spacing: Midad.space3) {
                ForEach(showsAll ? cards : Array(cards.prefix(StatsModel.mistakeCardsShownFirst))) { card in
                    MistakeCard(card.content)
                }
                if !showsAll && cards.count > StatsModel.mistakeCardsShownFirst {
                    Button(StatsWording.showAllMistakes(cards.count), action: showAll)
                        .buttonStyle(.midadQuiet)
                }
            }
            VStack(alignment: .leading, spacing: Midad.space1) {
                Hint(emptyLine)
                Hint(unreadableLine)
                Hint(windowLine)
            }
        }
    }
}
