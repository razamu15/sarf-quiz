// One missed row explained: its name, the picks beside what is right or the list of right answers, and its tip.

import SwiftUI

/// Why one parse row was missed, with no card or buttons round it.
///
///     Voice
///     [You picked maʿrūf يَكْتُبُ] [It is majhūl يُكْتَبُ]
///     💡 A ḍamma on the prefix means majhūl. …
///
/// With no tip there is no tip line.
///
/// Used by: WhyCard, over its buttons; AnswerSheetMistakesPane, for a card with one mistake.
struct WhyCardExplanation: View {
    /// The row's name: `Voice`.
    let title: String
    let contents: WhyCardContents
    let tip: TipLine?

    @ScaledMetric(relativeTo: .body) private var lightbulbSize: CGFloat = 15

    var body: some View {
        VStack(alignment: .leading, spacing: Midad.space4) {
            switch contents {
            case .pickedAgainstRight(let pickedHead, let picked, let rightHead, let right, let words):
                titleText
                WhySideBySide(pickedHead: pickedHead, picked: picked, rightHead: rightHead, right: right, words: words)
            case .rightAnswers(let found, let answers):
                VStack(alignment: .leading, spacing: Midad.space1) {
                    titleText
                    Text(found)
                        .typeStyle(.body)
                        .foregroundStyle(Midad.inkMuted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                WhyRightAnswers(answers)
            }
            if let tip {
                HStack(alignment: .firstTextBaseline, spacing: Midad.space2) {
                    Image(systemName: "lightbulb")
                        .font(.system(size: lightbulbSize))
                        .foregroundStyle(Midad.inkMuted)
                        .accessibilityHidden(true)
                    TipLineText(tip)
                }
            }
        }
    }

    private var titleText: some View {
        Text(title.bidiIsolated)
            .typeStyle(.verdict)
            .foregroundStyle(Midad.ink)
            .accessibilityAddTraits(.isHeader)
    }
}
