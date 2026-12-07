// One saved session, pushed from the History list: its header with Same setup again, then every question as it was asked.

import SwiftUI
import UIKit

// CHOICE: a row's question is pushed by navigationDestination(item:), as the list
// pushes this screen, never by a value. A value pushed from a screen that was
// itself pushed by item finds its navigationDestination(for:) declared twice on the
// stack, and pushes nothing or the stack's "no destination" page.
/// One saved session: the header card with Same setup again, then every question
/// in the order asked, read a page at a time as the end comes into view. A
/// question's row pushes it, shown as it was offered. The sections draw and the
/// model reads; this puts them in order and holds what only the screen keeps:
/// the question a row opened, and the sheet asking for the Arabic keyboard before
/// a Write the word replay.
///
///     [ 4 of 5 · Sound verbs · 4 min · Today · 21:30 · the setup · Same setup again ]
///     Every question, as it was asked
///     [ تَنْصُرُ ✕ … ] [ كَتَبْنَا ✓ … ]
///
/// Used by: HistorySegment's destination, for a row's session; any screen that
/// pushes a session made by AppModel.makeHistorySessionModel.
struct HistorySessionScreen: View {
    /// Made once, from the pushed session's id.
    @State private var model: HistorySessionModel
    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false
    /// The question a row opened, while its screen is pushed; nil otherwise.
    @State private var openedQuestion: HistoryQuestion?

    init(model: HistorySessionModel) {
        // SwiftUI keeps the first model; one made on a later draw is dropped, unread.
        _model = State(initialValue: model)
    }

    var body: some View {
        ScrollView {
            // The lazy stack reads later questions only as its end comes into view.
            LazyVStack(alignment: .leading, spacing: Midad.space4) {
                switch model.opening {
                case .notReadYet:
                    EmptyView()
                case .gone:
                    Hint(HistoryCopy.sessionGone)
                case .unreadable:
                    Hint(HistoryCopy.sessionUnreadable)
                case .read(let header):
                    HistorySessionHeaderSection(header: header, sameSetupAgain: model.sameSetupAgain,
                                                start: startSameSetupAgain)
                    HistoryQuestionListSection(questions: model.questions) { openedQuestion = $0 }
                    laterQuestionsFooter
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space2)
            .padding(.bottom, Midad.space6)
        }
        .background(Midad.ground)
        .navigationTitle(HistoryCopy.sessionTitle)
        .navigationBarTitleDisplayMode(.inline)
        // The Stats page under it hides the bar for its own back chevron; this page has the bar's.
        .toolbar(.visible, for: .navigationBar)
        .navigationDestination(item: $openedQuestion) { question in
            HistoryQuestionScreen(model: model.questionModel(for: question), fullTables: model.fullTables)
        }
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
        .onAppear { model.open() }
    }

    /// What follows the questions read so far: a marker that reads the next page
    /// as it comes into view, or the line saying it couldn't be read.
    ///
    /// Used by: the body, after the questions.
    @ViewBuilder
    private var laterQuestionsFooter: some View {
        switch model.laterQuestions {
        case .endOfSession:
            EmptyView()
        case .mayFollow:
            ProgressView()
                .frame(maxWidth: .infinity)
                .onAppear { model.readLaterQuestions() }
        case .unreadable:
            Hint(HistoryCopy.laterAnswersUnreadable)
        }
    }

    /// Same setup again: a replay once the words are found. A Write the word
    /// replay on a phone with no Arabic keyboard starts nothing and asks for it.
    ///
    /// Used by: the header's button.
    private func startSameSetupAgain() {
        let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
        Task {
            if await model.startSameSetupAgain(installedKeyboardLanguages: installedKeyboardLanguages)
                == .needsArabicKeyboard {
                asksForArabicKeyboard = true
            }
        }
    }
}
