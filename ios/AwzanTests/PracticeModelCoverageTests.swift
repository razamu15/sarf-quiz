// The Practice model beside a coverage: the plan Start would play at each level, and the draft after a table, a kind of verb and a form are added or taken away.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeModelCoverageTests {
    let rig: PracticeRig
    let store = CoverageStore(storage: CoverageStorageInMemory())

    init() throws { rig = try PracticeRig() }

    private func model(startingAt level: StudentLevel?) -> PracticeModel {
        if let level { store.set(.startingPoint(for: level), startingLevel: level) }
        let store = store
        return rig.model(coverage: { store.coverage }, recount: rig.counter.recount)
    }

    /// The plan of the count Start would play, once the running recount has landed.
    private func countedPlan(of model: PracticeModel) async -> QuizPlan? {
        #expect(await HeldRecount.ended(model.runningRecount))
        return model.counted?.plan
    }

    @Test func aBeginnerStartsOnThePastOfTheCommonVerbs() {
        let model = model(startingAt: .beginner)
        #expect(model.counted?.plan == QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [], forms: [.i], verbTypes: [.salim],
            derivedNounTypes: [], length: .fixed(10), verbRange: .commonVerbs))
        #expect(model.counted?.isEmpty == false)
    }

    @Test func anIntermediateStartsOnAllTheyCovered() {
        let plan = model(startingAt: .intermediate).counted?.plan
        #expect(plan?.tenses == [.madi, .mudari])
        #expect(plan?.moods == [.raf, .nasb, .jazm])
        #expect(plan?.forms == [.i])
        #expect(plan?.verbTypes == [.salim, .mudaaf])
    }

    @Test func anAdvancedStudentStartsOnThePlanOfOneNeverAsked() {
        let neverAsked = model(startingAt: nil).counted?.plan
        #expect(model(startingAt: .advanced).counted?.plan == neverAsked)
    }

    @Test func anAddedTableIsTickedAndAsked() async {
        let model = model(startingAt: .beginner)
        store.update { $0.cover(.present) }
        model.followCoverage()
        #expect(model.draft.tenses == [.madi, .mudari])
        let plan = await countedPlan(of: model)
        #expect(plan?.tenses == [.madi, .mudari])
        #expect(plan?.moods == [.raf])
        #expect(plan?.verbRange == .commonVerbs)
    }

    @Test func anAddedKindOfVerbAndFormAreTickedAndAsked() async {
        let model = model(startingAt: .beginner)
        store.update { $0.cover(.ajwaf) }
        model.followCoverage()
        #expect(model.draft.verbTypes == [.salim, .ajwafWaw, .ajwafYa])
        store.update { $0.cover(.ii) }
        model.followCoverage()
        let plan = await countedPlan(of: model)
        #expect(plan?.forms == [.i, .ii])
        #expect(plan?.verbTypes == [.salim, .ajwafWaw, .ajwafYa])
        #expect(plan?.verbRange == .everyVerb)
    }

    /// The māḍī is unticked, then the present is taken away: the past is all that is left, and is asked.
    @Test func aTableTakenAwayNeverLeavesTheSetupEmpty() async {
        let model = model(startingAt: .intermediate)
        model.toggle(Tense.madi)
        store.set(.startingPoint(for: .beginner))
        model.followCoverage()
        #expect(await countedPlan(of: model)?.tenses == [.madi])
        #expect(PracticeEmptyRow.first(in: model.draft, playableTypes: model.playableTypes()) == nil)
    }

    /// With nothing changed, coming back to Practice keeps the student's choices and counts nothing.
    @Test func anUnchangedCoverageStartsNoRecount() {
        let model = model(startingAt: .intermediate)
        let before = model.draft
        model.followCoverage()
        #expect(model.draft == before)
        #expect(model.runningRecount == nil)
    }
}
