// The Quiz screen: one question at a time, from the bar to the answer sheet, inside the quiz cover.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: once checked, the prompt card leaves the scroll and sits above it, so the
// answers scroll under it and the word never leaves the screen; before Check it
// scrolls with them.
// CHOICE: a short sheet draws every block, with no handle, when they fit in a third
// of the height under the bar, so a short right answer has nothing to open. A tall
// sheet may take all the room under the card: the height of the answers' scroll view,
// which the sheet is docked in.
// CHOICE: the peek's model is made when the table is opened and dropped when the peek
// closes, so the chart's words are looked up only when asked for.
/// One run's questions, one at a time: the bar, the ask and the prompt card, the hint,
/// the answers, and Quit and Check; once checked, the answer sheet docked at the bottom as an
/// inset, so the word and its answers stay on screen above it. The sections draw
/// and the model decides; this puts them in order and holds what only the screen
/// keeps: what is open over the question, the sheet's height, the Quit alert, the report form and the answer field's focus.
/// The first time a quiz type is met, its callouts point at the parts of the screen in turn.
///
///     ✕  ━━ ━━ ── ── ──  3 of 5  (!)
///     Break down this word
///     تَنْصُرُ  “to help”
///     Pick an answer in every row, then tap Check.
///     Form · Tense · ┃ Iʿrāb · Voice · Pronoun
///     [ Quit ][ Check ]
///
/// A checked parse card opens on its first missed row, as near the card as the
/// rows can scroll. The sheet rises in 260ms and the peek rises and goes back with the
/// sheet's settle spring; reduced motion drops both. The sheet opens short; a drag on
/// it, or a tap on its handle, moves it tall and back, and the sheet animates that
/// itself, docked to the bottom. Each new question opens it short again.
///
/// Used by: QuizCoverScreen, on the cover's quiz page.
struct QuizScreen: View {
    /// Made once from the page's run. A replay is a new run, and so a new screen.
    @State private var model: QuizModel
    /// The Explain card, the full table or both, over the quiz; nil when nothing is open.
    @State private var popUp: QuizPopUp?
    /// This quiz type's callouts, the first time it is met; nil when there are none.
    @State private var guide: QuizGuide?
    @State private var isAskingToQuit = false
    /// The question the report form is open on, as it stood when the form opened; nil
    /// while the form is down.
    @State private var reporting: ReportedQuestion?
    /// Whether the answer sheet stands tall, with its facts and tips; a drag
    /// on the sheet or its handle sets it.
    @State private var isSheetTall = false
    /// The height under the bar, a third of which a short sheet may take and still
    /// draw every block. Nil until the screen is first laid out.
    @State private var heightUnderTheBar: CGFloat?
    /// The height of the answers' scroll view, under the card once checked: the most the
    /// sheet docked in it may take. Nil until the screen is first laid out.
    @State private var heightOfTheAnswers: CGFloat?
    /// Whether the run has been handed back to the cover, by See results, End quiz
    /// or Quit, while this screen fades out.
    @State private var hasLeft = false
    @FocusState private var isTyping: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The quiz cover's finish: See results on the last question, and End quiz.
    private let finish: @MainActor () -> Void
    /// The quiz cover's quit: ✕, once Quit is confirmed or with nothing answered.
    private let quit: @MainActor () -> Void
    /// The two services the peek's model is handed.
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    /// How the peek's grid labels its rows.
    private let fullTableLabelling: ParadigmGridLabelling
    /// Whether a checked parse card's missed rows get Explain buttons, from the settings.
    private let showsWhyButtons: Bool

    /// The top of the scrolled content, where each new question starts.
    private static let topAnchor = "top"
    /// The answers under the hint, which a checked question scrolls to.
    private static let answersAnchor = "answers"
    /// The share of the height under the bar a short sheet may take and still draw
    /// every block.
    private static let shortSheetShare: CGFloat = 1.0 / 3

