// The Practice screen's three cards: all three are always drawn and always open; the third holds the chart axes, or the derived noun kinds for a derived noun quiz, and the draft keeps both sets of choices.

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeScreenCardsTests {
    private func screen(of model: PracticeModel, showsWhatASetupAsks: Bool = false) -> PracticeScreen {
        PracticeScreen(model: model, showsWhatASetupAsks: { showsWhatASetupAsks }, doerRowName: { .pronoun },
                       openQuiz: { _, _ in .gaveNoQuestion })
    }

    /// Every kind of question draws three cards, in order, each titled by the draft.
    @Test(arguments: QuizType.allCases)
    func everyKindDrawsThreeCards(_ quizType: QuizType) async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.choose(quizType)
        let titles = PracticeCard.allCases.map { PracticeWording.title(of: $0, for: model.draft) }
        #expect(titles == ["What kind of question", "Which verbs", quizType == .derived ? "Which derived nouns" : "Which charts"])
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// The screen holds one card open, whichever it is: no card is ever greyed out.
    @Test func theThirdCardOpensForEveryKind() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        for quizType in QuizType.allCases {
            model.choose(quizType)
            #expect(PracticeCard.open(afterTapping: .charts, whileOpen: nil) == .charts, "\(quizType)")
        }
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// Going to derived nouns and back leaves the chart choices as they were, and the kinds chosen on the way
    /// are kept for the next visit.
    @Test func bothSetsOfChoicesComeBack() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.amr)
        model.toggle(Voice.majhul)
        let chosen = (model.draft.tenses, model.draft.voices, model.draft.moods)
        model.choose(.derived)
        model.toggle(DerivedNounType.ismMaful)
        #expect((model.draft.tenses, model.draft.voices, model.draft.moods) == chosen)
        model.choose(.identify)
        #expect((model.draft.tenses, model.draft.voices, model.draft.moods) == chosen)
        #expect(model.draft.derivedNounTypes == [.ismFail, .masdar, .ismZarf, .ismAla])
        model.choose(.derived)
        #expect(PracticeCardAnswers.thirdCard(model.draft).map(\.english) == ["ism fāʿil", "maṣdar", "ism ẓarf", "ism āla"])
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// The derived noun chips reach the draft through the screen's third card.
    @Test func theDerivedNounChipsToggleTheDraft() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.choose(.derived)
        let chips = PracticeDerivedNounTypeSection.chips(model.draft, toggle: model.toggle)
        chips[2].action()
        #expect(model.draft.derivedNounTypes == [.ismFail, .ismMaful, .ismZarf, .ismAla])
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// The ? button is in the title row only while the setting is on, and is disabled until a count has landed.
    @Test func theQuestionMarkButtonFollowsTheSettingAndTheFirstCount() throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        let on = StoredValues.all(PracticeSetupAsksButton.self, in: screen(of: model, showsWhatASetupAsks: true).body)
        let off = StoredValues.all(PracticeSetupAsksButton.self, in: screen(of: model, showsWhatASetupAsks: false).body)
        #expect(on.count == 1)
        #expect(on.first?.isEnabled == (model.counted != nil))
        #expect(model.counted != nil)
        #expect(off.isEmpty)
    }
}
