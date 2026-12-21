// The Practice tab: a title, a line under it, three cards, one open at a time, and the ?, the length and Start floating above the tab bar.

import SarfCore
import SarfQuiz
import SwiftUI
import UIKit

/// Describes a pool of words and starts a quiz on it. Three cards (the kind of
/// question, the verbs, the charts) each show their answer closed and their controls
/// open, one open at a time. The controls change the draft through the model; the
/// length and Start float above the tab bar while the page scrolls under them. Start
/// asks the model, which plays the draft's count through `openQuiz`. This lays out the
/// cards, reads which keyboards the student has added, puts up the sheet asking
/// for the Arabic one, and puts up the pop-up that lists what the setup asks. For the
/// tour drawn over it, it reports where its parts are and opens the card a step opens.
///
///     Practice
///     Build a quiz on exactly the ṣarf you want to practise.
///     What kind of question     Break down the word                  ⌄
///     Which verbs               Sound · Forms I, II, X               ⌄
///     Which charts              māḍī · muḍāriʿ · maʿrūf · marfūʿ     ⌄
///     ─ ─ ─ ─ ─ fade, floating ─ ─ ─ ─ ─
///     (i) ( 5 | 15 | ∞ )  (        Start        )      ? while the setting is on
///
/// A student who has not covered everything sees only choices they have covered, and a
/// line at the foot of the verbs and charts cards that opens the sheet of what is left. A
/// card with nothing to choose is short, and does not open.
///
/// Used by: RootView (the Practice tab).
struct PracticeScreen: View {
    let model: PracticeModel
    /// The "Show what a setup asks" setting, read each time the screen draws, so a
    /// change on More shows here with no relaunch. On, the floating row starts with an ?.
    let showsWhatASetupAsks: @MainActor () -> Bool
    /// The word on the doer's row, read each time the screen draws, so a change on the
    /// debug page shows here with no relaunch. The setup pop-up names the row with it.
    let doerRowName: @MainActor () -> DoerRowName
    /// Puts the quiz cover up on a run drawn from the pool, and says what came of
    /// it: the app model's openQuiz.
    let openQuiz: @MainActor (WordPool, SessionKind) -> QuizOpening
    /// The Practice tour, read each time the screen draws, so a step that opens a card
    /// opens it here; nil when it is not up.
    let guide: @MainActor () -> PracticeGuide?
    /// Where the tour's targets are; the screen reports its cards and the row's parts.
    let guideFrames: PracticeGuideFrames
    /// Where a topic just covered is saved. What is drawn reads the model's coverage.
    let coverageStore: CoverageStore
    /// The words that show what each table is.
    let coverageExamples: CoverageExamples
    /// Opens the whole list of what is covered: the app model's.
    let openCoverageList: () -> Void

    // CHOICE: the open card is the screen's own state, so every card starts closed
    // at launch and the open one stays open across a tab switch, as the draft does.
    /// The card open now, or nil when all three are closed.
    @State private var openCard: PracticeCard?
    /// The card that was open when a tour step opened another, put back when the step ends.
    @State private var openCardBeforeGuide: PracticeCard?
    /// Whether the sheet asking for the Arabic keyboard is up.
    @State private var asksForArabicKeyboard = false
    /// Whether the pop-up listing what the setup asks is up.
    @State private var showsSetupAsks = false
    /// Which list of what is not covered yet is up, or nil when none is.
    @State private var notCoveredTopic: NotCoveredYetTopic?
    /// Whether the whole list opens once the sheet of what is not covered yet has gone.
    @State private var opensCoverageListNext = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// The scroll position of the title, the top of the page.
    private static let pageTop = "pageTop"

