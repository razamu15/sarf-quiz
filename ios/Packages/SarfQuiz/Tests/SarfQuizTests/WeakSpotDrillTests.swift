// Every weak spot over the bundled lexicon: a drill whose words are of its form and ask its category, or the reason why not.
//
// To see which spots are drillable, and how many of a seeded drill's questions ask the spot:
//     AWZAN_PRINT_WEAK_SPOTS=1 swift test --filter WeakSpotDrillTests

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

/// The bundled lexicon and service, loaded once for every test below.
///
/// Used by: the tests below.
private let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

/// What one spot came to: a seeded run of its drill, counted, or why there is none.
///
/// Used by: everySpotIsDrilledOrSaysWhyNot, weakSpotTable(_:).
private enum SpotOutcome {
    /// How many questions the run asked, how many of them ask the spot, and how many are of its form.
    case drilled(questions: Int, askingIt: Int, ofItsForm: Int)
    case cannotDrill(WeakSpotCannotDrillReason)
}

/// The card style that asks this category: the doer row by pronoun, Gender, Person and Number split. Every
/// other row is on both cards, and the other quiz types ask no doer.
///
/// Used by: everySpotIsDrilledOrSaysWhyNot.
private func doerQuestionStyle(asking category: JudgementCategory) -> DoerQuestionStyle {
    switch category {
    case .doer:                     return .pronoun
    case .gender, .person, .number: return .genderPersonNumber
    case .form, .tense, .mood, .voice, .derivedPick, .derivedKind, .derivedForm, .produce, .fromMeaning:
        return .pronoun
    }
}

/// The forms a pool's words come from.
///
/// Used by: everySpotIsDrilledOrSaysWhyNot.
private func formsWithWords(in pool: WordPool) -> Set<VerbForm> {
    switch pool.contents {
    case .chartCells(let cells):   return cells.forms
    case .derivedNouns(let nouns): return nouns.forms
    }
}

/// How many of a run's questions ask this category: a parse card's row, or a whole question of its kind.
///
/// Used by: everySpotIsDrilledOrSaysWhyNot.
@MainActor
private func questionsAsking(_ category: JudgementCategory, in run: QuizRun) -> Int {
    run.questions.filter { question in
        if let rows = parseRows(of: question) { return rows.contains { JudgementCategory($0.axis) == category } }
        return JudgementCategory(question.category) == category
    }.count
}

/// The spots as a table, a row per form. A drilled cell is the questions asking the spot over those asked, then
/// how many were of its form when not all were. Else why there is no drill: F needs another form, W no word in
/// the form, R the pool retires it. Then the counts.
///
/// Used by: everySpotIsDrilledOrSaysWhyNot, when AWZAN_PRINT_WEAK_SPOTS is set.
private func weakSpotTable(_ outcomes: [JudgementCategoryInForm: SpotOutcome]) -> String {
    let header = JudgementCategory.allCases.map { $0.rawValue.padding(toLength: 12, withPad: " ", startingAt: 0) }
    var lines = ["form  " + header.joined()]
    var retiredReasons = Set<String>()
    for form in VerbForm.allCases {
        let cells = JudgementCategory.allCases.map { category -> String in
            let cell: String
            switch outcomes[JudgementCategoryInForm(judgementCategory: category, form: form)] {
            case .drilled(let questions, let asking, let ofItsForm)?:
                cell = "\(asking)/\(questions)" + (ofItsForm == questions ? "" : " f\(ofItsForm)")
            case .cannotDrill(.needsAnotherForm)?:             cell = "F"
            case .cannotDrill(.noWordInForm)?:                 cell = "W"
            case .cannotDrill(.categoryRetired(let retired))?:
                cell = "R"
                retiredReasons.insert("\(retired.judgementCategory.rawValue): \(retired.reason)")
            case nil:                                          cell = "?"
            }
            return cell.padding(toLength: 12, withPad: " ", startingAt: 0)
        }
        lines.append(form.rawValue.padding(toLength: 6, withPad: " ", startingAt: 0) + cells.joined())
    }
    let drilled = outcomes.values.filter { if case .drilled = $0 { true } else { false } }.count
    lines.append("drillable \(drilled) of \(outcomes.count)")
    lines.append(contentsOf: retiredReasons.sorted().map { "R  \($0)" })
    return lines.joined(separator: "\n")
}

@Suite("A weak spot's drill") @MainActor
struct WeakSpotDrillTests {
    /// The two sets of types the sweep runs with: every type released, and sālim alone.
    ///
    /// Used by: everySpotIsDrilledOrSaysWhyNot.
    enum TypesPlayed: String, CaseIterable {
        case everyType, salimAlone

        /// The granular types of this set, as the app would hand them over. Used by: everySpotIsDrilledOrSaysWhyNot.
        func verbTypes() throws -> [VerbType] {
            let (lexicon, conjugation) = try bundled.get()
            switch self {
            case .everyType:  return lexicon.availableTypes(gate: ContentGate(mahmuz: true, lafif: true),
                                                            conjugation: conjugation)
            case .salimAlone: return [.salim]
            }
        }
    }

