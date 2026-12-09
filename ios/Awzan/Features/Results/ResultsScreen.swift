// Results, the quiz cover's last page: the score, the misses first, By question, the vocabulary, the streak and the ways out.

import SarfCore
import SarfQuiz
import SwiftData
import SwiftUI
import UIKit

// CHOICE: the buttons are docked under the scroll, as the design draws them, so a
// way out is always in reach however many misses there are.
/// A finished run's Results, inside the quiz cover with no tab bar: the title
/// and the score with its setup; a card per miss; By question; the vocabulary;
/// the streak line; and the ways out docked at the bottom. *See the table*
/// raises the quiz's Full table peek over Results. The sections draw and the
/// model decides; this puts them in order and holds what only the screen keeps:
/// the open peek, whether Same setup again drew nothing, and the sheet asking
/// for the Arabic keyboard before a Write the word replay.
///
///     Done
///     2 / 4  Sound verbs · Break down the word
///     Two to look at again   [card] [card]
///     By question            Pronoun ▬▬▬ 1/1 · Tense ▭ 0/1
///     Vocabulary from this session
///     Added to your streak — five days.
///     [ Drill these 2 again ] [■ Same setup again ■] [ Done ]
///
/// It starts no run: each button calls the quiz cover, which starts the new
/// round or closes.
///
/// Used by: QuizCoverScreen, on the cover's Results page.
struct ResultsScreen: View {
    /// Made once from the page's run, with the streak read then.
    @State private var model: ResultsModel
    /// The Full table peek while it is open; nil when closed.
    @State private var peek: QuizPeekModel?
    /// Whether the last Same setup again drew no question.
    @State private var sameSetupGaveNothing = false
    /// Whether a way out has handed Results back to the cover, while it fades out.
    @State private var hasLeft = false
    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false

    /// The quiz cover's close: Done.
    private let done: @MainActor () -> Void
    /// The quiz cover's fresh draw from the same pool: false when it drew nothing.
    private let sameSetupAgain: @MainActor () -> Bool
    /// The quiz cover's run of the misses, asked as they were.
    private let drillAgain: @MainActor ([Question]) -> Void
    /// The two services the peek's model is handed.
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    /// How the peek's grid labels its rows.
    private let fullTableLabelling: ParadigmGridLabelling

    /// Used by: QuizCoverScreen, and the preview below.
    init(run: QuizRun, stats: StatsService, done: @escaping @MainActor () -> Void,
         sameSetupAgain: @escaping @MainActor () -> Bool, drillAgain: @escaping @MainActor ([Question]) -> Void,
         lexicon: LexiconService, conjugation: ConjugationService, fullTableLabelling: ParadigmGridLabelling,
         doerRowName: DoerRowName) {
        _model = State(initialValue: ResultsModel(finished: run, doerRowName: doerRowName, stats: stats, now: .now))
        self.done = done
        self.sameSetupAgain = sameSetupAgain
        self.drillAgain = drillAgain
        self.lexicon = lexicon
        self.conjugation = conjugation
        self.fullTableLabelling = fullTableLabelling
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Midad.space4) {
                ScreenTitle(ResultsCopy.title)
                ResultsScoreSection(scoreFraction: model.scoreFraction, setupLabel: model.setupLabel)
                if !model.misses.isEmpty {
                    ResultsMissesSection(heading: model.missesHeading, misses: model.misses, seeTheTable: openPeek)
                }
                if !model.byQuestion.isEmpty {
                    ResultsByQuestionSection(rows: model.byQuestion, rowName: model.rowName(of:))
                }
                if !model.vocabulary.isEmpty {
                    ResultsVocabularySection(entries: model.vocabulary)
                }
                ResultsStreakLine(line: model.streakLine)
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space2)
            .padding(.bottom, Midad.space6)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ResultsButtonsSection(exits: model.exits, sameSetupGaveNothing: sameSetupGaveNothing, leave: leave)
        }
        .background(Midad.ground)
        .overlay { peekLayer }
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
    }

    /// The Full table peek over everything, while it is open.
    ///
    /// Used by: the body, as its overlay.
    private var peekLayer: some View {
        ZStack {
            // The peek rises and goes back down itself, so it comes in and out with no transition.
            if let peek {
                FullTablePeek(citation: peek.citation, chartLabel: peek.chartLabel, layout: peek.layout,
                              cells: peek.cells, columnHeads: QuizCopy.peekColumnHeads,
                              rowHeads: QuizCopy.peekRowHeads,
                              labelling: fullTableLabelling,
                              backLabel: ResultsCopy.backToResults) { self.peek = nil }
            }
        }
    }

    /// Opens the peek on a miss's chart.
    ///
    /// Used by: each miss card's See the table.
    private func openPeek(_ chart: QuizModel.FullTableChart) {
        peek = QuizPeekModel(chart: chart, lexicon: lexicon, conjugation: conjugation)
    }

    /// Hands a way out to the quiz cover, once. Same setup again that drew no
    /// question leaves Results up and says so. A Write the word replay on a phone
    /// with no Arabic keyboard starts nothing and asks for it, as Practice's Start
    /// does. A second tap while Results fades out does nothing.
    ///
    /// Used by: the buttons.
    private func leave(_ exit: ResultsModel.Exit) {
        guard !hasLeft else { return }
        switch exit {
        case .drillTheMisses, .sameSetupAgain:
            let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
            if model.quizType.needsArabicKeyboard(installedKeyboardLanguages: installedKeyboardLanguages) {
                asksForArabicKeyboard = true
                return
            }
        case .done:
            break
        }
        switch exit {
        case .drillTheMisses(let questions):
            hasLeft = true
            drillAgain(questions)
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
/// row's first chip, over a history kept in memory.
///
/// Used by: the previews below.
@MainActor private func previewResults() -> some View {
    let lexicon = try! LexiconService.load()
    let conjugation = try! ConjugationService.load()
    let history = try! ModelContainer(for: Schema(versionedSchema: HistorySchemaV1.self),
                                      configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let pool = WordPool(plan: PlanDraft.firstOpen(length: .fixed(4)).plan(playableTypes: [.salim]),
                        lexicon: lexicon, conjugation: conjugation)
    let run = QuizRun.start(drawingFrom: pool, as: .preset(.salim), recorder: NoHistoryRecorder(),
                            random: SystemRandomNumberGenerator(), now: Date.init)!
    while true {
        guard case .parse(let rows) = run.currentQuestion.response else { break }
        for row in rows { run.pick(row.options[0].key, in: row.axis) }
        run.check()
        guard run.hasNext else { break }
        run.advance()
    }
    run.end()
    return ResultsScreen(run: run, stats: StatsService(context: history.mainContext, calendar: .current),
                         done: {}, sameSetupAgain: { false }, drillAgain: { _ in },
                         lexicon: lexicon, conjugation: conjugation, fullTableLabelling: Settings().fullTableLabelling,
                         doerRowName: .pronoun)
}

#Preview("ResultsScreen") { previewResults() }

#Preview("ResultsScreen · Night") { previewResults().preferredColorScheme(.dark) }
#endif
