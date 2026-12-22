// What each Practice card offers a student who has not covered everything: the rows drawn, the chips on them, the kinds of quiz, and which cards are short; and that no coverage, or a full one, leaves every card whole.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

@MainActor
struct PracticePartialCoverageTests {
    let rig: PracticeRig
    private let beginner = Coverage.startingPoint(for: .beginner)
    private let intermediate = Coverage.startingPoint(for: .intermediate)

    init() throws { rig = try PracticeRig() }

    @Test func neverAskedAndEverythingCoveredLeaveTheCardsWhole() {
        #expect(rig.partial(nil) == nil)
        #expect(rig.partial(.startingPoint(for: .advanced)) == nil)
        #expect(rig.draft(following: .startingPoint(for: .advanced)) == .firstOpen(length: .fixed(10)))
    }

    @Test func aBeginnerHasNoRowToChooseOn() throws {
        let partial = try #require(rig.partial(beginner))
        let draft = rig.draft(following: beginner)
        #expect(!partial.drawsVerbTypes && !partial.drawsForms)
        #expect(!partial.drawsTenses && !partial.drawsMoods && !partial.drawsVoices)
        #expect(partial.onlyChartTable == .past)
        #expect(PracticeCard.allCases.map { partial.isShort($0, for: draft) } == [false, true, true])
    }

    /// Sound and Doubled, Form I alone; the māḍī and muḍāriʿ, three iʿrāb, maʿrūf alone.
    @Test func anIntermediateChoosesOnTheRowsWithMoreThanOne() throws {
        let partial = try #require(rig.partial(intermediate))
        let draft = rig.draft(following: intermediate)
        #expect(partial.drawsVerbTypes && !partial.drawsForms)
        #expect(partial.drawsTenses && partial.drawsMoods && !partial.drawsVoices)
        #expect(partial.onlyChartTable == nil)
        #expect(PracticeCard.allCases.allSatisfy { !partial.isShort($0, for: draft) })
        #expect(PracticeVerbTypeSection.chips(draft, playableTypes: rig.shipped, partial: partial) { _ in }
            .map(\.label.english) == ["Sound", "Doubled"])
        #expect(PracticeChartScopeSection.tenseAxis(draft, partial: partial) { _ in }.chips.map(\.label.english)
            == ["māḍī", "muḍāriʿ"])
        #expect(PracticeChartScopeSection.moodAxis(draft, partial: partial) { _ in }.chips.map(\.label.english)
            == ["marfūʿ", "manṣūb", "majzūm"])
    }

    /// The charts card draws Tense and Iʿrāb, and no Voice row.
    @Test func theScopeLeavesOutARowWithOneValue() throws {
        let intermediate = intermediate
        let model = rig.model(coverage: { intermediate }, recount: rig.counter.recount)
        let section = PracticeChartScopeSection(model: model, partial: rig.partial(intermediate))
        #expect(StoredValues.all(ChartScopeAxis.self, in: section.body).map(\.label) == ["Tense", "Iʿrāb"])
    }

    @Test func theFormChipsAreTheCoveredForms() throws {
        let coverage = intermediate.changed { $0.cover(.ii); $0.cover(.x) }
        let partial = try #require(rig.partial(coverage))
        #expect(partial.drawsForms)
        #expect(PracticeFormSection.chips(rig.draft(following: coverage), partial: partial) { _ in }
            .map(\.label.numeral) == ["I", "II", "X"])
    }

    /// Manṣūb and majzūm are one table with two iʿrāb: it is shown whole, with no chips.
    @Test func oneTableIsShownWholeEvenWithTwoIrab() throws {
        let coverage = Coverage(tables: [.mansubAndMajzum, .derivedNouns], verbs: .verbTypes([.salim]), forms: [.i])
        let partial = try #require(rig.partial(coverage))
        #expect(partial.onlyChartTable == .mansubAndMajzum)
        #expect(!partial.drawsMoods)
        var draft = rig.draft(following: coverage)
        #expect(partial.isShort(.charts, for: draft))
        draft.quizType = .derived
        #expect(!partial.isShort(.charts, for: draft), "the derived nouns' kinds are a choice")
    }

    @Test func theDerivedNounQuizIsOfferedOnceCovered() throws {
        let withNouns = beginner.changed { $0.cover(.derivedNouns) }
        let nounsAlone = Coverage(tables: [.derivedNouns], verbs: .verbTypes([.salim]), forms: [.i])
        #expect(PracticeQuizTypeSection.offeredQuizTypes(partial: nil) == QuizType.allCases)
        #expect(PracticeQuizTypeSection.offeredQuizTypes(partial: rig.partial(beginner))
            == QuizType.allCases.filter { $0 != .derived })
        #expect(PracticeQuizTypeSection.offeredQuizTypes(partial: rig.partial(withNouns)) == QuizType.allCases)
        #expect(PracticeQuizTypeSection.offeredQuizTypes(partial: rig.partial(nounsAlone)) == [.derived])
    }

    /// The Voice row's reason names no tense the student has not covered.
    @Test func voicesReasonNamesOnlyCoveredTenses() throws {
        let past = Coverage(tables: [.past, .passivePast, .command], verbs: .verbTypes([.salim]), forms: [.i])
        #expect(PracticeWording.tickATenseForVoice(partial: rig.partial(past)) == "Tick māḍī to choose a voice.")
        #expect(PracticeWording.tickATenseForVoice(partial: nil) == "Tick māḍī or muḍāriʿ to choose a voice.")
    }

    @Test func aCardsLineNamesOnlyTheRowsItDraws() {
        func lines(_ coverage: Coverage) -> [String] {
            [PracticeCard.verbs, .charts].map {
                PracticeWording.line(of: $0, for: rig.draft(following: coverage), partial: rig.partial(coverage))
            }
        }
        #expect(lines(intermediate) == ["Tick one or more verb types.", "Choose which tenses and iʿrāb to include."])
        let formsAndVoices = Coverage(tables: [.past, .passivePast], verbs: .verbTypes([.salim]), forms: [.i, .ii])
        #expect(lines(formsAndVoices) == ["Tick one or more forms.", "Choose which voices to include."])
    }
}
