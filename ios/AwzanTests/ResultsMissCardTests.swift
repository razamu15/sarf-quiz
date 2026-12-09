// What a typed miss's card draws: the letter where the writing first differs, marked on the right word even when the word typed stops short of it.

import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct ResultsMissCardTests {
    /// The card of Write يَنْصُرَ answered as `typed`, which first differs at `divergeAt`.
    private func typedMissCard(_ typed: String, divergeAt: Int) throws -> RenderedView {
        try RenderedView(
            ResultsMissCard(miss: ResultsModel.Miss(try ResultsAnswers.written(as: typed, divergeAt: divergeAt),
                                                   doerRowName: .pronoun),
                            seeTheTable: { _ in })
                .frame(width: 360)
                .background(Midad.ground))
    }

    /// يَنْصُ stops before the fourth letter, so its own line has nothing to mark; the
    /// right word's رَ is marked, on its tint, as the quiz's diff marks it.
    @Test func aWordTypedShortStillShowsTheLetterMarked() throws {
        let card = try typedMissCard("يَنْصُ", divergeAt: 3)
        #expect(card.contains(Midad.sign))
        #expect(card.share(of: Midad.signSoft) > 0.002)
    }
}
