// The drills' assertions from web-prototype/test/smoke.mjs, ported as they are: each drill drawn as Home draws it.
//
// Each check keeps its smoke.mjs message. The JS's `buildDrill(preset, PLAYABLE)` is here the drill's plan, its pool
// walked, drawn through the run's drawing start from a seeded source. smoke.mjs's PLAYABLE is the shipped gate's types.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Home's drills, as smoke.mjs checks them") @MainActor
struct DrillPresetPlanSmokeTests {
    private let lexicon: LexiconService
    private let conjugation: ConjugationService
    /// smoke.mjs's `PLAYABLE`: the types playable under the shipped gate.
    ///
    /// Used by: presetAvailable(_:), mazeedPresetPlan(_:), theDoerRowMarksEveryMatchingPronoun,
    /// aDrillIsFiveParseCards.
    private let playable: [VerbType]

    init() throws {
        lexicon = try LexiconService.load()
        conjugation = try ConjugationService.load()
        playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false), conjugation: conjugation)
    }

    /// The pool of a plan, walked as Home walks a drill's. Used by: the tests below.
    private func pool(_ plan: QuizPlan) -> WordPool {
        WordPool(plan: plan, lexicon: lexicon, conjugation: conjugation)
    }

    /// The JS's `buildDrill`: the cards of a run of this pool, started as `drill`. Used by: the tests below.
    private func buildDrill(_ pool: WordPool, as drill: DrillPreset, seed: UInt64) throws -> [Question] {
        try #require(QuizRun.start(drawingFrom: pool, as: .preset(drill), recorder: NoHistoryRecorder(),
                                   random: SeededRandomSource(seed: seed), now: { QuizRunSamples.nineThirty }))
            .questions
    }

    /// The JS's `presetAvailable`: the drill's pool has a word. Used by: aDrillIsFiveParseCards.
    private func presetAvailable(_ drill: DrillPreset) -> Bool {
        pool(drill.plan(playableTypes: playable)).wordCount > 0
    }

    // CHOICE: the JS's one-form mazīd preset, `mazeedPreset(formId)`, has no screen, so it is not ported. Its
    // smoke check draws the mazīd drill's plan with that one form, which is what the JS's `planOf` makes of it.
    /// The JS's `mazeedPreset(formId)`, planned: the mazīd drill's plan, with this one form.
    /// Used by: aMazidDrillOnOneFormDealsThatForm.
    private func mazeedPresetPlan(_ form: VerbForm) -> QuizPlan {
        let mazeed = DrillPreset.mazeed.plan(playableTypes: playable)
        return QuizPlan(quizType: mazeed.quizType, tenses: mazeed.tenses, voices: mazeed.voices, moods: mazeed.moods,
                        forms: [form], verbTypes: mazeed.verbTypes, derivedNounTypes: Set(DerivedNounType.allCases), length: mazeed.length)
    }

    /// The JS's `mazeedPresetAvailable(formId)`: the form conjugates and some root has it.
    /// Used by: the two mazīd tests below.
    private func mazeedPresetAvailable(_ form: VerbForm) -> Bool {
        conjugation.conjugates(form) && lexicon.roots.contains { $0.forms[form] != nil }
    }

    /// The JS's `MAZEED_IDS`: every form but I. Used by: aMazidDrillOnOneFormDealsThatForm.
    private static let mazeedForms: [VerbForm] = [.ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x]

    /// The doer ROW of a parse card must mark every matching pronoun correct, and
    /// its options must carry value keys: the rows of up to 40 Sound verbs drills.
    @Test func theDoerRowMarksEveryMatchingPronoun() throws {
        let drillPool = pool(DrillPreset.salim.plan(playableTypes: playable))
        var sawMulti = false
        var allConsistent = true
        var i: UInt64 = 0
        while i < 40 && !sawMulti {
            for q in try buildDrill(drillPool, as: .salim, seed: i) {
                guard let row = parseRows(of: q)?.first(where: { $0.axis == .doer }) else { continue }
                guard case .word(let shown, _) = q.prompt,
                      let root = lexicon.root(forKey: q.wordSpec.rootKey), let shape = q.wordSpec.shape else {
                    Issue.record("a drill's card shows no word of a chart cell")
                    return
                }
                let spec = ConjugationSpec(root: root, form: q.wordSpec.form, shape: shape)
                let consistent = row.correctKeys.allSatisfy { key in
                    guard case .pronounSlot(let slot) = key else { return false }
                    return conjugation.conjugate(spec, slot: slot) == shown
                }
                // The JS's `'valueKey' in o`: every chip of the doer row is a pronoun.
                let everyOptionIsASlot = row.options.allSatisfy { option in
                    if case .pronounSlot = option.key { return true }
                    return false
                }
                allConsistent = allConsistent && consistent && row.correctKeys.count >= 1 && everyOptionIsASlot
                if row.correctKeys.count > 1 { sawMulti = true }
            }
            i += 1
        }
        #expect(allConsistent, "every doer correct option really conjugates to the shown word")
        #expect(sawMulti, "multi-answer doer rows occur (identical forms become extra answers)")
    }

    /// Drill shape: N words, ONE CARD EACH. One word is one card, so the count is
    /// the word count, and there is no tag to say which word of the drill it is.
    @Test func aDrillIsFiveParseCards() throws {
        for drill in DrillPreset.allCases where presetAvailable(drill) {
            let quiz = try buildDrill(pool(drill.plan(playableTypes: playable)), as: drill, seed: 0)
            // A word spec always has its verb type, and an option always has its key.
            let shapeOk = quiz.count == DrillPreset.wordsPerDrill && quiz.allSatisfy { q in
                guard case .word(_, let gloss) = q.prompt, case .parse(let rows) = q.response else { return false }
                return !gloss.isEmpty && !q.feedback.readings.isEmpty && !q.wordSpec.rootKey.isEmpty
                    && rows.count >= 1 && rows.allSatisfy { $0.correctKeys.count >= 1 }
            }
            #expect(shapeOk, "drill \(drill.rawValue): exactly \(DrillPreset.wordsPerDrill) parse cards")
            #expect(quiz.allSatisfy { !Mirror(reflecting: $0).children.contains { $0.label == "tag" } },
                    "drill \(drill.rawValue): no bundle tag — one word is one card (D-80)")
        }
    }

    /// A mazīd drill on one form deals cards of that form alone.
    @Test func aMazidDrillOnOneFormDealsThatForm() throws {
        let forms = Self.mazeedForms.filter(mazeedPresetAvailable)
        // CHOICE: one check smoke.mjs lacks. The loop checks every mazīd form but IX,
        // so it can't pass by checking none.
        #expect(forms.count == 8)
        for form in forms {
            let quiz = try buildDrill(pool(mazeedPresetPlan(form)), as: .mazeed, seed: 0)
            #expect(quiz.count == DrillPreset.wordsPerDrill && quiz.allSatisfy { $0.wordSpec.form == form },
                    "mazeed drill \(form.rawValue)")
        }
    }

    @Test func formIXHasNoDrill() {
        #expect(!mazeedPresetAvailable(.ix), "IX drill unavailable (recognition-only)")
    }
}
