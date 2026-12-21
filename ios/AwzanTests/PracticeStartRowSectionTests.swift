// The floating row from a real count: Start ready on a setup that gives a question, off with the line to widen on one that gives none, off with its own line after a Start that drew nothing; the lengths, their reads and taps; the drawn row; and the row's length and Start tapped.
//
// The counts are relevance.js's for the same plans (product-spec/screens/03-practice.md's table, and
// Fixtures/plan-pools.json in SarfQuiz's tests).

import SarfCore
import SarfQuiz
import SwiftUI
import Testing
@testable import Awzan

@MainActor
struct PracticeStartRowSectionTests {
    let rig: PracticeRig
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    let shipped: [VerbType]

    init() throws {
        rig = try PracticeRig()
        shipped = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                             conjugation: rig.conjugation)
    }

    /// The draft counted as the Practice model counts it.
    private func counted(_ draft: PlanDraft) -> CountedSetup {
        rig.counter.count(draft.plan(playableTypes: shipped, covered: nil), doerQuestionChoice: .pronoun)
    }

    /// Whether Start can run for a draft, as the row works it out.
    private func availability(_ draft: PlanDraft, startGaveNoQuestion: Bool = false) -> StartAvailability {
        PracticeStartRowSection.availability(counted(draft),
                                             emptyRow: PracticeEmptyRow.first(in: draft, playableTypes: shipped),
                                             startGaveNoQuestion: startGaveNoQuestion)
    }

    @Test func onFirstOpenStartIsReady() {
        #expect(!counted(.firstOpen(length: .fixed(10))).isEmpty)
        #expect(availability(.firstOpen(length: .fixed(10))) == .ready)
    }

    /// No tense ticked gives a parse session nothing: Start is off and names the row to tick.
    @Test func aSetupWithNoWordNamesTheRowToTick() {
        #expect(availability(.firstOpen(ticking: [])) == .blocked(reason: "Select a tense"))
    }

    /// Write the word is always live, yet with no tense there is no word to write.
    @Test func aSetupWithNoQuestionNamesTheRowThoughAKindIsLive() {
        var draft = PlanDraft.firstOpen(ticking: [])
        draft.quizType = .produce
        #expect(counted(draft).relevance.liveCategories == [.produce])
        #expect(availability(draft) == .blocked(reason: "Select a tense"))
    }

    /// An empty count with every row ticked says to widen the selection.
    @Test func anEmptyCountWithNoEmptyRowSaysToWiden() {
        #expect(PracticeStartRowSection.availability(counted(.firstOpen(ticking: [])), emptyRow: nil,
                                                     startGaveNoQuestion: false)
            == .blocked(reason: "Nothing — widen the selection"))
    }

    /// After a Start that drew no question, Start is off and says so; an empty count
    /// keeps its own line.
    @Test func aStartThatDrewNoQuestionSaysSo() {
        #expect(availability(.firstOpen(length: .fixed(10)), startGaveNoQuestion: true)
            == .blocked(reason: "No question could be drawn — widen the selection"))
        #expect(availability(.firstOpen(ticking: []), startGaveNoQuestion: true)
            == .blocked(reason: "Select a tense"))
    }

    @Test func theLengthsAreFiveFifteenAndEndless() {
        let lengths = PracticeStartRowSection.lengths
        #expect(lengths.map(\.value) == [.fixed(5), .fixed(15), .endless])
        #expect(lengths.map(\.english) == ["5", "15", "∞"])
        #expect(lengths.allSatisfy { $0.arabic == nil && $0.isEnabled })
    }

    /// A screen reader says "Endless" for the ∞ length and reads 5 and 15 as drawn.
    @Test func theEndlessLengthIsReadOutAsEndless() {
        #expect(PracticeStartRowSection.lengths.map(\.spokenName) == [nil, nil, "Endless"])
    }

    /// The lengths show the draft's length, and a tap chooses the one tapped.
    @Test func theLengthsReadTheDraftAndChooseTheTap() {
        let chosen = TapRecorder<QuizPlan.Length>()
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.length = .fixed(20)
        let length = PracticeStartRowSection.length(draft, choose: chosen.record)
        #expect(length.wrappedValue == .fixed(20))
        length.wrappedValue = .endless
        length.wrappedValue = .fixed(5)
        #expect(chosen.values == [.endless, .fixed(5)])
    }

    /// Through the model: a tap on the lengths changes the draft's length.
    @Test func aLengthTapReachesTheDraft() async {
        let model = rig.model(recount: rig.counter.recount)
        PracticeStartRowSection.length(model.draft, choose: model.choose).wrappedValue = .endless
        #expect(model.draft.length == .endless)
        #expect(await HeldRecount.ended(model.runningRecount))
    }

    // MARK: Drawn

    /// The lengths as the section offers them, written out.
    private static let drawnLengths = [Segment(QuizPlan.Length.fixed(5), english: "5"),
                                       Segment(.fixed(15), english: "15"), Segment(.endless, english: "∞")]

    /// A row drawn from words given here, at 390pt.
    private func row(_ availability: StartAvailability) -> some View {
        FloatingStartRow(availability: availability, lengthLabel: "How many", lengths: Self.drawnLengths,
                         length: .constant(.fixed(10)), startLabel: "Start") {}
            .frame(width: 390)
    }

    // CHOICE: the section is checked against a FloatingStartRow drawn from words given
    // here, pixel for pixel, not read through Mirror, which would lean on the
    // component's private field names.
    /// On first open the section draws the ready row, with no count anywhere.
    @Test func onFirstOpenTheSectionDrawsTheReadyRow() throws {
        let model = rig.model(recount: rig.counter.recount)
        let drawn = try RenderedView(PracticeStartRowSection(model: model, openSetupAsks: nil, guideFrames: PracticeGuideFrames(), start: {}).frame(width: 390))
        #expect(try drawn.difference(from: RenderedView(row(.ready))).area == 0)
    }

    /// A setup that gives no question: the empty row named above the row and Start off,
    /// as the row draws them from those words.
    @Test func withNothingInScopeTheSectionSaysWhyAboveTheRow() async throws {
        let model = rig.model(recount: rig.counter.recount)
        model.toggle(Tense.madi)
        model.toggle(Tense.mudari)
        #expect(await HeldRecount.ended(model.runningRecount))
        let drawn = try RenderedView(PracticeStartRowSection(model: model, openSetupAsks: nil, guideFrames: PracticeGuideFrames(), start: {}).frame(width: 390))
        #expect(try drawn.difference(from: RenderedView(row(
            .blocked(reason: "Select a tense")))).area == 0)
        // The comparison sees the line's words, so a match above means something.
        #expect(try drawn.difference(from: RenderedView(row(
            .blocked(reason: "Select a tens")))).area > 0)
    }

    // CHOICE: a drawing can't see a tap, so the length binding and Start are found in
    // the row the section draws by their type, never by a private field's name, and
    // tapped.
    /// The row the section draws chooses through the model and starts through the
    /// screen: a length tap reaches the draft, and Start runs the screen's closure.
    @Test func theRowTheSectionDrawsChoosesALengthAndStarts() async throws {
        let model = rig.model(recount: rig.counter.recount)
        var starts = 0
        let section = PracticeStartRowSection(model: model, openSetupAsks: nil, guideFrames: PracticeGuideFrames()) { starts += 1 }
        let rows = StoredValues.all(FloatingStartRow<QuizPlan.Length>.self, in: section.body)
        try #require(rows.count == 1)
        let row = rows[0]
        let lengths = StoredValues.all(Binding<QuizPlan.Length>.self, in: row)
        try #require(lengths.count == 1)
        lengths[0].wrappedValue = .endless
        #expect(model.draft.length == .endless)
        let startActions = StoredValues.all((() -> Void).self, in: row)
        try #require(startActions.count == 1)
        startActions[0]()
        #expect(starts == 1)
        #expect(await HeldRecount.ended(model.runningRecount))
    }
}
