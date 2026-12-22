// The common verbs as a plan's range: which verbs the pool keeps, and how the range is saved and read back.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Plan verb range")
struct QuizPlanVerbRangeTests {
    /// A plan on sound verbs of forms I and II, in this range.
    private func soundPlan(_ quizType: QuizType = .identify, _ verbRange: VerbRange) -> QuizPlan {
        QuizPlan(quizType: quizType, tenses: [.madi], voices: [.malum], moods: [], forms: [.i, .ii],
                 verbTypes: [.salim], derivedNounTypes: [.ismFail], length: .fixed(5), verbRange: verbRange)
    }

    /// The mark is on a form's own record: كَتَبَ is common, كَتَّبَ and نَصَرَ are not.
    @Test(arguments: [QuizType.identify, .derived])
    func thePoolKeepsOnlyTheCommonVerbs(quizType: QuizType) throws {
        let lexicon = try CommonVerbLexicon.load()
        let conjugation = try ConjugationService.load()
        func verbs(_ verbRange: VerbRange) -> [String] {
            WordPool(plan: soundPlan(quizType, verbRange), lexicon: lexicon, conjugation: conjugation)
                .candidates.map { "\($0.root.key) \($0.form.rawValue)" }
        }
        #expect(verbs(.everyVerb) == ["كتب I", "كتب II", "نصر I", "جلس I"])
        #expect(verbs(.commonVerbs) == ["كتب I", "جلس I"])
    }

    /// Two common verbs, one table each: the count is of their words alone.
    @Test func theCountIsOfTheCommonVerbsWords() throws {
        let pool = WordPool(plan: soundPlan(.commonVerbs), lexicon: try CommonVerbLexicon.load(),
                            conjugation: try ConjugationService.load())
        #expect(pool.wordCount == 28)
    }

    private func soundPlan(_ verbRange: VerbRange) -> QuizPlan { soundPlan(.identify, verbRange) }

    @Test(arguments: VerbRange.allCases)
    func theRangeComesBack(verbRange: VerbRange) throws {
        let back = try QuizPlan.restore(from: JSONEncoder().encode(soundPlan(verbRange)), playableTypes: [.salim])
        #expect(back.plan == soundPlan(verbRange))
        #expect(back.dropped.isEmpty)
    }

    /// Only the common verbs are written, so a plan on every verb is saved as it always was.
    @Test func onlyTheCommonRangeIsWritten() throws {
        func text(_ verbRange: VerbRange) throws -> String {
            String(decoding: try JSONEncoder().encode(soundPlan(verbRange)), as: UTF8.self)
        }
        #expect(try text(.commonVerbs).contains(#""verbRange":"commonVerbs""#))
        #expect(try !text(.everyVerb).contains("verbRange"))
    }

    private static let savedBeforeRanges = #"{"quizType":"identify","tenses":["madi"],"voices":["malum"],"moods":[],"forms":["I","II"],"verbTypes":["salim"],"derivedNounTypes":["ismFail"],"length":5}"#

    @Test func aPlanSavedWithNoRangeDrawsFromEveryVerb() throws {
        let back = try QuizPlan.restore(from: Data(Self.savedBeforeRanges.utf8), playableTypes: [.salim])
        #expect(back.plan == soundPlan(.everyVerb))
    }

    /// A range this version doesn't know is never read as every verb.
    @Test func anUnknownRangeCannotBeRestored() {
        let saved = Self.savedBeforeRanges.dropLast() + #","verbRange":"rareVerbs"}"#
        #expect(throws: PlanRestoreError.unreadable) {
            try QuizPlan.restore(from: Data(saved.utf8), playableTypes: [.salim])
        }
    }
}
