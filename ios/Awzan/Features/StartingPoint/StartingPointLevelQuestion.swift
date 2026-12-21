// Where are you in ṣarf? Three cards, one of which is picked.

import SarfQuiz
import SwiftUI

/// The wordmark, the question, a card for each level, and Continue, which is off until a
/// card is picked.
///
/// Used by: StartingPointScreen.
struct StartingPointLevelQuestion: View {
    let pickedLevel: StudentLevel?
    /// The Arabic word on a level's card; nil draws none.
    let word: (StudentLevel) -> String?
    let pick: (StudentLevel) -> Void
    let goOn: () -> Void
    /// What Back does; nil draws no Back.
    let goBack: (() -> Void)?

    @ScaledMetric(relativeTo: .largeTitle) private var wordmarkWidth: CGFloat = 156

    var body: some View {
        StartingPointPage(note: StartingPointWording.canChangeLater, button: StartingPointWording.continueButton,
                          isButtonOn: pickedLevel != nil, press: goOn, goBack: goBack) {
            Image(.abwabWordmark)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: wordmarkWidth)
                .accessibilityLabel(AppWording.name)
            Text(StartingPointWording.levelTitle)
                .typeStyle(.screenTitle)
                .foregroundStyle(Midad.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: Midad.space3) {
                ForEach(StudentLevel.allCases, id: \.self) { level in
                    LevelCard(level.term.english, arabic: word(level),
                              sentence: StartingPointWording.sentence(for: level),
                              isPicked: pickedLevel == level) { pick(level) }
                }
            }
        }
    }
}
