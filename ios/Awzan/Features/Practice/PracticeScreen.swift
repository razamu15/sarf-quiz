// The Practice tab: three cards, one open at a time, with the setup bar pinned under them, and Start.

import SarfCore
import SarfQuiz
import SwiftUI
import UIKit

/// Describes a pool of words and starts a quiz on it. Three cards (the kind of
/// question, the verbs, the charts) each show their answer closed and their controls
/// open, one open at a time. The controls change the draft through the model; the
/// setup bar stays pinned above the tab bar while the cards scroll under it. Start asks
/// the model, which plays the draft's count through `openQuiz`. This lays out the
/// cards, reads which keyboards the student has added, and puts up the sheet asking
/// for the Arabic one.
///
///     Practice
///     What kind of question     Break down the word                  ⌄
///     Which verbs               Sound · Forms I, II, X               ⌄
///     Which charts              māḍī · muḍāriʿ · maʿrūf · marfūʿ     ⌄
///     ───────────── pinned ─────────────
///     [ 5 | 15 | ∞ ]   [ Start · ≈ 1,400 words ]
///
/// Used by: RootView (the Practice tab).
struct PracticeScreen: View {
    let model: PracticeModel
    /// The "Show what a setup asks" setting, read each time the screen draws, so a
    /// change on More shows here with no relaunch.
    let showsWhatASetupAsks: @MainActor () -> Bool
    /// Puts the quiz cover up on a run drawn from the pool, and says what came of
    /// it: the app model's openQuiz.
    let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening

    // CHOICE: the open card is the screen's own state, so every card starts closed
    // at launch and the open one stays open across a tab switch, as the draft does.
    /// The card open now, or nil when all three are closed.
    @State private var openCard: PracticeCard?
    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false

    var body: some View {
        ScrollView {
            // CHOICE: `space5` between the cards, closed or open, roomier than the
            // design's 12pt, as the owner asked.
            VStack(alignment: .leading, spacing: Midad.space5) {
                ScreenTitle(PracticeWording.screenTitle)
                card(.quizType, answer: PracticeCardAnswers.quizType(model.draft)) {
                    PracticeQuizTypeSection(model: model)
                }
                card(.verbs, answer: PracticeCardAnswers.verbs(model.draft, playableTypes: model.playableTypes())) {
                    ChipGroupStack {
                        PracticeVerbTypeSection(model: model)
                        PracticeFormSection(model: model)
                    }
                }
                // Derived nouns sit in no chart, so they have no charts card.
                if model.draft.chartAxesApply {
                    card(.charts, answer: PracticeCardAnswers.charts(model.draft)) {
                        PracticeChartScopeSection(model: model)
                    }
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space6)
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
        // The cards scroll under the bar, and the last one clears it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PracticeSetupBarSection(model: model, showsWhatASetupAsks: showsWhatASetupAsks()) {
                Task { await start() }
            }
        }
        // A setting changed on another tab can change what the draft plays.
        .onAppear { model.recountIfOutOfDate() }
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
    }

    /// One of the three cards: its title, its line while every card is closed, its
    /// answer, and its controls while it is the open one.
    private func card(_ card: PracticeCard, answer: [PillLabel],
                      @ViewBuilder controls: () -> some View) -> some View {
        DisclosureCard(
            PracticeWording.title(of: card),
            line: PracticeCard.closedCardsShowTheirLine(whileOpen: openCard) ? PracticeWording.line(of: card) : nil,
            answer: answer,
            isExpanded: openCard == card,
            disclosure: PracticeWording.cardDisclosure,
            toggle: { openCard = PracticeCard.open(afterTapping: card, whileOpen: openCard) },
            content: controls)
    }

    /// Hands the model the languages of the keyboards the student has added, and
    /// puts the sheet up when Write the word needs the Arabic one. Every other
    /// outcome shows itself: the cover goes up, or the bar says no question was drawn.
    ///
    /// Used by: the setup bar's Start.
    private func start() async {
        let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
        let outcome = await model.start(installedKeyboardLanguages: installedKeyboardLanguages, openQuiz: openQuiz)
        if outcome == .needsArabicKeyboard {
            asksForArabicKeyboard = true
        }
    }
}

#if DEBUG
#Preview("PracticeScreen · first open, Paper") {
    PracticeScreen(model: .preview(), showsWhatASetupAsks: { false }, openQuiz: { _, _ in .gaveNoQuestion })
}

#Preview("PracticeScreen · the amr alone, asks line, Night") {
    PracticeScreen(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
    }, showsWhatASetupAsks: { true }, openQuiz: { _, _ in .gaveNoQuestion })
    .preferredColorScheme(.dark)
}
#endif
