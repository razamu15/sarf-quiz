// What the setup pop-up lists, from a real count: the kinds asked in the rules' order, each kind not asked with what it always is or its rule's reason, and the one line and no rows for a setup that gives nothing. It shows no count.
//
// The counts are relevance.js's for the same plans (product-spec/screens/03-practice.md's table).

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeSetupAsksSheetTests {
    let rig: PracticeRig
    /// The types the app plays as it ships: mahmūz and lafīf held back.
    let shipped: [VerbType]

    init() throws {
        rig = try PracticeRig()
        shipped = rig.lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                             conjugation: rig.conjugation)
    }

    /// The draft counted as the Practice model counts it.
    private func counted(_ draft: PlanDraft, doerQuestionChoice: DoerQuestionChoice = .pronoun) -> CountedSetup {
        rig.counter.count(draft.plan(playableTypes: shipped, covered: nil), doerQuestionChoice: doerQuestionChoice)
    }

    private typealias Chip = SetupAsksBlock.NotAskedChip

    /// First open: three kinds asked; Iʿrāb is marfūʿ for the muḍāriʿ only, since the
    /// māḍī words are mabnī.
    @Test func onFirstOpenIrabIsMarfuForTheMudariOnly() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        #expect(PracticeSetupAsksSheet.rows(counted, doerRowName: .pronoun) == .asking(
            asked: ["Form", "Tense", "Pronoun"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The doer's row is asked under the word the setting gives it.
    @Test func theDoerRowTakesTheSettingsWord() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        #expect(PracticeSetupAsksSheet.rows(counted, doerRowName: .subject) == .asking(
            asked: ["Form", "Tense", "Subject"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The muḍāriʿ alone: marfūʿ holds for every word, and Tense is always muḍāriʿ.
    @Test func theMudariAloneIsAlwaysMarfu() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.madi)
        #expect(PracticeSetupAsksSheet.rows(counted(draft), doerRowName: .pronoun) == .asking(
            asked: ["Form", "Pronoun"],
            notAsked: [Chip(label: "Tense", detail: "always muḍāriʿ"),
                       Chip(label: "Iʿrāb", detail: "always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The māḍī alone: no word has an iʿrāb, so its chip gives the rule's reason.
    @Test func theMadiAloneGivesIrabsReason() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.mudari)
        #expect(PracticeSetupAsksSheet.rows(counted(draft), doerRowName: .pronoun) == .asking(
            asked: ["Form", "Pronoun"],
            notAsked: [Chip(label: "Tense", detail: "always māḍī"),
                       Chip(label: "Iʿrāb", detail: "iʿrāb needs the muḍāriʿ in more than one state"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The doer asked by gender, person and number: the three are asked in its place.
    @Test func withTheSplitStyleGenderPersonAndNumberAreAsked() {
        let rows = PracticeSetupAsksSheet.rows(counted(.firstOpen(length: .fixed(10)),
                                                         doerQuestionChoice: .genderPersonNumber), doerRowName: .pronoun)
        #expect(rows == .asking(
            asked: ["Form", "Tense", "Gender", "Person", "Number"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The amr alone, split: Person is always the second.
    @Test func theAmrAloneIsAlwaysTheSecondPerson() {
        var draft = PlanDraft.firstOpen(ticking: [.amr])
        draft.length = .fixed(10)
        guard case .asking(_, let notAsked) = PracticeSetupAsksSheet.rows(
            counted(draft, doerQuestionChoice: .genderPersonNumber), doerRowName: .pronoun) else {
            Issue.record("the amr alone gives questions")
            return
        }
        #expect(notAsked.contains(Chip(label: "Person", detail: "always 2nd")))
        #expect(notAsked.contains(Chip(label: "Tense", detail: "always amr")))
    }

    /// Write the word is always asked, so there is no Not asked row.
    @Test func writeTheWordAsksItselfAndNothingElse() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .produce
        #expect(PracticeSetupAsksSheet.rows(counted(draft), doerRowName: .pronoun) == .asking(asked: ["Write the word"], notAsked: []))
    }

    /// Derived nouns from Form I alone: "Which form it is from" is always I.
    @Test func derivedNounsFromOneFormAreAlwaysThatForm() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .derived
        draft.toggle(VerbForm.ii)
        draft.toggle(VerbForm.x)
        let counted = counted(draft)
        guard case .asking(_, let notAsked) = PracticeSetupAsksSheet.rows(counted, doerRowName: .pronoun) else {
            Issue.record("derived nouns from Form I give questions")
            return
        }
        #expect(notAsked == [Chip(label: "Which form it is from", detail: "always I")])
    }

    /// One kind of derived noun ticked: which kind it is is always that kind; picking the derivative is still asked.
    @Test func derivedNounsOfOneKindAreAlwaysThatKind() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .derived
        for type in DerivedNounType.allCases where type != .masdar { draft.toggle(type) }
        guard case .asking(let asked, let notAsked) = PracticeSetupAsksSheet.rows(counted(draft), doerRowName: .pronoun) else {
            Issue.record("derived nouns of one kind give questions")
            return
        }
        #expect(asked == ["Pick the derivative", "Which form it is from"])
        #expect(notAsked == [Chip(label: "Which derivative it is", detail: "always maṣdar")])
    }

    /// Ism ẓarf alone: every one is Form I's, so its form is never asked, whatever forms are ticked.
    @Test func ismZarfAloneAsksNeitherItsKindNorItsForm() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .derived
        for type in DerivedNounType.allCases where type != .ismZarf { draft.toggle(type) }
        guard case .asking(let asked, let notAsked) = PracticeSetupAsksSheet.rows(counted(draft), doerRowName: .pronoun) else {
            Issue.record("ism ẓarf alone gives questions")
            return
        }
        #expect(asked == ["Pick the derivative"])
        #expect(notAsked == [Chip(label: "Which derivative it is", detail: "always ism ẓarf"),
                             Chip(label: "Which form it is from", detail: "always I")])
    }

    /// No tense ticked: no rows to read off the words, so the pop-up says why it can't
    /// start, where to fix it, and what each card has picked.
    @Test func anEmptySetupSaysWhyAndShowsThePicks() {
        let draft = PlanDraft.firstOpen(ticking: [])
        let counted = counted(draft)
        #expect(counted.isEmpty)
        #expect(PracticeSetupAsksSheet.rows(counted, doerRowName: .pronoun) == nil)
        let block = PracticeSetupAsksSheet.block(counted, draft: draft, playableTypes: shipped, doerRowName: .pronoun)
        guard case .cannotStart(let why, let picks) = block.rows else {
            Issue.record("expected the can't-start rows, got \(block.rows)")
            return
        }
        #expect(why == "You can't start this quiz yet: no tense is selected. Open Which charts and tick at least one.")
        #expect(picks.map(\.label) == ["Question", "Verbs", "Charts"])
        #expect(picks[2].pills == [PillLabel("No tense ticked")])
    }

    /// With every row ticked but no word, the pop-up names no row.
    @Test func withNoEmptyRowItSaysToWiden() {
        #expect(PracticeSetupAsksWording.cannotStart(nil, draft: .firstOpen(length: .fixed(10)))
            == "You can't start this quiz yet: no word fits every choice on the cards. Tick more to widen the selection.")
    }

    /// The pop-up's own words: its heading, the rows' labels, its button and the way to close it.
    @Test func thePopUpsWords() {
        #expect(PracticeSetupAsksWording.heading == "This setup asks")
        #expect(PracticeSetupAsksWording.askedLabel == "Asked")
        #expect(PracticeSetupAsksWording.notAskedLabel == "Not asked")
        #expect(PracticeSetupAsksWording.buttonLabel == "What this setup asks")
        #expect(PracticeSetupAsksWording.done == "Done")
    }

    /// Each value is named by the glossary, and the first person's gender by the block.
    @Test func eachValueIsNamedByTheGlossary() {
        #expect(PracticeSetupAsksWording.name(of: .pronounGender(.common)) == "common to both")
        #expect(PracticeSetupAsksWording.name(of: .pronounGender(.feminine)) == "feminine")
        #expect(PracticeSetupAsksWording.name(of: .pronounNumber(.dual)) == "dual")
        #expect(PracticeSetupAsksWording.name(of: .pronounSlot(.p1s)) == "I")
        #expect(PracticeSetupAsksWording.name(of: .derivedNounForm(.x)) == "X")
    }

    /// A beginner has covered no iʿrāb, so the pop-up does not name it.
    @Test func aKindWithNothingCoveredIsNotNamed() {
        let beginner = Coverage.startingPoint(for: .beginner)
        let draft = rig.draft(following: beginner)
        let counted = rig.counter.count(draft.plan(playableTypes: shipped, covered: beginner.choices),
                                        doerQuestionChoice: .pronoun)
        guard case .asking(_, let notAsked) = PracticeSetupAsksSheet.rows(
            counted, partial: rig.partial(beginner), doerRowName: .pronoun) else {
            Issue.record("a beginner's setup gives questions")
            return
        }
        #expect(notAsked.map(\.label) == ["Form", "Tense", "Voice"])
    }
}