    var body: some View {
        ScrollViewReader { proxy in
            page
                .onChange(of: guide()?.shownStep?.step.place, initial: true) { left, shown in
                    followGuide(from: left, to: shown, scrolling: proxy)
                }
        }
        .background(Midad.ground)
        .groundBehindTheStatusBar()
        // The page scrolls under the floating row, and its end clears it.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PracticeStartRowSection(model: model,
                                    openSetupAsks: showsWhatASetupAsks() ? { showsSetupAsks = true } : nil,
                                    guideFrames: guideFrames,
                                    guideStep: guide()?.shownStep) {
                Task { await start() }
            }
        }
        // The tab bar starts where the page ends; the tour blurs it from there.
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { guideFrames.placePageBottom(at: $0) }
        // A setting or the coverage changed on another tab can change what the draft plays.
        .onAppear { model.followCoverage() }
        // Changed from here: the sheet's Add, or the whole list's Done.
        .onChange(of: model.coverage()) { model.followCoverage() }
        .arabicKeyboardSheet(isPresented: $asksForArabicKeyboard)
        .sheet(isPresented: $showsSetupAsks) {
            // The ? is in the row, which waits for the first count, so there is one to show.
            if let counted = model.counted {
                PracticeSetupAsksSheet(counted: counted, draft: model.draft, playableTypes: model.playableTypes(),
                                       partial: partial, doerRowName: doerRowName()) { showsSetupAsks = false }
            }
        }
        // The whole list goes up only once this sheet is down, since one covers the other.
        .sheet(item: $notCoveredTopic, onDismiss: openCoverageListIfAsked) { topic in
            NotCoveredYetSheet(topic: topic, coverage: coverageStore, examples: coverageExamples,
                               playableTypes: model.playableTypes(),
                               seeWholeList: {
                                   opensCoverageListNext = true
                                   notCoveredTopic = nil
                               },
                               close: { notCoveredTopic = nil })
        }
    }

    /// What the student has covered, or nil when nothing is left out and every card is whole.
    private var partial: PracticePartialCoverage? {
        model.partialCoverage(examples: coverageExamples)
    }

    private func openCoverageListIfAsked() {
        guard opensCoverageListNext else { return }
        opensCoverageListNext = false
        openCoverageList()
    }

    /// The title and the three cards, scrolling.
    private var page: some View {
        ScrollView {
            // CHOICE: `space5` between the cards, closed or open, roomier than the
            // design's 12pt, as the owner asked.
            VStack(alignment: .leading, spacing: Midad.space5) {
                ScreenTitle(PracticeWording.screenTitle, line: PracticeWording.screenLine)
                    .id(Self.pageTop)
                    .blurredBehindPopUp(guide()?.shownStep != nil, reduceMotion: reduceMotion)
                card(.quizType, answer: PracticeCardAnswers.quizType(model.draft)) {
                    PracticeQuizTypeSection(model: model, partial: partial)
                }
                card(.verbs, answer: PracticeCardAnswers.verbs(model.draft, playableTypes: model.playableTypes(),
                                                               partial: partial)) {
                    ChipGroupStack {
                        if partial?.drawsVerbTypes ?? true { PracticeVerbTypeSection(model: model, partial: partial) }
                        if partial?.drawsForms ?? true { PracticeFormSection(model: model, partial: partial) }
                    }
                }
                // Derived nouns sit in no chart, so the third card holds their kinds instead.
                card(.charts, answer: PracticeCardAnswers.thirdCard(model.draft, partial: partial)) {
                    if model.draft.chartAxesApply {
                        PracticeChartScopeSection(model: model, partial: partial)
                    } else {
                        PracticeDerivedNounTypeSection(model: model)
                    }
                }
            }
            .padding(.horizontal, Midad.space4)
            .padding(.top, Midad.space6)
            .padding(.bottom, Midad.space6)
        }
    }

    // CHOICE: the card a step opened closes when the step ends, Next or Skip, so the
    // screen is as it was before the tour.
    /// Opens the card a tour step opens and scrolls it into view above the row; when
    /// that step ends, puts back the card that was open before and the top of the page.
    ///
    ///     .pointsAt(charts card) → .opens(.charts)    charts opens, scrolled up
    ///     .opens(.charts) → .pointsAt(?)              charts closes, back to the top
    private func followGuide(from left: PracticeGuidePlace?, to shown: PracticeGuidePlace?,
                             scrolling proxy: ScrollViewProxy) {
        if case .opens = left {
            withAnimation { openCard = openCardBeforeGuide }
            Task { withAnimation { proxy.scrollTo(Self.pageTop, anchor: .top) } }
        }
        if case .opens(let card) = shown {
            openCardBeforeGuide = openCard
            // Scrolled once the card has opened, so its whole height is laid out.
            withAnimation { openCard = card } completion: {
                withAnimation { proxy.scrollTo(card, anchor: .bottom) }
            }
        }
    }

    /// One of the three cards: short when the student has covered nothing to choose
    /// between, and one that opens otherwise.
    @ViewBuilder
    private func card(_ card: PracticeCard, answer: [PillLabel],
                      @ViewBuilder controls: () -> some View) -> some View {
        Group {
            if isShort(card) {
                PracticeShortCard(title: PracticeWording.title(of: card, for: model.draft),
                                  notCoveredYet: notCoveredYetRow(of: card)) {
                    shortCardContent(card, answer: answer)
                }
            } else {
                openingCard(card, answer: answer, controls: controls)
            }
        }
        .id(card)
        .practiceGuideFrame(.card(card), in: guideFrames)
        .blurredBehindPopUp(guide()?.shownStep.map { !$0.lights(.card(card)) } ?? false, reduceMotion: reduceMotion)
    }

    /// A card that opens: its title, its line while every card is closed, its answer, and
    /// its controls while it is the open one.
    private func openingCard(_ card: PracticeCard, answer: [PillLabel],
                             @ViewBuilder controls: () -> some View) -> some View {
        // A card that has turned short since it was opened no longer counts as open.
        let openCard = openCard.flatMap { isShort($0) ? nil : $0 }
        return DisclosureCard(
            PracticeWording.title(of: card, for: model.draft),
            line: PracticeCard.closedCardsShowTheirLine(whileOpen: openCard)
                ? PracticeWording.line(of: card, for: model.draft, partial: partial) : nil,
            answer: answer,
            isExpanded: openCard == card,
            disclosure: PracticeWording.cardDisclosure,
            notCoveredYet: notCoveredYetRow(of: card),
            toggle: { self.openCard = PracticeCard.open(afterTapping: card, whileOpen: openCard) },
            content: controls)
    }

    /// What a short card holds: the one table covered with its first words, or the answer
    /// as the pills a closed card shows.
    @ViewBuilder
    private func shortCardContent(_ card: PracticeCard, answer: [PillLabel]) -> some View {
        if card == .charts, let table = partial?.onlyChartTable {
            TopicCard(table.term.english, termLatin: table.latinName, termArabic: table.term.arabic,
                      words: coverageExamples.words(for: table), accessory: nil)
        } else {
            FlowLayout {
                ForEach(answer.indices, id: \.self) { Pill(answer[$0]) }
            }
        }
    }

    private func isShort(_ card: PracticeCard) -> Bool {
        partial?.isShort(card, for: model.draft) ?? false
    }

    /// The line at a card's foot naming what is not covered yet; nil when the card leaves
    /// nothing out. It opens the sheet of the card's own list.
    private func notCoveredYetRow(of card: PracticeCard) -> NotCoveredYetRow? {
        guard let partial, let topic = card.notCoveredYetTopic,
              let detail = PracticeNotCoveredWording.detail(of: card, partial: partial) else { return nil }
        return NotCoveredYetRow(PracticeNotCoveredWording.title, detail: detail) { notCoveredTopic = topic }
    }

    /// Hands the model the languages of the keyboards the student has added, and
    /// puts the sheet up when Write the word needs the Arabic one. Every other
    /// outcome shows itself: the cover goes up, or the row says no question was drawn.
    ///
    /// Used by: the floating row's Start.
    private func start() async {
        let installedKeyboardLanguages = UITextInputMode.activeInputModes.compactMap(\.primaryLanguage)
        let outcome = await model.start(installedKeyboardLanguages: installedKeyboardLanguages, openQuiz: openQuiz)
        if outcome == .needsArabicKeyboard {
            asksForArabicKeyboard = true
        }
    }
}

