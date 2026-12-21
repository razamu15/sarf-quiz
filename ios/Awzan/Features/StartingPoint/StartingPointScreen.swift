// The coverage questions: where the student is in ṣarf, and what they have covered.

import SarfQuiz
import SwiftData
import SwiftUI

/// The level question, then the list it fills in; or the list alone, opened from the app.
///
///     Where are you in ṣarf?  →  Continue  →  What have you covered?  →  Start
///
/// Used by: RootView, over every tab while the app model's coverage visit is up.
struct StartingPointScreen: View {
    @State private var model: StartingPointModel
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(app: AppModel, visit: CoverageVisit) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        self.init(model: app.makeStartingPointModel(for: visit))
    }

    /// Used by: init(app:visit:), the previews.
    init(model: StartingPointModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        ZStack {
            Midad.ground.ignoresSafeArea()
            switch model.step {
            case .levelQuestion:
                StartingPointLevelQuestion(
                    pickedLevel: model.pickedLevel, word: model.words.word(for:), pick: model.pick,
                    goOn: { move(model.continueToList) }, goBack: back)
                    .transition(.opacity)
            case .list(let list):
                StartingPointCoverageList(
                    list: list, words: model.words, change: model.change,
                    coverMore: { move(model.coverMore) },
                    chooseDifferentStartingPoint: { move(model.chooseDifferentStartingPoint) },
                    finish: model.finish, goBack: back)
                    // Each list starts at its own top.
                    .id(list.purpose)
                    .transition(.opacity)
            }
        }
    }

    /// What Back does; nil where there is nothing to go back to.
    private var back: (() -> Void)? {
        model.canGoBack ? { move(model.goBack) } : nil
    }

    /// Goes to another step, fading unless Reduce Motion is on.
    private func move(_ change: () -> Void) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) { change() }
    }
}

#if DEBUG
@MainActor private func previewModel(_ level: StudentLevel?) -> StartingPointModel {
    let app = try! AppModel.load(historyStore: ModelConfiguration(isStoredInMemoryOnly: true))
    let model = app.makeStartingPointModel(for: .firstLaunch)
    if let level {
        model.pick(level)
        model.continueToList()
    }
    return model
}

#Preview("StartingPointScreen · level question") { StartingPointScreen(model: previewModel(nil)) }

#Preview("StartingPointScreen · beginner") { StartingPointScreen(model: previewModel(.beginner)) }

#Preview("StartingPointScreen · intermediate, Night") {
    StartingPointScreen(model: previewModel(.intermediate)).preferredColorScheme(.dark)
}

#Preview("StartingPointScreen · advanced, largest text") {
    StartingPointScreen(model: previewModel(.advanced)).environment(\.dynamicTypeSize, .accessibility5)
}
#endif