    // CHOICE: the drill's check is run on pools walked once per plan: most spots of one form share a plan.
    /// Every category in every form: a plan of ten questions of its quiz type, then either words of the spot's
    /// form that ask its category on the card of its doer style, or the reason the pool gives none. Never a plan
    /// whose words can't ask the spot.
    @Test(arguments: TypesPlayed.allCases)
    func everySpotIsDrilledOrSaysWhyNot(_ typesPlayed: TypesPlayed) throws {
        let (lexicon, conjugation) = try bundled.get()
        let playableTypes = try typesPlayed.verbTypes()
        var pools: [QuizPlan: WordPool] = [:]
        var outcomes: [JudgementCategoryInForm: SpotOutcome] = [:]

        for form in VerbForm.allCases {
            for category in JudgementCategory.allCases {
                let spot = JudgementCategoryInForm(judgementCategory: category, form: form)
                // Every form is played, so no spot lacks another form.
                guard case .plan(let plan) = spot.drillPlan(playableTypes: playableTypes,
                                                            formsPlayed: Set(VerbForm.allCases)) else {
                    Issue.record("\(category) · \(form) gave no plan with every form played")
                    continue
                }
                #expect(plan.quizType == WeakSpotDrillPlanTests.quizTypeOfEachCategory[category])
                #expect(plan.length == .fixed(10))

                let pool = pools[plan] ?? WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
                pools[plan] = pool
                let style = doerQuestionStyle(asking: category)
                let relevance = Relevance(of: pool, droppedForSession: [], doerQuestionStyle: style)

                switch spot.drill(from: pool) {
                case .ready(let readyPool):
                    #expect(readyPool.plan == plan)
                    #expect(pool.wordCount > 0, "\(category) · \(form) is ready with no words")
                    #expect(formsWithWords(in: pool).contains(form), "\(category) · \(form) has no word of its form")
                    #expect(relevance.liveCategories.contains(category), "\(category) · \(form) is ready but not asked")
                    let run = try #require(QuizRun.start(
                        drawingFrom: pool, as: .drillTheWeakSpot, doerQuestionStyle: style,
                        recorder: NoHistoryRecorder(), random: SeededRandomSource(seed: 1),
                        now: { QuizRunSamples.nineThirty }), "\(category) · \(form) is ready but gave no question")
                    // A small pool can run dry before ten: no question repeats one of the last 30.
                    outcomes[spot] = .drilled(questions: run.questions.count,
                                              askingIt: questionsAsking(category, in: run),
                                              ofItsForm: run.questions.filter { $0.wordSpec.form == form }.count)

                case .cannotDrill(.noWordInForm):
                    #expect(!formsWithWords(in: pool).contains(form))
                    outcomes[spot] = .cannotDrill(.noWordInForm)

                case .cannotDrill(.categoryRetired(let retired)):
                    #expect(formsWithWords(in: pool).contains(form))
                    #expect(retired.judgementCategory == category)
                    #expect(relevance.retired.contains(retired), "\(category) · \(form) is retired for another reason")
                    #expect(!relevance.liveCategories.contains(category))
                    outcomes[spot] = .cannotDrill(.categoryRetired(retired))

                case .cannotDrill(.needsAnotherForm):
                    Issue.record("\(category) · \(form): a walked pool can't need another form")
                }
            }
        }

        #expect(outcomes.count == JudgementCategory.allCases.count * VerbForm.allCases.count)
        if ProcessInfo.processInfo.environment["AWZAN_PRINT_WEAK_SPOTS"] != nil {
            print("\(typesPlayed.rawValue): \(playableTypes.map(\.rawValue).joined(separator: ", "))\n"
                  + weakSpotTable(outcomes))
        }
    }

    /// The one call the stats make: the plan, walked, then checked.
    @Test func voiceInFormTwoIsReadyAndVoiceInFormSevenIsRetired() throws {
        let (lexicon, conjugation) = try bundled.get()
        func drill(_ category: JudgementCategory, _ form: VerbForm,
                   formsPlayed: Set<VerbForm> = [.i]) -> WeakSpotDrill {
            JudgementCategoryInForm(judgementCategory: category, form: form)
                .drill(playableTypes: [.salim], formsPlayed: formsPlayed, lexicon: lexicon, conjugation: conjugation)
        }

        guard case .ready(let pool) = drill(.voice, .ii) else {
            Issue.record("Voice in Form II gave no drill")
            return
        }
        #expect(pool.plan.forms == [.ii])

        // Form VII has no passive.
        guard case .cannotDrill(.categoryRetired(let retired)) = drill(.voice, .vii) else {
            Issue.record("Voice in Form VII was not retired")
            return
        }
        #expect(retired == RetiredRule(judgementCategory: .voice,
                                       reason: .fewerThanTwoAnswers("only one voice reachable")))

        guard case .cannotDrill(.noWordInForm) = drill(.tense, .ix) else {
            Issue.record("Tense in Form IX found words")
            return
        }
        guard case .cannotDrill(.needsAnotherForm) = drill(.form, .vii, formsPlayed: [.vii]) else {
            Issue.record("Form in Form VII, with only VII played, found another form")
            return
        }
    }

    /// A ready drill starts as Drill these now starts it: ten questions, saved as drillTheWeakSpot.
    @Test func aReadyDrillStartsTenQuestionsSavedAsTheWeakSpotsDrill() throws {
        let (lexicon, conjugation) = try bundled.get()
        let spot = JudgementCategoryInForm(judgementCategory: .produce, form: .iv)
        guard case .ready(let pool) = spot.drill(playableTypes: [.salim], formsPlayed: [],
                                                 lexicon: lexicon, conjugation: conjugation) else {
            Issue.record("Write the word in Form IV gave no drill")
            return
        }
        let recorder = RecorderKeepingALog()
        let run = try #require(QuizRun.start(drawingFrom: pool, as: .drillTheWeakSpot, recorder: recorder,
                                             random: SeededRandomSource(seed: 3), now: { QuizRunSamples.nineThirty }))
        #expect(run.sessionKind == .drillTheWeakSpot)
        #expect(run.questions.count == 10)
        #expect(run.questions.allSatisfy { $0.category == .produce && $0.wordSpec.form == .iv })
        #expect(recorder.log == ["open drillTheWeakSpot"])
    }
}
