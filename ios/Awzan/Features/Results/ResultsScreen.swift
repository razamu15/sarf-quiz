// Results, the quiz cover's last page: the score ring with the title and setup, By question, the misses, and the ways out.

import SarfCore
import SarfQuiz
import SwiftData
import SwiftUI
import UIKit

// CHOICE: the buttons are docked under the scroll, as the design draws them, so a
// way out is always in reach however many misses there are.
/// A finished run's Results, inside the quiz cover with no tab bar: the score ring
/// beside the title, the setup and the streak; a bar per question row; a short card
/// per miss; and the ways out docked at the bottom. A line of a miss card opens that
/// mistake's Explain card, and the card can raise the word's full table. The sections
/// draw and the model decides; this puts them in order and holds what only the screen
/// keeps: the open mistake and its table, whether Same setup again drew nothing, and
/// the sheet asking for the Arabic keyboard before a Write the word replay.
///
///     ◔ 2 / 5   Done
///               Custom setup · Break down the word
///               Added to your streak — five days.
///     By question            Pronoun ▬▬▬▭▭ 3/5 · Form ▬▬▬▬▭ 4/5
///     Three to look at again [card ›] [card ›] [card ›]
///     [■ Same setup again ■] [ Done ]
///
/// It starts no run: each button calls the quiz cover, which starts the new
/// round or closes.
///
/// Used by: QuizCoverScreen, on the cover's Results page.
struct ResultsScreen: View {
    /// One mistake's pop-up while it is open: which line of which miss, and what it says.
    ///
    /// Used by: ResultsScreen, while a miss's line is open.
    private struct OpenMistake {
        let miss: ResultsModel.Miss
        let explanation: ResultsModel.MissExplanation
        /// The full table over the card, once opened; nil while it is closed.
        var table: QuizPeekModel?
    }

    /// Made once from the page's run, with the streak read then.
    @State private var model: ResultsModel
    /// The mistake whose pop-up is open; nil when none is.
    @State private var openMistake: OpenMistake?
    /// Whether the last Same setup again drew no question.
    @State private var sameSetupGaveNothing = false
    /// Whether a way out has handed Results back to the cover, while it fades out.
    @State private var hasLeft = false
    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The quiz cover's close: Done.
    private let done: @MainActor () -> Void
    /// The quiz cover's fresh draw from the same pool: false when it drew nothing.
    private let sameSetupAgain: @MainActor () -> Bool
    /// The two services a pop-up's card and its table are made with.
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    /// How the table's grid labels its rows.
    private let fullTableLabelling: ParadigmGridLabelling

