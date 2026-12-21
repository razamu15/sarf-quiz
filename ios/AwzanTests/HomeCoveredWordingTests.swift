// The words of Home's card for what is covered: its line, the count, the verbs and forms it names, and why it can't start.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
@Suite("Home's words for what is covered")
struct HomeCoveredWordingTests {
    /// Every type but mahmūz and lafīf, as the app ships.
    private let shipped: [VerbType]

    init() throws {
        shipped = try HomeRig().shippedTypes
    }

    private func verbsLine(_ verbs: CoveredVerbs, forms: Set<VerbForm> = [.i]) -> String? {
        HomeWording.coveredVerbsLine(Coverage(tables: [.past, .present], verbs: verbs, forms: forms),
                                     playableTypes: shipped)
    }

    private func types(_ groups: VerbTypeGroup...) -> CoveredVerbs {
        .verbTypes(Set(groups.flatMap(\.verbTypes)))
    }

    @Test func theLineUnderTheTitle() {
        #expect(HomeWording.coveredLine(askedTableCount: 1) == "The table you’ve covered.")
        #expect(HomeWording.coveredLine(askedTableCount: 3) == "A mix of what you’ve covered.")
    }

    @Test func theKindsOfVerb() {
        #expect(verbsLine(.commonVerbs) == "Common verbs.")
        #expect(verbsLine(types(.salim)) == "Sound verbs.")
        #expect(verbsLine(types(.salim, .mudaaf)) == "Sound and doubled verbs.")
        // Lafīf is held back, so the other three are all of the weak verbs.
        #expect(verbsLine(types(.salim, .mudaaf, .mithal, .ajwaf, .naqis)) == "Sound, doubled and weak verbs.")
    }

    /// One weak type is named itself, not left out and not called weak.
    @Test func aFamilyCoveredInPartIsNamedByItsGroups() {
        #expect(verbsLine(types(.salim, .ajwaf)) == "Sound and hollow verbs.")
        #expect(verbsLine(types(.salim, .lafif)) == "Sound verbs.")
    }

    @Test func theFormsBeyondTheFirst() {
        #expect(verbsLine(types(.salim), forms: [.i, .ii]) == "Sound verbs. Forms I and II.")
        #expect(verbsLine(types(.salim), forms: [.x, .i, .ii]) == "Sound verbs. Forms I, II and X.")
        #expect(verbsLine(types(.salim), forms: [.ii]) == "Sound verbs. Form II.")
        #expect(verbsLine(types(.salim), forms: Set(VerbForm.offeredForms)) == "Sound verbs. Every form.")
    }

    /// The derived nouns count among the seven, and with no table left Add opens the verbs.
    @Test func howManyTablesAreCovered() {
        func line(_ tables: Set<CoveredTable>) -> String {
            let coverage = Coverage(tables: tables, verbs: .commonVerbs, forms: [.i])
            return CardFootLink.spokenLine(HomeWording.tablesCoveredLine(
                coverage, adding: HomeCoveredPracticeSection.topicToAdd(to: coverage)))
        }
        #expect(line([.past]) == "1 of 7 tables covered, Add")
        #expect(line([.past, .derivedNouns]) == "2 of 7 tables covered, Add")
        #expect(line(Set(CoveredTable.allCases)) == "7 of 7 tables covered, Add verbs")
        #expect(CardFootLink.spokenLine(HomeWording.coveringEverythingLine) == "Covering everything")
    }

    @Test func whyItCannotStart() {
        #expect(HomeWording.noTableToAsk == "Quick practice asks verb tables. Add one to start.")
        #expect(HomeModel.CannotStartReason.noWords.explanationForTheCoveredMix
            == "None of the verbs you’ve covered can be drawn yet.")
        #expect(HomeModel.CannotStartReason.gaveNoQuestion.explanationForTheCoveredMix
            == "What you’ve covered could not make a question.")
    }
}
