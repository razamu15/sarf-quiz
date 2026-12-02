// The setup bar from a real count: the count in its unit, the live kinds in the rules' order or the line to widen, the line for a start that drew no question, each retired kind with its rule's reason, the closed line each of those gives, the layout the setting picks, the lengths, the length row's reads and taps, each word drawn in its place in both layouts, and the drawn bar's length row and Start tapped.
//
// The counts and kinds are relevance.js's for the same plans (product-spec/screens/03-practice.md's table, and
// Fixtures/plan-pools.json in SarfQuiz's tests).

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeSetupBarSectionTests {
    let rig: PracticeRig
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    let shipped: [VerbType]

    init() throws {
        rig = try PracticeRig()
        shipped = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                             conjugation: rig.conjugation)
    }

    /// The draft counted as the Practice model counts it.
    private func counted(_ draft: PlanDraft, doerQuestionStyle: DoerQuestionStyle = .pronoun) -> CountedSetup {
        rig.counter.count(draft.plan(playableTypes: shipped), doerQuestionStyle: doerQuestionStyle)
    }

    @Test func onFirstOpenTheBarAsksThreeRowsOfFourteenHundredWords() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        let count = PracticeSetupBarSection.count(of: counted)
        #expect(count.figure == "≈ 1,400")
        #expect(count.unit == "words")
        #expect(PracticeSetupBarSection.asks(counted) == .liveKinds([.form, .tense, .doer]))
        #expect(PracticeSetupBarSection.asks(counted).canStart)
        #expect(PracticeSetupBarSection.retired(counted.relevance) == [
            RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            RetiredQuestionKind("Voice", reason: "only one voice reachable"),
        ])
    }

    /// With the doer asked by gender, person and number, the bar ticks those three in
    /// place of the doer, and the closed line says so in short labels.
    @Test func withTheSplitStyleTheBarAsksGenderPersonAndNumber() {
        let counted = counted(.firstOpen(length: .fixed(10)), doerQuestionStyle: .genderPersonNumber)
        #expect(PracticeSetupBarSection.count(of: counted).figure == "≈ 1,400")
        #expect(PracticeSetupBarSection.asks(counted) == .liveKinds([.form, .tense, .gender, .person, .number]))
        #expect(PracticeSetupBarSection.retired(counted.relevance) == [
            RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            RetiredQuestionKind("Voice", reason: "only one voice reachable"),
        ])
        #expect(closedLine(counted).line == "≈ 1,400 words · Form · Tense · Gender · Person · Number")
    }

    /// Majhūl brings the Voice row back, and it leaves the retired lines.
    @Test func addingMajhulAsksVoice() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Voice.majhul)
        let counted = counted(draft)
        #expect(PracticeSetupBarSection.count(of: counted).figure == "≈ 2,548")
        #expect(PracticeSetupBarSection.asks(counted) == .liveKinds([.form, .tense, .voice, .doer]))
        #expect(PracticeSetupBarSection.retired(counted.relevance) == [
            RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
        ])
    }

    /// Dropping the māḍī retires Tense too, after Form in the rules' order.
    @Test func droppingTheMadiRetiresTense() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.madi)
        let counted = counted(draft)
        #expect(PracticeSetupBarSection.count(of: counted).figure == "≈ 700")
        #expect(PracticeSetupBarSection.asks(counted) == .liveKinds([.form, .doer]))
        #expect(PracticeSetupBarSection.retired(counted.relevance) == [
            RetiredQuestionKind("Tense", reason: "only one tense selected"),
            RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            RetiredQuestionKind("Voice", reason: "only one voice reachable"),
        ])
    }

    /// Every tense, both voices and every mood: all five kinds live, in the rules'
    /// order, and none retired.
    @Test func theWidestSetupAsksAllFiveKindsInTheRulesOrder() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.nasb)
        draft.toggle(Mood.jazm)
        let counted = counted(draft)
        #expect(PracticeSetupBarSection.count(of: counted).figure == "≈ 5,396")
        #expect(PracticeSetupBarSection.asks(counted)
            == .liveKinds([.form, .tense, .mood, .voice, .doer]))
        #expect(PracticeSetupBarSection.retired(counted.relevance).isEmpty)
    }

    /// Derived nouns count questions, one per noun for each live kind.
    @Test func derivedNounsCountQuestions() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .derived
        let counted = counted(draft)
        let count = PracticeSetupBarSection.count(of: counted)
        #expect(count.figure == "≈ 423")
        #expect(count.unit == "questions")
        #expect(PracticeSetupBarSection.asks(counted)
            == .liveKinds([.derivedPick, .derivedKind, .derivedForm]))
        #expect(PracticeSetupBarSection.retired(counted.relevance).isEmpty)
    }

    /// No tense ticked gives a parse session nothing: the line, every row's reason,
    /// and Start off.
    @Test func aSetupWithNoWordSaysNothingAndListsEveryReason() {
        let counted = counted(.firstOpen(ticking: []))
        let count = PracticeSetupBarSection.count(of: counted)
        #expect(count.figure == "Nothing")
        #expect(count.unit == "in scope")
        #expect(PracticeSetupBarSection.asks(counted) == .nothing("Nothing — widen the selection"))
        #expect(!PracticeSetupBarSection.asks(counted).canStart)
        #expect(PracticeSetupBarSection.retired(counted.relevance) == [
            RetiredQuestionKind("Form", reason: "only one form selected"),
            RetiredQuestionKind("Tense", reason: "only one tense selected"),
            RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state"),
            RetiredQuestionKind("Voice", reason: "only one voice reachable"),
            RetiredQuestionKind("Who the doer can be", reason: "only one pronoun reachable"),
        ])
    }

    /// Write the word is always live, yet with no tense there is no word to write:
    /// the bar says Nothing, with no tick, and Start is off.
    @Test func aSetupWithNoQuestionSaysNothingThoughAKindIsLive() {
        var draft = PlanDraft.firstOpen(ticking: [])
        draft.quizType = .produce
        let counted = counted(draft)
        #expect(counted.relevance.liveCategories == [.produce])
        #expect(PracticeSetupBarSection.count(of: counted).figure == "Nothing")
        #expect(PracticeSetupBarSection.asks(counted) == .nothing("Nothing — widen the selection"))
        #expect(!PracticeSetupBarSection.asks(counted).canStart)
    }

    /// After a Start that drew no question, the bar says so in place of the live kinds
    /// and Start is off; an empty count keeps its own line; with no such Start the bar
    /// asks as the count does.
    @Test func aStartThatDrewNoQuestionSaysSoAndTurnsStartOff() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        let asks = PracticeSetupBarSection.asks(counted, startGaveNoQuestion: true)
        #expect(asks == .nothing("No question could be drawn — widen the selection"))
        #expect(!asks.canStart)
        #expect(PracticeSetupBarSection.asks(counted, startGaveNoQuestion: false)
            == .liveKinds([.form, .tense, .doer]))
        let empty = self.counted(.firstOpen(ticking: []))
        #expect(PracticeSetupBarSection.asks(empty, startGaveNoQuestion: true)
            == .nothing("Nothing — widen the selection"))
    }

    /// The closed line the section's words give for a count, with the note for what is retired.
    private func closedLine(_ counted: CountedSetup, startGaveNoQuestion: Bool = false) -> SetupBarSummary {
        let count = PracticeSetupBarSection.count(of: counted)
        return SetupBarSummary(
            count: count.figure, countLabel: count.unit,
            asks: PracticeSetupBarSection.asks(counted, startGaveNoQuestion: startGaveNoQuestion),
            notAsked: PracticeWording.notAsked(PracticeSetupBarSection.retired(counted.relevance).count))
    }

    /// First open: the count, three kinds and a note that two are not asked.
    @Test func theClosedLineOfTheFirstOpenNamesTheKindsAndWhatIsNotAsked() {
        let line = closedLine(counted(.firstOpen(length: .fixed(10))))
        #expect(line.line == "≈ 1,400 words · Form · Tense · Doer")
        #expect(line.noteText == "· 2 not asked")
    }

    /// Every kind live: no note.
    @Test func theClosedLineOfTheWidestSetupHasNoNote() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.nasb)
        draft.toggle(Mood.jazm)
        let line = closedLine(counted(draft))
        #expect(line.line == "≈ 5,396 words · Form · Tense · Iʿrāb · Voice · Doer")
        #expect(line.noteText == nil)
    }

    /// A setup that gives no question: its line alone, though every kind is retired.
    @Test func theClosedLineOfAnEmptySetupIsTheWidenLine() {
        let line = closedLine(counted(.firstOpen(ticking: [])))
        #expect(line == .blocked(line: "Nothing — widen the selection"))
        #expect(line.noteText == nil)
    }

    /// A Start that drew no question: the count's own line is replaced by the one saying so.
    @Test func theClosedLineAfterAStartThatDrewNothingIsThatLine() {
        let line = closedLine(counted(.firstOpen(length: .fixed(10))), startGaveNoQuestion: true)
        #expect(line == .blocked(line: "No question could be drawn — widen the selection"))
    }

    @Test func theNotAskedNoteCountsTheRetiredKinds() {
        #expect(PracticeWording.notAsked(0) == nil)
        #expect(PracticeWording.notAsked(1) == "1 not asked")
        #expect(PracticeWording.notAsked(3) == "3 not asked")
    }

    @Test func theLengthsAreFiveFifteenAndEndless() {
        let lengths = PracticeSetupBarSection.lengths
        #expect(lengths.map(\.value) == [.fixed(5), .fixed(15), .endless])
        #expect(lengths.map(\.english) == ["5", "15", "∞"])
        #expect(lengths.allSatisfy { $0.arabic == nil && $0.isEnabled })
    }

    /// The length row shows the draft's length, and a tap chooses the one tapped.
    @Test func theLengthRowReadsTheDraftAndChoosesTheTap() {
        let chosen = TapRecorder<QuizPlan.Length>()
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.length = .fixed(20)
        let length = PracticeSetupBarSection.length(draft, choose: chosen.record)
        #expect(length.wrappedValue == .fixed(20))
        length.wrappedValue = .endless
        length.wrappedValue = .fixed(5)
        #expect(chosen.values == [.endless, .fixed(5)])
    }

    /// Through the model: a tap on the length row changes the draft's length.
    @Test func aLengthTapReachesTheDraft() async {
        let model = rig.model(recount: rig.counter.recount)
        PracticeSetupBarSection.length(model.draft, choose: model.choose).wrappedValue = .endless
        #expect(model.draft.length == .endless)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    // MARK: The layout the setting picks

    /// Off: the count on Start, with nothing else to carry.
    @Test func withTheSettingOffTheCountIsOnStart() {
        let mode = PracticeSetupBarSection.mode(showsWhatASetupAsks: false, retired: [Self.voice],
                                                isExpanded: .constant(false))
        guard case .countOnStart = mode else {
            Issue.record("the setting off gives the count on Start")
            return
        }
    }

    /// On: the asks line, with Practice's heading, the retired kinds, their note, and
    /// the panel's state as the section holds it.
    @Test func withTheSettingOnTheBarHasTheAsksLine() throws {
        var isExpanded = true
        let mode = PracticeSetupBarSection.mode(
            showsWhatASetupAsks: true, retired: [Self.voice, Self.mood],
            isExpanded: Binding(get: { isExpanded }, set: { isExpanded = $0 }))
        guard case .asksLine(let line) = mode else {
            Issue.record("the setting on gives the asks line")
            return
        }
        #expect(line.heading == "This setup asks")
        #expect(line.retired == [Self.voice, Self.mood])
        #expect(line.notAsked == "2 not asked")
        #expect(line.disclosure == PracticeWording.setupBarDisclosure)
        #expect(line.isExpanded.wrappedValue)
        line.isExpanded.wrappedValue = false
        #expect(!isExpanded)
    }

    private static let voice = RetiredQuestionKind("Voice", reason: "only one voice reachable")
    private static let mood = RetiredQuestionKind("Iʿrāb", reason: "iʿrāb needs the muḍāriʿ in more than one state")

    // MARK: Drawn

    /// The lengths as the section offers them, written out.
    private static let drawnLengths = [Segment(QuizPlan.Length.fixed(5), english: "5"),
                                       Segment(.fixed(15), english: "15"), Segment(.endless, english: "∞")]

    /// A bar drawn from words given here, in either layout, at 390pt.
    private func bar(count: String, countLabel: String, asks: SetupBarAsks = .liveKinds([.form, .tense, .doer]),
                     asksLine: Bool) -> some View {
        let mode: SetupBarMode = asksLine
            ? .asksLine(SetupBarAsksLine(
                heading: "This setup asks", retired: [Self.mood, Self.voice], notAsked: "2 not asked",
                disclosure: DisclosureWords(expanded: "Expanded", collapsed: "Collapsed",
                                            hint: "Shows or hides each kind, and why some are not asked"),
                isExpanded: .constant(false)))
            : .countOnStart
        return SetupBar(count: count, countLabel: countLabel, asks: asks, mode: mode,
                        lengthLabel: "How many", lengths: Self.drawnLengths, length: .constant(.fixed(10)),
                        startLabel: "Start") {}
            .frame(width: 390)
    }

    // CHOICE: the section is checked against a SetupBar drawn from words given here,
    // pixel for pixel, not read through Mirror, which would lean on the component's
    // private field names.
    /// On first open, setting off, the section draws the count on Start: the figure
    /// before its unit, and the length.
    @Test func onFirstOpenTheSectionDrawsTheCountOnStart() throws {
        let model = rig.model(recount: rig.counter.recount)
        let drawn = try RenderedView(PracticeSetupBarSection(model: model, showsWhatASetupAsks: false, start: {})
            .frame(width: 390))
        #expect(try drawn.difference(from: RenderedView(bar(count: "≈ 1,400", countLabel: "words",
                                                            asksLine: false))).area == 0)
        // The comparison sees the figure and its unit swapped, so a match above means something.
        #expect(try drawn.difference(from: RenderedView(bar(count: "words", countLabel: "≈ 1,400",
                                                            asksLine: false))).area > 0)
        // The other layout is a line taller.
        #expect(try RenderedView(bar(count: "≈ 1,400", countLabel: "words", asksLine: true)).size.height
            > drawn.size.height + 30)
    }

    /// With the setting on, the section draws the closed asks line with each word in
    /// its place: the figure before its unit, the kinds, the note, and the length.
    @Test func withTheSettingOnTheSectionDrawsTheAsksLine() throws {
        let model = rig.model(recount: rig.counter.recount)
        let drawn = try RenderedView(PracticeSetupBarSection(model: model, showsWhatASetupAsks: true, start: {})
            .frame(width: 390))
        #expect(try drawn.difference(from: RenderedView(bar(count: "≈ 1,400", countLabel: "words",
                                                            asksLine: true))).area == 0)
        #expect(try drawn.difference(from: RenderedView(bar(count: "words", countLabel: "≈ 1,400",
                                                            asksLine: true))).area > 0)
    }

    /// A setup that gives no question, setting off: the widen line above the row and
    /// Start off, as the bar draws them from those words.
    @Test func withNothingInScopeTheSectionSaysWhyAboveTheRow() async throws {
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        #expect(await HeldRecount.ended(model.runningRecount))
        let drawn = try RenderedView(PracticeSetupBarSection(model: model, showsWhatASetupAsks: false, start: {})
            .frame(width: 390))
        #expect(try drawn.difference(from: RenderedView(bar(
            count: "Nothing", countLabel: "in scope", asks: .nothing("Nothing — widen the selection"),
            asksLine: false))).area == 0)
    }

    // CHOICE: a drawing can't see a tap, so the length row's binding and Start are
    // found in the bar the section draws by their type, never by a private field's
    // name, and tapped.
    /// The bar the section draws chooses through the model and starts through the
    /// screen: a length tap reaches the draft, and Start runs the screen's closure.
    @Test func theBarTheSectionDrawsChoosesALengthAndStarts() async throws {
        let model = rig.model(recount: rig.counter.recount)
        var starts = 0
        // The one SetupBar the section hands over; the closures beside it, such as the
        // screen-appearance reset, are not Start.
        let section = PracticeSetupBarSection(model: model, showsWhatASetupAsks: false) { starts += 1 }
        let bars = StoredValues.all(SetupBar<QuizPlan.Length>.self, in: section.body)
        try #require(bars.count == 1)
        let bar = bars[0]
        let lengthRows = StoredValues.all(Binding<QuizPlan.Length>.self, in: bar)
        try #require(lengthRows.count == 1)
        lengthRows[0].wrappedValue = .endless
        #expect(model.draft.length == .endless)
        let startActions = StoredValues.all((() -> Void).self, in: bar)
        try #require(startActions.count == 1)
        startActions[0]()
        #expect(starts == 1)
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