    /// Used by: QuizCoverScreen, and the preview below.
    init(run: QuizRun, stats: StatsService, done: @escaping @MainActor () -> Void,
         sameSetupAgain: @escaping @MainActor () -> Bool,
         lexicon: LexiconService, conjugation: ConjugationService, fullTableLabelling: ParadigmGridLabelling,
         doerRowName: DoerRowName) {
        _model = State(initialValue: ResultsModel(finished: run, doerRowName: doerRowName, stats: stats, now: .now))
        self.done = done
        self.sameSetupAgain = sameSetupAgain
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.fullTableLabelling = fullTableLabelling
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space6) {
                ResultsHeadSection(title: model.title, setupLabel: model.setupLabel,
                                   stoppedEarlyLine: model.stoppedEarlyLine, streakLine: model.streakLine,
                                   scoreShare: model.scoreShare, scoreFraction: model.scoreFraction,
                                   scoreSpoken: model.scoreSpoken)
                if !model.byQuestion.isEmpty {
                    ResultsByQuestionSection(rows: model.byQuestion, rowName: model.rowName(of:))
                }
                if !model.misses.isEmpty {
                    ResultsMissesSection(heading: model.missesHeading, misses: model.misses, openLine: openLine(of:at:))
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space2)
            .padding(.bottom, Midad.space6)
        }
        .groundBehindTheStatusBar()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ResultsButtonsSection(exits: model.exits, sameSetupGaveNothing: sameSetupGaveNothing, leave: leave)
        }
        .background(Midad.ground)
        // Behind a mistake's card, and the table opened from it, Results is blurred as well as dimmed.
        .blurredBehindPopUp(openMistake != nil, reduceMotion: reduceMotion)
        .overlay { popUpLayer }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: openMistake == nil)
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
    }

    /// The open mistake's pop-up over everything, and its table over the card.
    ///
    /// Used by: the body, as its overlay.
    private var popUpLayer: some View {
        ZStack {
            if let openMistake {
                ResultsMissPopUp(explanation: openMistake.explanation,
                                 table: openMistake.table, fullTableLabelling: fullTableLabelling,
                                 openTable: openTable, goBackFromTheTable: { self.openMistake?.table = nil },
                                 close: { self.openMistake = nil })
                    .transition(.opacity)
            }
        }
    }

    /// Opens the pop-up for one line of a miss card.
    ///
    /// Used by: each miss card's lines.
    private func openLine(of miss: ResultsModel.Miss, at index: Int) {
        let explanations = model.explanations(of: miss, lexicon: lexicon, conjugation: conjugation)
        guard explanations.indices.contains(index) else {
            preconditionFailure("a miss card has \(miss.lineCount) lines and \(explanations.count) explanations")
        }
        openMistake = OpenMistake(miss: miss, explanation: explanations[index], table: nil)
    }

    /// Raises the full table over the open card.
    ///
    /// Used by: the pop-up's See the full table.
    private func openTable(_ table: QuizModel.WhyCardTable) {
        openMistake?.table = QuizPeekModel(chart: table.chart, marks: table.marks, lexicon: lexicon, conjugation: conjugation)
    }

    /// Hands a way out to the quiz cover, once. Same setup again that drew no
    /// question leaves Results up and says so. Same setup again on a Write the word
    /// session, on a phone with no Arabic keyboard, starts nothing and asks for it,
    /// as Practice's Start does. A second tap while Results fades out does nothing.
    ///
    /// Used by: the buttons.
    private func leave(_ exit: ResultsModel.Exit) {
        guard !hasLeft else { return }
        switch exit {
        case .sameSetupAgain:
            let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
            if model.quizType.needsArabicKeyboard(installedKeyboardLanguages: installedKeyboardLanguages) {
                asksForArabicKeyboard = true
                return
            }
        case .done:
            break
        }
        switch exit {
        case .sameSetupAgain:
            let started = sameSetupAgain()
            hasLeft = started
            sameSetupGaveNothing = !started
        case .done:
            hasLeft = true
            done()
        }
    }
}

#if DEBUG
/// Results of a four-card Sound verbs drill, each card answered with every
/// row's first chip, over a history kept in memory: all four, or quit after `quitAfter`.
///
/// Used by: the previews below.
@MainActor private func previewResults(quitAfter: Int? = nil) -> some View {
    let lexicon = try! LexiconService.load()
    let conjugation = try! ConjugationService.load()
    let history = try! ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let pool = WordPool(plan: PlanDraft.firstOpen(length: .fixed(4)).plan(playableTypes: [.salim], covered: nil),
                        lexicon: lexicon, conjugation: conjugation)
    let run = QuizRun.start(drawingFrom: pool, as: .preset(.salim), doerQuestionStyle: .pronoun,
                            recorder: NoHistoryRecorder(),
                            random: SystemRandomNumberGenerator(), now: Date.init)!
    while true {
        guard case .parse(let rows) = run.currentQuestion.response else { break }
        for row in rows { run.pick(row.options[0].key, in: row.axis) }
        run.check()
        guard run.hasNext, run.answers.count != quitAfter else { break }
        run.advance()
    }
    run.end(quitAfter == nil ? .finished : .quit)
    return ResultsScreen(run: run, stats: StatsService(context: history.mainContext, calendar: .current),
                         done: {}, sameSetupAgain: { false },
                         lexicon: lexicon, conjugation: conjugation, fullTableLabelling: Settings().fullTableLabelling,
                         doerRowName: .pronoun)
}

#Preview("ResultsScreen") { previewResults() }

#Preview("ResultsScreen · Night") { previewResults().preferredColorScheme(.dark) }

#Preview("ResultsScreen · quit") { previewResults(quitAfter: 2) }
#endif
