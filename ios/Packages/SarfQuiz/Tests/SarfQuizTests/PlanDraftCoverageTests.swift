// The Practice draft beside a coverage: the plan it narrows, and how its choices follow a change.

import SarfCore
import Testing
@testable import SarfQuiz

private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

private let firstOpen = PlanDraft.firstOpen(length: .fixed(10))
private let beginner = Coverage.startingPoint(for: .beginner)
private let intermediate = Coverage.startingPoint(for: .intermediate)
private let advanced = Coverage.startingPoint(for: .advanced)

/// The first-open draft after it followed this coverage.
///
/// Used by: the tests below.
private func following(_ coverage: Coverage) -> PlanDraft {
    var draft = firstOpen
    draft.follow(coverage, after: nil, playableTypes: playable)
    return draft
}

@Suite("Practice draft and coverage")
struct PlanDraftCoverageTests {
    // MARK: The plan

    @Test func thePlanHoldsOnlyWhatIsCovered() {
        #expect(firstOpen.plan(playableTypes: playable, covered: beginner.choices) == QuizPlan(
            quizType: .identify, tenses: [.madi], voices: [.malum], moods: [], forms: [.i], verbTypes: [.salim],
            derivedNounTypes: [], length: .fixed(10), verbRange: .commonVerbs))
    }

    /// Covering everything narrows nothing either, though it is not the same as never being asked.
    @Test func noCoverageAndFullCoverageNarrowNothing() {
        let neverAsked = firstOpen.plan(playableTypes: playable, covered: nil)
        #expect(neverAsked.tenses == [.madi, .mudari])
        #expect(neverAsked.forms == [.i, .ii, .x])
        #expect(neverAsked.verbRange == .everyVerb)
        #expect(firstOpen.plan(playableTypes: playable, covered: advanced.choices) == neverAsked)
    }

    /// A derived-noun quiz that is not covered has no kinds to ask, and stays that quiz.
    @Test func aDerivedNounQuizNotCoveredAsksNothing() {
        var draft = firstOpen
        draft.quizType = .derived
        let plan = draft.plan(playableTypes: playable, covered: beginner.choices)
        #expect(plan.quizType == .derived)
        #expect(plan.derivedNounTypes.isEmpty)
    }

    // MARK: Following a change

    /// The first answer ticks everything covered, manṣūb, majzūm and doubled verbs included.
    @Test func theFirstCoverageIsAllTicked() {
        let draft = following(intermediate)
        #expect(draft.tenses == [.madi, .mudari])
        #expect(draft.voices == [.malum])
        #expect(draft.moods == [.raf, .nasb, .jazm])
        #expect(draft.forms == [.i])
        #expect(draft.verbTypes == [.salim, .mudaaf])
        #expect(following(beginner).verbRange == .commonVerbs)
    }

    /// An advanced student gets the first-open setup, as one who was never asked does.
    @Test func aFirstCoverageOfEverythingLeavesTheDraft() {
        #expect(following(advanced) == firstOpen)
    }

    @Test func whatWasJustCoveredIsTicked() {
        var coverage = beginner
        coverage.cover(.present)
        coverage.cover(.mudaaf)
        var draft = following(beginner)
        draft.follow(coverage, after: beginner, playableTypes: playable)
        #expect(draft.tenses == [.madi, .mudari])
        #expect(draft.moods == [.raf])
        #expect(draft.verbTypes == [.salim, .mudaaf])
        #expect(draft.verbRange == .everyVerb)
    }

    /// Only the new topic is ticked: a chip the student unticked stays unticked.
    @Test func whatTheStudentUntickedStaysUnticked() {
        var draft = following(intermediate)
        draft.toggle(Mood.jazm)
        var coverage = intermediate
        coverage.cover(.command)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.madi, .mudari, .amr])
        #expect(draft.moods == [.raf, .nasb])
    }

    /// With the past unticked and the present taken away, the tenses would be empty, so the past is ticked.
    @Test func whatIsNoLongerCoveredIsDroppedAndAnEmptiedAxisIsFilled() {
        var draft = following(intermediate)
        draft.toggle(Tense.madi)
        draft.follow(beginner, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.madi])
        #expect(draft.moods.isEmpty)
        #expect(draft.verbTypes == [.salim])
        #expect(draft.verbRange == .commonVerbs)
    }

    /// An axis the student emptied is theirs: a change elsewhere does not fill it.
    @Test func anAxisTheStudentEmptiedStaysEmpty() {
        var draft = following(beginner)
        draft.toggle(VerbForm.i)
        var coverage = beginner
        coverage.cover(.present)
        draft.follow(coverage, after: beginner, playableTypes: playable)
        #expect(draft.forms.isEmpty)
    }

    @Test func theQuizTypeMovesWhenItHasNothingToAsk() {
        var draft = following(advanced)
        draft.quizType = .derived
        draft.follow(beginner, after: advanced, playableTypes: playable)
        #expect(draft.quizType == .identify)

        let nounsAlone = Coverage(tables: [.derivedNouns], verbs: .verbTypes([.salim]), forms: [.i])
        draft.follow(nounsAlone, after: beginner, playableTypes: playable)
        #expect(draft.quizType == .derived)
    }

    /// Forgetting the coverage draws from every verb again and changes no choice.
    @Test func aForgottenCoverageKeepsTheChoices() {
        var draft = following(beginner)
        draft.follow(nil, after: beginner, playableTypes: playable)
        #expect(draft.verbRange == .everyVerb)
        #expect(draft.tenses == [.madi])
    }
}
