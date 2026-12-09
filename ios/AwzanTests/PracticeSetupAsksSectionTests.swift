// "This setup asks" from a real count: the count, the kinds asked in the rules' order, each kind not asked with what it always is or its rule's reason, no rows for a setup that gives nothing, and what VoiceOver reads.
//
// The counts are relevance.js's for the same plans (product-spec/screens/03-practice.md's table).

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticeSetupAsksSectionTests {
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

    private typealias Chip = SetupAsksBlock.NotAskedChip

    /// First open: three kinds asked; Iʿrāb is marfūʿ for the muḍāriʿ only, since the
    /// māḍī words are mabnī.
    @Test func onFirstOpenIrabIsMarfuForTheMudariOnly() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        #expect(PracticeSetupAsksSection.count(of: counted) == ("≈ 1,400", "words"))
        #expect(PracticeSetupAsksSection.rows(counted, doerRowName: .pronoun) == .asking(
            asked: ["Form", "Tense", "Pronoun"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The doer's row is asked under the word the setting gives it, in the rows and in what VoiceOver reads.
    @Test func theDoerRowTakesTheSettingsWord() {
        let counted = counted(.firstOpen(length: .fixed(10)))
        #expect(PracticeSetupAsksSection.rows(counted, doerRowName: .subject) == .asking(
            asked: ["Form", "Tense", "Subject"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
        let block = PracticeSetupAsksSection.block(counted, doerRowName: .subject)
        #expect(block.spokenSummary.contains("Asked: Form, Tense, Subject."))
    }

    /// The muḍāriʿ alone: marfūʿ holds for every word, and Tense is always muḍāriʿ.
    @Test func theMudariAloneIsAlwaysMarfu() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.madi)
        #expect(PracticeSetupAsksSection.rows(counted(draft), doerRowName: .pronoun) == .asking(
            asked: ["Form", "Pronoun"],
            notAsked: [Chip(label: "Tense", detail: "always muḍāriʿ"),
                       Chip(label: "Iʿrāb", detail: "always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The māḍī alone: no word has an iʿrāb, so its chip gives the rule's reason.
    @Test func theMadiAloneGivesIrabsReason() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.toggle(Tense.mudari)
        #expect(PracticeSetupAsksSection.rows(counted(draft), doerRowName: .pronoun) == .asking(
            asked: ["Form", "Pronoun"],
            notAsked: [Chip(label: "Tense", detail: "always māḍī"),
                       Chip(label: "Iʿrāb", detail: "iʿrāb needs the muḍāriʿ in more than one state"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The doer asked by gender, person and number: the three are asked in its place.
    @Test func withTheSplitStyleGenderPersonAndNumberAreAsked() {
        let rows = PracticeSetupAsksSection.rows(counted(.firstOpen(length: .fixed(10)),
                                                         doerQuestionStyle: .genderPersonNumber), doerRowName: .pronoun)
        #expect(rows == .asking(
            asked: ["Form", "Tense", "Gender", "Person", "Number"],
            notAsked: [Chip(label: "Iʿrāb", detail: "muḍāriʿ always marfūʿ"),
                       Chip(label: "Voice", detail: "always maʿrūf")]))
    }

    /// The amr alone, split: Person is always the second.
    @Test func theAmrAloneIsAlwaysTheSecondPerson() {
        var draft = PlanDraft.firstOpen(ticking: [.amr])
        draft.length = .fixed(10)
        guard case .asking(_, let notAsked) = PracticeSetupAsksSection.rows(
            counted(draft, doerQuestionStyle: .genderPersonNumber), doerRowName: .pronoun) else {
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
        #expect(PracticeSetupAsksSection.rows(counted(draft), doerRowName: .pronoun) == .asking(asked: ["Write the word"], notAsked: []))
    }

    /// Derived nouns from Form I alone: "Which form it is from" is always I.
    @Test func derivedNounsFromOneFormAreAlwaysThatForm() {
        var draft = PlanDraft.firstOpen(length: .fixed(10))
        draft.quizType = .derived
        draft.toggle(VerbForm.ii)
        draft.toggle(VerbForm.x)
        let counted = counted(draft)
        #expect(PracticeSetupAsksSection.count(of: counted).unit == "questions")
        guard case .asking(_, let notAsked) = PracticeSetupAsksSection.rows(counted, doerRowName: .pronoun) else {
            Issue.record("derived nouns from Form I give questions")
            return
        }
        #expect(notAsked == [Chip(label: "Which form it is from", detail: "always I")])
    }

    /// No tense ticked: the header alone, Nothing in scope.
    @Test func anEmptySetupIsTheHeaderAlone() {
        let counted = counted(.firstOpen(ticking: []))
        #expect(PracticeSetupAsksSection.count(of: counted) == ("Nothing", "in scope"))
        #expect(PracticeSetupAsksSection.rows(counted, doerRowName: .pronoun) == .nothing)
    }

    /// VoiceOver reads the whole block as one sentence.
    @Test func voiceOverReadsTheWholeBlock() {
        let block = PracticeSetupAsksSection.block(counted(.firstOpen(length: .fixed(10))), doerRowName: .pronoun)
        #expect(block.spokenSummary == "This setup asks: about 1,400 words. "
            + "Asked: Form, Tense, Pronoun. "
            + "Not asked: Iʿrāb, muḍāriʿ always marfūʿ; Voice, always maʿrūf.")
        let empty = PracticeSetupAsksSection.block(counted(.firstOpen(ticking: [])), doerRowName: .pronoun)
        #expect(empty.spokenSummary == "This setup asks: Nothing in scope.")
    }

    /// Each value is named by the glossary, and the first person's gender by the block.
    @Test func eachValueIsNamedByTheGlossary() {
        #expect(PracticeSetupAsksWording.name(of: .pronounGender(.common)) == "common to both")
        #expect(PracticeSetupAsksWording.name(of: .pronounGender(.feminine)) == "feminine")
        #expect(PracticeSetupAsksWording.name(of: .pronounNumber(.dual)) == "dual")
        #expect(PracticeSetupAsksWording.name(of: .pronounSlot(.p1s)) == "I")
        #expect(PracticeSetupAsksWording.name(of: .derivedNounForm(.x)) == "X")
    }
}
