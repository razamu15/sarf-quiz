// The card of one topic that is not covered yet, with its words and its Add.

import SarfCore
import SarfQuiz
import SwiftUI

/// A table with its first three words, a kind of verb with three of its verbs, or a form
/// with its pattern.
///
///     The present   muḍāriʿ مُضَارِع   [Add]        Form II   فَعَّلَ   [Add]
///     يَكْتُبُ يَكْتُبَانِ يَكْتُبُونَ
///
/// Used by: NotCoveredYetSheet.
struct NotCoveredYetCard: View {
    let item: NotCoveredYetItem
    let examples: CoverageExamples
    let add: () -> Void

    var body: some View {
        switch item {
        case .table(let table):
            card(termLatin: table.latinName, termArabic: table.term.arabic, words: examples.words(for: table))
        case .allSoundVerbs:
            card(termLatin: nil, termArabic: VerbTypeGroup.salim.term.arabic, words: examples.words(for: .salim))
        case .verbTypeGroup(let group):
            card(termLatin: nil, termArabic: group.term.arabic, words: examples.words(for: group))
        case .form(let form):
            card(termLatin: nil, termArabic: form.term.arabic, words: [])
        }
    }

    private func card(termLatin: String?, termArabic: String, words: [String]) -> some View {
        TopicCard(NotCoveredYetWording.name(item), termLatin: termLatin, termArabic: termArabic, words: words,
                  accessory: .add(label: NotCoveredYetWording.add, action: add))
    }
}