#if DEBUG
private extension CoverageExamples {
    /// The examples from the real verbs.
    static var preview: CoverageExamples {
        make(lexicon: try! LexiconService.load(), conjugation: try! ConjugationService.load())
    }
}

#Preview("PracticeScreen · first open, Paper") {
    PracticeScreen(model: .preview(), showsWhatASetupAsks: { false }, doerRowName: { .pronoun }, openQuiz: { _, _ in .gaveNoQuestion },
                   guide: { nil }, guideFrames: PracticeGuideFrames(), coverageStore: CoverageStore(storage: CoverageStorageInMemory()),
                   coverageExamples: .preview, openCoverageList: {})
}

#Preview("PracticeScreen · the amr alone, Night") {
    PracticeScreen(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
    }, showsWhatASetupAsks: { false }, doerRowName: { .pronoun }, openQuiz: { _, _ in .gaveNoQuestion },
                   guide: { nil }, guideFrames: PracticeGuideFrames(), coverageStore: CoverageStore(storage: CoverageStorageInMemory()),
                   coverageExamples: .preview, openCoverageList: {})
    .preferredColorScheme(.dark)
}

#Preview("PracticeScreen · derived nouns, Paper") {
    PracticeScreen(model: .preview { draft, _ in draft.quizType = .derived },
                   showsWhatASetupAsks: { true }, doerRowName: { .pronoun }, openQuiz: { _, _ in .gaveNoQuestion },
                   guide: { nil }, guideFrames: PracticeGuideFrames(), coverageStore: CoverageStore(storage: CoverageStorageInMemory()),
                   coverageExamples: .preview, openCoverageList: {})
}

#Preview("PracticeScreen · the ? button, Paper") {
    PracticeScreen(model: .preview(), showsWhatASetupAsks: { true }, doerRowName: { .pronoun }, openQuiz: { _, _ in .gaveNoQuestion },
                   guide: { nil }, guideFrames: PracticeGuideFrames(), coverageStore: CoverageStore(storage: CoverageStorageInMemory()),
                   coverageExamples: .preview, openCoverageList: {})
}

#Preview("PracticeScreen · nothing in scope, Paper") {
    PracticeScreen(model: .preview { draft, _ in
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
    }, showsWhatASetupAsks: { false }, doerRowName: { .pronoun }, openQuiz: { _, _ in .gaveNoQuestion },
                   guide: { nil }, guideFrames: PracticeGuideFrames(), coverageStore: CoverageStore(storage: CoverageStorageInMemory()),
                   coverageExamples: .preview, openCoverageList: {})
}
#endif
