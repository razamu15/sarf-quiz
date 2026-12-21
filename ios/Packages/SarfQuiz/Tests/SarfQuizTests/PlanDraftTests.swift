// The Practice draft: where it starts, what each control changes, and the plan it makes.

import SarfCore
import Testing
@testable import SarfQuiz

/// What the app plays while mahmūz and lafīf are held back.
private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

private let firstOpen = PlanDraft.firstOpen(length: .fixed(10))

@Suite("Practice draft")
struct PlanDraftTests {
    /// Break down the word, sound verbs, forms I, II and X, māḍī and muḍāriʿ, marfūʿ, maʿrūf.
    @Test func firstOpenIsTheDesignsSetup() {
        #expect(firstOpen.plan(playableTypes: playable, covered: nil) == QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari], voices: [.malum], moods: [.raf],
            forms: [.i, .ii, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
    }

    @Test func firstOpenTakesTheLengthItIsGiven() {
        #expect(PlanDraft.firstOpen(length: .endless).plan(playableTypes: playable, covered: nil).length == .endless)
        #expect(PlanDraft.firstOpen(length: .fixed(20)).plan(playableTypes: playable, covered: nil).length == .fixed(20))
    }

    /// Each chip changes the draft, and a second tap puts it back.
    @Test func everyChipTappedTwiceIsBackWhereItStarted() {
        func tappedTwice(_ tap: (inout PlanDraft) -> Void) {
            var draft = firstOpen
            tap(&draft)
            #expect(draft != firstOpen)
            tap(&draft)
            #expect(draft == firstOpen)
        }
        for tense in Tense.allCases { tappedTwice { $0.toggle(tense) } }
        for voice in Voice.allCases { tappedTwice { $0.toggle(voice) } }
        for mood in Mood.allCases { tappedTwice { $0.toggle(mood) } }
        for form in VerbForm.allCases { tappedTwice { $0.toggle(form) } }
        for type in DerivedNounType.allCases { tappedTwice { $0.toggle(type) } }
        for group in [VerbTypeGroup.salim, .mudaaf, .mithal, .ajwaf, .naqis] {
            tappedTwice { $0.toggle(group, playableTypes: playable) }
        }
    }

    /// Every kind of derived noun is ticked on first open, and the plan carries the draft's.
    @Test func firstOpenTicksEveryDerivedNounType() {
        #expect(firstOpen.derivedNounTypes == Set(DerivedNounType.allCases))
        var draft = firstOpen
        draft.toggle(DerivedNounType.ismMaful)
        #expect(draft.derivedNounTypes == [.ismFail, .masdar, .ismZarf, .ismAla])
        #expect(draft.plan(playableTypes: playable, covered: nil).derivedNounTypes == [.ismFail, .masdar, .ismZarf, .ismAla])
        for type in draft.derivedNounTypes { draft.toggle(type) }
        #expect(draft.plan(playableTypes: playable, covered: nil).derivedNounTypes.isEmpty)
    }

    @Test func aTapChangesOnlyItsOwnRow() {
        var draft = firstOpen
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        draft.toggle(Mood.jazm)
        draft.toggle(VerbForm.iv)
        #expect(draft.plan(playableTypes: playable, covered: nil) == QuizPlan(
            quizType: .identify, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .jazm],
            forms: [.i, .ii, .iv, .x], verbTypes: [.salim], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(10)))
    }

    /// "Hollow" is two engine types; the draft and its plan hold both, never the group.
    @Test func aGroupPutsInEachOfItsTypes() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: playable)
        #expect(draft.verbTypes == [.salim, .ajwafWaw, .ajwafYa])
        #expect(draft.plan(playableTypes: playable, covered: nil).verbTypes == [.salim, .ajwafWaw, .ajwafYa])
    }

    @Test func aGroupPutsInOnlyItsPlayableTypes() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        #expect(draft.verbTypes == [.salim, .ajwafYa])
    }

    /// One of its types picked is enough for the whole group to come out.
    @Test func aGroupWithAnyTypePickedComesOutWhole() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        draft.toggle(.ajwaf, playableTypes: playable)
        #expect(draft.verbTypes == [.salim])
    }

    /// A group comes out by its playable types; one held back since it was picked stays in the draft.
    @Test func aGroupDroppedKeepsItsHeldBackType() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: playable)
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        #expect(draft.verbTypes == [.salim, .ajwafWaw])
        #expect(draft.plan(playableTypes: [.salim, .ajwafYa], covered: nil).verbTypes == [.salim])
    }

    /// A group whose only picked type is now held back is not picked to the toggle,
    /// so a tap puts its playable types in.
    @Test func aGroupWithOnlyAHeldBackTypePickedGoesIn() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: playable)
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        #expect(draft.verbTypes == [.salim, .ajwafWaw, .ajwafYa])
    }

    /// A tap changes nothing, even with mahmūz in the draft from when it was released.
    @Test func aGroupWithNothingPlayableChangesNothing() {
        var draft = firstOpen
        draft.toggle(.mahmuz, playableTypes: playable)
        draft.toggle(.lafif, playableTypes: playable)
        #expect(draft == firstOpen)

        draft.toggle(.mahmuz, playableTypes: playable + [.mahmuz])
        let mahmuzHeldBack = draft
        draft.toggle(.mahmuz, playableTypes: playable)
        #expect(draft == mahmuzHeldBack)
        #expect(draft.verbTypes == [.salim, .mahmuz])
    }

    @Test func aGroupIsPickedWhenAnyOfItsTypesIs() {
        #expect(firstOpen.isPicked(.salim))
        #expect(!firstOpen.isPicked(.ajwaf))
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        #expect(draft.isPicked(.ajwaf))
        draft.toggle(.salim, playableTypes: playable)
        #expect(!draft.isPicked(.salim))
    }

    /// A type held back since it was picked still counts (FUTURE FIX, picked look of a held-back type).
    @Test func aGroupIsPickedByATypeSinceHeldBack() {
        var draft = firstOpen
        draft.toggle(.ajwaf, playableTypes: playable)
        draft.toggle(.ajwaf, playableTypes: [.salim, .ajwafYa])
        #expect(draft.isPicked(.ajwaf))
    }

    /// Mahmūz picked while released, then held back: the plan leaves it out, the
    /// draft keeps it, and releasing it again puts it back in the plan.
    @Test func thePlanLeavesOutATypeNoLongerPlayable() {
        var draft = firstOpen
        draft.toggle(.mahmuz, playableTypes: playable + [.mahmuz])
        #expect(draft.plan(playableTypes: playable, covered: nil).verbTypes == [.salim])
        #expect(draft.verbTypes == [.salim, .mahmuz])
        #expect(draft.plan(playableTypes: playable + [.mahmuz], covered: nil).verbTypes == [.salim, .mahmuz])
    }

    /// The iʿrāb row stops applying without the muḍāriʿ, and keeps its choices for when it is back.
    @Test func theMoodsAreKeptWhileTheMudariIsOff() throws {
        var draft = firstOpen
        draft.toggle(Mood.nasb)
        draft.toggle(Tense.mudari)
        let pastOnly = draft.plan(playableTypes: playable, covered: nil)
        #expect(pastOnly.moods == [.raf, .nasb])
        #expect(pastOnly.charts == [try #require(ChartShape(tense: .madi, voice: .malum, mood: nil))])

        draft.toggle(Tense.mudari)
        #expect(draft.plan(playableTypes: playable, covered: nil).charts == [
            try #require(ChartShape(tense: .madi, voice: .malum, mood: nil)),
            try #require(ChartShape(tense: .mudari, voice: .malum, mood: .raf)),
            try #require(ChartShape(tense: .mudari, voice: .malum, mood: .nasb)),
        ])
    }

    /// Derived nouns have no chart, and the chart choices are kept for the next quiz type.
    @Test func theChartChoicesAreKeptThroughDerivedNouns() {
        var draft = firstOpen
        draft.quizType = .derived
        let derived = draft.plan(playableTypes: playable, covered: nil)
        #expect(derived.tenses == [.madi, .mudari])
        #expect(derived.voices == [.malum])
        #expect(derived.moods == [.raf])
        draft.quizType = .identify
        #expect(draft == firstOpen)
    }

    /// The command alone has no voice row to speak of; a tap on it still changes the draft.
    @Test func aRowThatDoesNotApplyStillChanges() {
        var draft = firstOpen
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(Tense.amr)
        draft.toggle(Voice.majhul)
        #expect(draft.voices == [.malum, .majhul])
    }

    /// An axis emptied by the student stays empty: nothing fills it back in.
    @Test func anEmptiedAxisStaysEmpty() {
        var draft = firstOpen
        draft.toggle(Tense.madi)
        draft.toggle(Tense.mudari)
        draft.toggle(VerbForm.i)
        draft.toggle(VerbForm.ii)
        draft.toggle(VerbForm.x)
        draft.toggle(.salim, playableTypes: playable)
        let plan = draft.plan(playableTypes: playable, covered: nil)
        #expect(plan.tenses.isEmpty)
        #expect(plan.forms.isEmpty)
        #expect(plan.verbTypes.isEmpty)
        #expect(plan.charts.isEmpty)
    }
}
