// The Practice screen's three cards: all three are always drawn, and the charts card is unavailable, with its reason, for a derived noun quiz and keeps its choices.

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeScreenCardsTests {
    // CHOICE: the cards are found in the screen's body by the availability they hold,
    // never by a private field's name.
    private func availabilities(of model: PracticeModel) -> [DisclosureAvailability] {
        let screen = PracticeScreen(model: model, showsWhatASetupAsks: { false }, doerRowName: { .pronoun },
                                  openQuiz: { _, _ in .gaveNoQuestion })
        return StoredValues.all(DisclosureAvailability.self, in: screen.body)
    }

    /// Every kind of question draws three cards, in order. Derived nouns turns the
    /// charts card off with its reason; the rest leave it on.
    @Test(arguments: QuizType.allCases)
    func theChartsCardIsDrawnForEveryKindAndOffOnlyForDerivedNouns(_ quizType: QuizType) async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.choose(quizType)
        let cards = availabilities(of: model)
        try #require(cards.count == 3)
        #expect(cards[0] == .available && cards[1] == .available)
        if quizType == .derived {
            #expect(cards[2] == .unavailable(reason: "Charts do not apply to derived nouns."))
        } else {
            #expect(cards[2] == .available)
        }
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    /// Going to derived nouns and back leaves the chart choices as they were and
    /// brings the card back on.
    @Test func theChartChoicesComeBackWithTheCard() async throws {
        let rig = try PracticeRig()
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.amr)
        model.toggle(Voice.majhul)
        let chosen = (model.draft.tenses, model.draft.voices, model.draft.moods)
        model.choose(.derived)
        #expect(availabilities(of: model)[2] != .available)
        #expect((model.draft.tenses, model.draft.voices, model.draft.moods) == chosen)
        model.choose(.identify)
        #expect(availabilities(of: model)[2] == .available)
        #expect((model.draft.tenses, model.draft.voices, model.draft.moods) == chosen)
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
