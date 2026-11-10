// A Home drill never shows a word twice, even from a pool of one verb whose cells share spellings.

import Foundation
import SarfCore
import Testing
// CHOICE: @testable, in a file of its own, to narrow a drill's pool to one verb with WordPool's internal init.
@testable import SarfQuiz

@Suite("A Home drill never shows a word twice") @MainActor
struct DrillPresetNoWordTwiceTests {
    /// The Sound verbs drill as Home plans it, its pool narrowed to نصر I: 28
    /// cells but 24 words, since some cells are spelt alike (تَنْصُرُ is she and
    /// you (m)). A drill that kept apart two cells spelt alike would show such a
    /// word twice in many of these drills; one that keeps apart the words it shows,
    /// in none.
    @Test func aDrillOfOneVerbShowsNoSpellingTwice() throws {
        let lexicon = try LexiconService.load()
        let conjugation = try ConjugationService.load()
        let playable = lexicon.availableTypes(gate: ContentGate(mahmuz: false, lafif: false),
                                              conjugation: conjugation)
        let walked = WordPool(plan: DrillPreset.salim.plan(playableTypes: playable), lexicon: lexicon,
                              conjugation: conjugation)
        let nasara = WordPool(plan: walked.plan, candidates: walked.candidates.filter { $0.root.key == "نصر" },
                              contents: walked.contents, conjugation: conjugation)
        let nasaraI = try #require(nasara.candidates.first)
        #expect(nasara.candidates.count == 1)
        let spellings = nasara.charts.flatMap { shape in
            PronounSlot.allCases.compactMap { slot in
                conjugation.conjugate(ConjugationSpec(root: nasaraI.root, form: nasaraI.form, shape: shape), slot: slot)
            }
        }
        #expect(spellings.count == 28 && Set(spellings).count == 24)

        var drewASharedSpelling = false
        for seed in UInt64(0)..<100 {
            let run = try #require(QuizRun.start(drawingFrom: nasara, as: .preset(.salim),
                                                 recorder: NoHistoryRecorder(), random: SeededRandomSource(seed: seed),
                                                 now: { QuizRunSamples.nineThirty }))
            let words = run.questions.compactMap { question -> String? in
                guard case .word(let text, _) = question.prompt else { return nil }
                return text
            }
            #expect(words.count == 5 && Set(words).count == 5, "seed \(seed) shows a word twice: \(words)")
            // A doer row with two right pronouns is a word two cells share.
            drewASharedSpelling = drewASharedSpelling || run.questions.contains { question in
                parseRows(of: question)?.contains { $0.axis == .doer && $0.correctKeys.count > 1 } == true
            }
        }
        #expect(drewASharedSpelling, "no drill drew a word two cells share, so the rule went untested")
    }
}