    /// Used by: QuizCoverScreen, and the previews in QuizScreenPreviews.
    init(run: QuizRun, finish: @escaping @MainActor () -> Void, quit: @escaping @MainActor () -> Void,
         lexicon: LexiconService, conjugation: ConjugationService, fullTableLabelling: ParadigmGridLabelling,
         doerRowName: DoerRowName, showsWhyButtons: Bool, guide: QuizGuide?) {
        _model = State(initialValue: QuizModel(run: run, doerRowName: doerRowName))
        _guide = State(initialValue: guide)
        self.finish = finish
        self.quit = quit
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.fullTableLabelling = fullTableLabelling
        self.showsWhyButtons = showsWhyButtons
    }

    var body: some View {
        VStack(spacing: 0) {
            QuizBarSection(progress: model.barProgress, droppedRows: model.droppedRows,
                           quit: tapQuit, endQuiz: { leave(by: finish) }, report: openReport)
                .padding(.horizontal, Midad.space4)
                .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
            VStack(spacing: 0) {
                if model.isChecked {
                    promptCard
                        .padding(.horizontal, Midad.space4)
                        .padding(.vertical, Midad.space2)
                }
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: Midad.space4) {
                            if !model.isChecked {
                                VStack(alignment: .leading, spacing: Midad.space3) {
                                    if let ask = model.ask {
                                        QuizAskSection(sentence: ask.sentence)
                                            .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
                                    }
                                    promptCard
                                }
                                .id(Self.topAnchor)
                            }
                            if let ask = model.ask {
                                QuizAskHintSection(hint: ask.hint, example: ask.hintExample)
                                    .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
                            }
                            answers
                                .id(Self.answersAnchor)
                        }
                        .padding(.horizontal, Midad.space4)
                        .padding(.top, model.isChecked ? 0 : Midad.space2)
                        .padding(.bottom, Midad.space6)
                    }
                    .scrollDismissesKeyboard(.interactively)
                    // The system scrolls only the text into view; this lifts the field's whole box above Check.
                    .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                        proxy.scrollTo(Self.answersAnchor, anchor: .bottom)
                    }
                    .safeAreaInset(edge: .bottom, spacing: 0) { dock }
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { heightOfTheAnswers = $0 }
                    .onChange(of: model.isChecked) { _, isChecked in
                        if isChecked { showTheAnswer(scrolling: proxy) }
                    }
                    .onChange(of: model.questionIndex, initial: true) { _, _ in
                        startTheQuestion(scrolling: proxy)
                    }
                    // Once the callouts stop explaining a typed question, its keyboard rises.
                    .onChange(of: guide?.shownStep(at: .asked) == nil) { _, isClear in
                        if isClear, case .typed = model.answerArea, !model.isChecked { isTyping = true }
                    }
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { heightUnderTheBar = $0 }
        }
        .background(Midad.ground)
        // Behind an Explain card, and the table opened from it, the quiz is blurred as well as dimmed.
        .blurredBehindPopUp(popUp?.whyAxis != nil, reduceMotion: reduceMotion)
        .overlayPreferenceValue(QuizGuideAnchors.self) { anchors in
            if let guide { QuizGuideLayer(guide: guide, stage: guideStage, anchors: anchors) }
        }
        .overlay {
            QuizPopUpLayer(popUp: $popUp, explanations: rowExplanations, fullTableLabelling: fullTableLabelling,
                           makePeek: makePeek)
        }
        .sheet(isPresented: Binding(get: { reporting != nil }, set: { if !$0 { reporting = nil } })) {
            if let reporting {
                ReportForm(model: ReportModel(subject: .question(reporting),
                                              appVersion: .init(infoDictionary: Bundle.main.infoDictionary))) {
                    self.reporting = nil
                }
            }
        }
        .alert(QuizCopy.quitAlertTitle, isPresented: $isAskingToQuit) {
            Button(QuizCopy.quit, role: .destructive) { leave(by: quit) }
            Button(QuizCopy.cancel, role: .cancel) {}
        }
        .sensoryFeedback(trigger: model.answerSheet?.isCorrect) { _, isCorrect in
            isCorrect.map { $0 ? .success : .error }
        }
    }

    // MARK: - The regions

    /// The card the question is about: full while asked, compact once checked.
    ///
    /// Used by: the body, in the scroll before Check and above it after.
    private var promptCard: some View {
        QuizPromptSection(prompt: model.prompt, wordSpec: model.promptWordSpec, size: model.promptCardSize,
                          doerRowName: model.doerRowName)
            .quizGuideAnchor(.promptCard)
    }

    /// The answers, in the question's own mode.
    ///
    /// Used by: the body, under the hint.
    @ViewBuilder
    private var answers: some View {
        switch model.answerArea {
        case .choice(let picking, let options):
            QuizChoiceAnswers(picking: picking, options: options) { model.tapOption($0) }
                .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
        case .typed(let text, let isCorrect):
            QuizTypedAnswer(text: text, isCorrect: isCorrect, isFocused: $isTyping,
                            enter: { model.enterText($0) }, submit: check)
                .quizGuideAnchor(.typedField)
                .quizGuideBlur(guideBlur, unless: [.typedField], reduceMotion: reduceMotion)
        case .parse(let rows):
            QuizParseAnswers(rows: rows, whyRows: Set(rowExplanations.keys), openWhy: { popUp = .whyCard($0) },
                             guideBlur: guideBlur) {
                model.tapChip($0, in: $1)
            }
        }
    }

    /// What sits at the bottom: Quit and Check while there is something to pick or type,
    /// the answer sheet once checked, Quit alone for a one-pick question not yet tapped.
    ///
    /// Used by: the body, as the scroll view's bottom inset.
    private var dock: some View {
        ZStack(alignment: .bottom) {
            if let sheet = model.answerSheet {
                let questionIndex = model.questionIndex
                QuizAnswerSheetSection(sheet: sheet, isTall: $isSheetTall,
                                       room: AnswerSheetRoom(short: heightUnderTheBar.map { $0 * Self.shortSheetShare },
                                                             tall: heightOfTheAnswers),
                                       openFullTable: { popUp = .table(makePeek($0, marks: .cellsTheWordMet)) },
                                       report: openReport, continueOn: {
                    continueOn(sheet.continueStep, from: questionIndex)
                }, quit: tapQuit)
                .quizGuideAnchor(.answerSheet)
                .quizGuideBlur(guideBlur, unless: [.answerSheet], reduceMotion: reduceMotion)
                .transition(.move(edge: .bottom))
            } else {
                checkRow
                    .quizGuideBlur(guideBlur, unless: [.checkButton], reduceMotion: reduceMotion)
            }
        }
        .animation(riseMotion, value: model.isChecked)
    }

    /// Quit at the left, and Check taking the rest under the thumb. A one-pick question
    /// has no Check, so Quit stands alone.
    ///
    /// Used by: dock.
    private var checkRow: some View {
        QuitActionRow(quit: AnswerSheetButton(QuizCopy.quit, action: tapQuit)) {
            switch model.checkButton {
            case .hidden:
                EmptyView()
            case .disabled:
                checkButton.disabled(true)
            case .enabled:
                checkButton
            }
        }
        .padding(.horizontal, Midad.space4)
        .padding(.vertical, Midad.space2)
        .background(Midad.ground)
    }

    /// Check, filling the row beside Quit.
    ///
    /// Used by: checkRow.
    private var checkButton: some View {
        Button(QuizCopy.check, action: check)
            .buttonStyle(.midadPrimary)
            .quizGuideAnchor(.checkButton)
    }

    /// Each missed row's Explain card, by row; none with the setting off.
    ///
    /// Used by: answers, for the buttons; QuizPopUpLayer, for the card open.
    private var rowExplanations: [ParseAxis: QuizModel.RowExplanation] {
        showsWhyButtons ? model.rowExplanations(lexicon: lexicon, conjugation: conjugation) : [:]
    }

    // CHOICE: the word's card at the top is never blurred, so the question stays in view.
    /// What the callout on screen blurs: every part but its target and the word's card.
    private var guideBlur: QuizGuideBlur {
        guide?.shownStep(at: guideStage).map { .allBut($0.callout.target) } ?? .off
    }

    /// Where the question stands for the callouts.
    private var guideStage: QuizGuideStage { model.guideStage(hasWhyButtons: !rowExplanations.isEmpty) }

    // MARK: - What the screen does

    /// How the sheet rises and falls: 260ms, easing out as the design's does. None under
    /// reduced motion.
    ///
    /// Used by: dock.
    private var riseMotion: Animation? {
        reduceMotion ? nil : .timingCurve(0.2, 0.8, 0.2, 1, duration: 0.26)
    }

    /// Opens the report form on the question on screen, with its answer once checked.
    ///
    /// Used by: the bar's report icon, and the open sheet's Report an error.
    private func openReport() {
        reporting = model.reportedQuestion
    }

    /// ✕ and Quit: asks first once something is answered; with nothing answered it just leaves.
    ///
    /// Used by: the bar's ✕, the Quit beside Check, and the Quit beside Continue.
    private func tapQuit() {
        if model.quitAsksFirst {
            isAskingToQuit = true
        } else {
            leave(by: quit)
        }
    }

    // CHOICE: a stale tap is caught here, where the transitions are, and the run's
    // and the cover's stops stay for a call no tap could make.
    /// The sheet's one button: the next question, or Results after the last. A
    /// second tap, on the sheet of a question already left as it slides out, does
    /// nothing.
    ///
    /// Used by: the sheet's Continue, with the question it was drawn for.
    private func continueOn(_ step: QuizModel.ContinueStep, from questionIndex: Int) {
        guard questionIndex == model.questionIndex, model.isChecked else { return }
        guide?.questionLeft(at: guideStage)
        switch step {
        case .nextQuestion: model.advance()
        case .seeResults:   leave(by: finish)
        }
    }

    /// Check: grades the question. A second tap, on the button as the sheet
    /// replaces it, does nothing.
    ///
    /// Used by: the Check button, and Return in the answer field.
    private func check() {
        guard !model.isChecked else { return }
        model.check()
    }

    /// Hands the run back to the cover once: See results, End quiz or Quit. A
    /// second tap while the screen fades out does nothing.
    ///
    /// Used by: continueOn(_:from:), the bar's End quiz and ✕, the Quit alert.
    private func leave(by exit: @MainActor () -> Void) {
        guard !hasLeft else { return }
        hasLeft = true
        popUp = nil
        exit()
    }

    /// The peek on a chart, marking the cells the word met or an Explain card's picks.
    ///
    /// Used by: the sheet's Full table, and an Explain card's See the full table.
    private func makePeek(_ chart: QuizModel.FullTableChart, marks: QuizModel.FullTableMarks) -> QuizPeekModel {
        QuizPeekModel(chart: chart, marks: marks, lexicon: lexicon, conjugation: conjugation)
    }

    /// Once checked: the sheet is announced, and the answers scroll to what the
    /// sheet explains. A parse card's first missed row goes just under the card,
    /// or as near as the rows can scroll; a choice question's right option sits
    /// just over the sheet, the options before it above; any other answer starts
    /// just under the card.
    ///
    /// FUTURE FIX, missed row under the card: with too little below it, the first
    /// missed row can't reach the card. The scroll stops at the rows' end, and a
    /// right row above it can sit half cut under the card (يُضَرَّبُ's Tense). Room
    /// under the rows, as much as that row needs, would put it just under the card.
    ///
    /// Used by: the body, as a question is checked.
    private func showTheAnswer(scrolling proxy: ScrollViewProxy) {
        if let sheet = model.answerSheet {
            AccessibilityNotification.Announcement(sheet.verdictWord).post()
        }
        let missedAxis = model.firstMissedAxis
        let rightOption = model.firstRightOption
        // On the next turn, once the card has left the scroll and the right rows have
        // collapsed, so the scroll lands on where the row now is.
        Task { @MainActor in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.26)) {
                if let missedAxis {
                    proxy.scrollTo(missedAxis, anchor: .top)
                } else if let rightOption {
                    proxy.scrollTo(rightOption, anchor: .bottom)
                } else {
                    proxy.scrollTo(Self.answersAnchor, anchor: .top)
                }
            }
        }
    }

    /// A new question starts at the top, its sheet short, with the keyboard up for a
    /// typed one.
    ///
    /// Used by: the body, as each question shows.
    private func startTheQuestion(scrolling proxy: ScrollViewProxy) {
        proxy.scrollTo(Self.topAnchor, anchor: .top)
        isSheetTall = false
        popUp = nil
        // The keyboard waits while a callout explains the screen.
        if case .typed = model.answerArea, guide?.shownStep(at: .asked) == nil {
            isTyping = true
        }
    }
}
