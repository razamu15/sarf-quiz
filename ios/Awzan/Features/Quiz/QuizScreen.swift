// The Quiz screen: one question at a time, from the bar to the answer sheet, inside the quiz cover.

import SarfCore
import SarfQuiz
import SwiftUI

// CHOICE: a parse card's title and card sit above the scroll before Check and after it,
// so Check moves nothing. Any other question's card scrolls with its answers until it is
// checked, then sits above them, so the word never leaves the screen.
// CHOICE: a short sheet draws every block, with no handle, when they fit in a third
// of the height under the bar, so a short right answer has nothing to open. A tall
// sheet may take all the room under the card, or on a parse card all of it under the bar.
// CHOICE: the peek's model is made when the table is opened and dropped when the peek
// closes, so the chart's words are looked up only when asked for.
/// One run's questions, one at a time: the bar, the ask and the prompt card, the hint,
/// the answers, and Quit and Check; once checked, the answer sheet docked at the bottom as an
/// inset, so the word and its answers stay on screen above it. The sections draw
/// and the model decides; this puts them in order and holds what only the screen
/// keeps: what is open over the question, the sheet's height, the Quit
/// alert, the report form and the answer field's focus.
/// The first time a quiz type is met, its callouts point at the parts of the screen in turn.
///
///     ✕  ━━ ━━ ── ── ──  3 of 5  (!)
///     Break down this word
///     تَنْصُرُ  “to help”
///     Answer every row, then tap Check.
///     Form · Tense · ┃ Iʿrāb · Voice · Pronoun
///     [ Quit ][ Check ]
///
/// A checked parse card scrolls only when its first missed row is under the sheet. The
/// sheet rises in 260ms and the peek with the sheet's settle spring; reduced motion drops
/// both. The sheet opens short, and each new question opens it short again.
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
    /// Whether the answer sheet stands tall; its buttons, its handle and a drag set it.
    @State private var isSheetTall = false
    /// What the student has looked at on this question, which decides the sheet's gold button.
    @State private var seenMistakes = QuizSeenMistakes()
    /// The height under the bar, a third of which a short sheet may take and still
    /// draw every block. Nil until the screen is first laid out.
    @State private var heightUnderTheBar: CGFloat?
    /// The height of the title and the card while they are pinned over the answers; 0 while
    /// they scroll with them.
    @State private var heightOfThePinnedTop: CGFloat = 0
    /// Whether the run has been handed back to the cover, by See results, End quiz
    /// or Quit, while this screen fades out.
    @State private var hasLeft = false
    @FocusState private var isTyping: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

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
    /// Whether the answer sheet compares the whole word over a parse card's mistakes, from the settings.
    private let showsWholeWord: Bool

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
         doerRowName: DoerRowName, showsWhyButtons: Bool, showsWholeWord: Bool, guide: QuizGuide?) {
        _model = State(initialValue: QuizModel(run: run, doerRowName: doerRowName))
        _guide = State(initialValue: guide)
        self.finish = finish
        self.quit = quit
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.fullTableLabelling = fullTableLabelling
        self.showsWhyButtons = showsWhyButtons
        self.showsWholeWord = showsWholeWord
    }

    var body: some View {
        VStack(spacing: 0) {
            QuizBarSection(progress: model.barProgress, droppedRows: model.droppedRows,
                           quit: tapQuit, endQuiz: { leave(by: finish) }, report: openReport)
                .padding(.horizontal, Midad.space4)
                .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: Midad.space4) {
                        if !pinsTheTop { top }
                        if let ask = model.ask {
                            QuizHintPlace(ask: ask, isChecked: model.isChecked,
                                          checkedLine: model.checkedHint(hasWhyButtons: !whyRows.isEmpty))
                                .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
                        }
                        answers
                            .id(Self.answersAnchor)
                    }
                    .id(Self.topAnchor)
                    .padding(.horizontal, Midad.space4)
                    .padding(.top, pinsTheTop ? 0 : Midad.space2)
                    .padding(.bottom, Midad.space6)
                }
                .scrollDismissesKeyboard(.interactively)
                // The system scrolls only the text into view; this lifts the field's whole box above Check.
                .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidShowNotification)) { _ in
                    proxy.scrollTo(Self.answersAnchor, anchor: .bottom)
                }
                .safeAreaInset(edge: .top, spacing: 0) {
                    QuizPinnedTop(isPinned: pinsTheTop, height: $heightOfThePinnedTop) { top }
                }
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    QuizDockLayout(limit: heightUnderTheBar.map { $0 - heightOfThePinnedTop }) { dock }
                }
                .onChange(of: model.isChecked) { _, isChecked in
                    if isChecked { showTheAnswer(scrolling: proxy) }
                }
                .onChange(of: model.questionIndex, initial: true) { _, _ in
                    startTheQuestion(scrolling: proxy)
                }
                .onChange(of: isSheetTall) { _, isTall in
                    if isTall { seenMistakes.hasOpenedTheSheet = true }
                }
                .onChange(of: popUp?.whyAxis) { _, axis in
                    if let axis { seenMistakes.openedRows.insert(axis) }
                }
                // Once the callouts stop explaining a typed question, its keyboard rises.
                .onChange(of: guide?.shownStep(at: .asked) == nil) { _, isClear in
                    if isClear, case .typed = model.answerArea, !model.isChecked { isTyping = true }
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

    /// Whether the title and the card sit above the scroll. At the accessibility text sizes
    /// a parse card's scroll with its rows, which would have no room under them.
    ///
    /// Used by: the body.
    private var pinsTheTop: Bool {
        model.staysPutOnCheck ? !dynamicTypeSize.isAccessibilitySize : model.isChecked
    }

    /// The most an open sheet may take. A parse card's may rise over the pinned card, whose
    /// word its mistakes show again; any other question's stops under the card.
    ///
    /// Used by: dock.
    private var tallSheetRoom: CGFloat? {
        heightUnderTheBar.map { model.staysPutOnCheck ? $0 : $0 - heightOfThePinnedTop }
    }

    /// The title, while there is one, over the card the question is about.
    ///
    /// Used by: the body, pinned or first in the scroll.
    private var top: some View {
        VStack(alignment: .leading, spacing: Midad.space3) {
            if let ask = model.ask {
                QuizAskSection(sentence: ask.sentence)
                    .quizGuideBlur(guideBlur, reduceMotion: reduceMotion)
            }
            QuizPromptSection(prompt: model.prompt, wordSpec: model.promptWordSpec, size: model.promptCardSize,
                              doerRowName: model.doerRowName)
                .quizGuideAnchor(.promptCard)
        }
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
            QuizParseAnswers(rows: rows, whyRows: whyRows, openWhy: { popUp = .whyCard($0) },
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
                let explained = Set(rowExplanations.keys)
                QuizAnswerSheetSection(sheet: sheet,
                                       mistakes: model.mistakes(lexicon: lexicon, conjugation: conjugation),
                                       showsWholeWord: showsWholeWord, explainedRows: explained,
                                       hasSeenTheMistakes: seenMistakes.isEverything(explained: explained),
                                       isTall: $isSheetTall,
                                       room: AnswerSheetRoom(short: heightUnderTheBar.map { $0 * Self.shortSheetShare },
                                                             tall: tallSheetRoom),
                                       openWhy: { popUp = .whyCard($0) },
                                       openFullTable: { popUp = .table(makePeek($0, marks: .cellsTheWordMet)) },
                                       report: openReport, continueOn: {
                    continueOn(sheet.continueStep, from: questionIndex)
                }, quit: tapQuit)
                .quizGuideAnchor(.answerSheet)
                .quizGuideBlur(guideBlur, unless: [.answerSheet], reduceMotion: reduceMotion)
                .transition(.move(edge: .bottom))
            } else {
                QuizCheckRow(checkButton: model.checkButton, check: check, quit: tapQuit)
                    .quizGuideBlur(guideBlur, unless: [.checkButton], reduceMotion: reduceMotion)
            }
        }
        .animation(riseMotion, value: model.isChecked)
    }

    /// Each missed row's Explain card, by row.
    ///
    /// Used by: whyRows and the sheet, for what opens one; QuizPopUpLayer, for the card open.
    private var rowExplanations: [ParseAxis: QuizModel.RowExplanation] {
        model.rowExplanations(lexicon: lexicon, conjugation: conjugation)
    }

    /// The rows with an Explain button; none with the setting off.
    ///
    /// Used by: answers; the hint's place; guideStage.
    private var whyRows: Set<ParseAxis> { showsWhyButtons ? Set(rowExplanations.keys) : [] }

    // CHOICE: the word's card at the top is never blurred, so the question stays in view.
    /// What the callout on screen blurs: every part but its target and the word's card.
    private var guideBlur: QuizGuideBlur {
        guide?.shownStep(at: guideStage).map { .allBut($0.callout.target) } ?? .off
    }

    /// Where the question stands for the callouts.
    private var guideStage: QuizGuideStage { model.guideStage(hasWhyButtons: !whyRows.isEmpty) }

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

    /// Check: grades the question. A second tap, as the sheet replaces the button, does nothing.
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
    /// sheet explains. A parse card's rows move only as far as it takes to bring its
    /// first missed row out from under the sheet; a choice question's right option sits
    /// just over the sheet, the options before it above; any other answer starts
    /// just under the card.
    ///
    /// Used by: the body, as a question is checked.
    private func showTheAnswer(scrolling proxy: ScrollViewProxy) {
        if let sheet = model.answerSheet {
            AccessibilityNotification.Announcement(sheet.verdictWord).post()
        }
        let missedAxis = model.firstMissedAxis
        let rightOption = model.firstRightOption
        // On the next turn, once the card has left the scroll and the sheet has its room, so
        // the scroll lands on where the answer now is.
        Task { @MainActor in
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.26)) {
                if model.staysPutOnCheck {
                    if let missedAxis { proxy.scrollTo(missedAxis) }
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
        seenMistakes = QuizSeenMistakes()
        popUp = nil
        // The keyboard waits while a callout explains the screen.
        if case .typed = model.answerArea, guide?.shownStep(at: .asked) == nil {
            isTyping = true
        }
    }
}
