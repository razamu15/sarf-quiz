// The Practice tab: the setup, top to bottom, with the setup bar pinned under it, and Start.

import SarfCore
import SarfQuiz
import SwiftUI
import UIKit

/// Describes a pool of words and starts a quiz on it. The sections change the
/// draft through the model; the setup bar stays pinned above the tab bar while the
/// setup scrolls under it. Start asks the model, which plays the draft's count
/// through `openQuiz`. This puts the sections in order, reads which keyboards the
/// student has added, and puts up the sheet asking for the Arabic one.
///
///     Practice
///     What kind of question · Verb type · Form · Tense, Iʿrāb, Voice, 2 of 9 charts
///     ───────────── pinned ─────────────
///     This setup asks ≈ 1,400 words … How many … [ Start ]
///
/// Used by: RootView (the Practice tab).
struct PracticeScreen: View {
    let model: PracticeModel
    /// Puts the quiz cover up on a run drawn from the pool, and says what came of
    /// it: the app model's openQuiz.
    let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening

    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                ScreenTitle(PracticeWording.screenTitle)
                PracticeQuizTypeSection(model: model)
                PracticeVerbTypeSection(model: model)
                PracticeFormSection(model: model)
                PracticeChartScopeSection(model: model)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space6)
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
        // The setup scrolls under the bar, and its last row clears it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PracticeSetupBarSection(model: model) {
                Task { await start() }
            }
        }
        // A setting changed on another tab can change what the draft plays.
        .onAppear { model.recountIfOutOfDate() }
        .sheet(isPresented: $asksForArabicKeyboard) {
            PracticeArabicKeyboardSheet(openSettings: openSettings, notNow: { asksForArabicKeyboard = false })
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                .presentationBackground(Midad.raised)
        }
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

    // CHOICE: Open Settings closes the sheet too, so the student comes back to
    // Practice and taps Start again once the keyboard is added.
    /// Opens this app's page in Settings, the nearest page an app can open, and
    /// closes the sheet.
    ///
    /// Used by: the Arabic keyboard sheet's Open Settings.
    private func openSettings() {
        asksForArabicKeyboard = false
        guard let settings = URL(string: UIApplication.openSettingsURLString) else {
            preconditionFailure("the system's Settings URL doesn't parse")
        }
        openURL(settings)
    }
}

#if DEBUG
#Preview("PracticeScreen · first open, Paper") {
    PracticeScreen(model: .preview(), openQuiz: { _, _ in .gaveNoQuestion })
}

#Preview("PracticeScreen · the amr alone, Night") {
    PracticeScreen(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
    }, openQuiz: { _, _ in .gaveNoQuestion })
    .preferredColorScheme(.dark)
}
#endif
