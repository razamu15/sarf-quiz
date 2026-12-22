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

    /// A first coverage that leaves something out ticks all it covers.
    @Test func theFirstCoverageTicksAllItCovers() {
        let draft = following(intermediate)
        #expect(draft.tenses == [.madi, .mudari])
        #expect(draft.voices == [.malum])
        #expect(draft.moods == [.raf, .nasb, .jazm])
        #expect(draft.forms == [.i])
        #expect(draft.verbTypes == [.salim, .mudaaf])
        #expect(draft.verbRange == .everyVerb)
        #expect(following(beginner).tenses == [.madi])
        #expect(following(beginner).verbRange == .commonVerbs)
    }

    /// First open ticks marfūʿ, maʿrūf and Form I; none is covered, so none stays.
    @Test func theFirstCoverageDropsWhatItLacks() {
        let endings = following(Coverage(tables: [.mansubAndMajzum], verbs: .verbTypes([.mudaaf]), forms: [.ii, .iii]))
        #expect(endings.tenses == [.mudari])
        #expect(endings.moods == [.nasb, .jazm])
        #expect(endings.forms == [.ii, .iii])
        #expect(endings.verbTypes == [.mudaaf])
        let passive = following(Coverage(tables: [.passivePast], verbs: .verbTypes([.salim]), forms: [.i]))
        #expect(passive.voices == [.majhul])
    }

    /// A coverage one form short of everything is ticked whole; one with that form added
    /// later keeps what was ticked and ticks the form.
    @Test func everythingButOneFormIsTickedWhole() {
        var allButFormX = advanced
        allButFormX.uncover(.x)
        var draft = following(allButFormX)
        #expect(draft.tenses == Set(Tense.allCases))
        #expect(draft.forms == Set(VerbForm.offeredForms).subtracting([.x]))
        draft.follow(advanced, after: allButFormX, playableTypes: playable)
        #expect(draft.forms == Set(VerbForm.offeredForms))
    }

    /// A student who was never asked keeps the draft as it is.
    @Test func noCoverageLeavesTheDraft() {
        var draft = firstOpen
        draft.toggle(Tense.amr)
        let before = draft
        draft.follow(nil, after: nil, playableTypes: playable)
        #expect(draft == before)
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
        draft.toggle(Tense.madi)
        var coverage = intermediate
        coverage.cover(.command)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.mudari, .amr])
        #expect(draft.moods == [.raf, .nasb, .jazm])
    }

    /// A table just added is asked, though its tense was covered already and unticked.
    @Test func everyChoiceOfAnAddedTableIsTicked() {
        var draft = following(intermediate)
        draft.toggle(Tense.madi)
        var coverage = intermediate
        coverage.cover(.passivePast)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.madi, .mudari])
        #expect(draft.voices == [.malum, .majhul])
    }

    @Test func anAddedFormAndGroupAreTicked() {
        var draft = following(intermediate)
        var coverage = intermediate
        coverage.cover(.iv)
        coverage.cover(.ajwaf)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.forms == [.i, .iv])
        #expect(draft.verbTypes == [.salim, .mudaaf, .ajwafWaw, .ajwafYa])
    }

    /// Following the same coverage twice changes nothing the student chose.
    @Test func anUnchangedCoverageChangesNothing() {
        var draft = following(intermediate)
        draft.toggle(Mood.jazm)
        draft.toggle(Tense.madi)
        let before = draft
        draft.follow(intermediate, after: intermediate, playableTypes: playable)
        #expect(draft == before)
    }

    /// With the past unticked and the present taken away, the tenses would be empty, so the past is ticked.
    @Test func whatIsNoLongerCoveredIsDroppedAndAnEmptiedAxisIsFilled() {
        var draft = following(intermediate)
        draft.toggle(Tense.madi)
        draft.follow(beginner, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.madi])
        #expect(draft.moods.isEmpty, "the past has no iʿrāb")
        #expect(draft.verbTypes == [.salim])
        #expect(draft.verbRange == .commonVerbs)
    }

    /// An axis the student emptied is theirs: a change elsewhere does not fill it.
    @Test func anAxisTheStudentEmptiedStaysEmpty() {
        var draft = following(intermediate)
        for mood in Mood.allCases { draft.toggle(mood) }
        var coverage = intermediate
        coverage.cover(.command)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.moods.isEmpty)
    }

    /// The student unticked every iʿrāb, then took manṣūb and majzūm away: marfūʿ alone has
    /// no chip to tick, so it is ticked for them.
    @Test func anEmptyAxisWithOneCoveredValueIsFilled() {
        var draft = following(intermediate)
        for mood in Mood.allCases { draft.toggle(mood) }
        var coverage = intermediate
        coverage.uncover(.mansubAndMajzum)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.moods == [.raf])
    }

    /// One table on its own is asked whole, whatever was ticked of it before.
    @Test func oneTableOnItsOwnIsAskedWhole() {
        var draft = following(intermediate)
        draft.toggle(Mood.nasb)
        var coverage = intermediate
        coverage.uncover(.past)
        coverage.uncover(.present)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.tenses == [.mudari])
        #expect(draft.moods == [.nasb, .jazm])
    }

    /// The student unticked Sound and took Doubled away: Sound alone has no chip, so it is ticked.
    @Test func oneKindOfVerbOnItsOwnIsTicked() {
        var draft = following(intermediate)
        draft.toggle(.salim, playableTypes: playable)
        var coverage = intermediate
        coverage.uncover(.mudaaf)
        draft.follow(coverage, after: intermediate, playableTypes: playable)
        #expect(draft.verbTypes == [.salim])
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
