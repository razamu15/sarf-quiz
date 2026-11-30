// What the app names of the doer style, through a plain import: a call made internal, or a label renamed, stops this building.

import SarfCore
import SarfQuiz   // not @testable: this file sees SarfQuiz as the app does
import Testing

@Suite("What the app sees of the doer style") @MainActor
struct DoerQuestionStylePublicAccessTests {
    /// The setting stores the style's raw values, and offers its cases in this order.
    @Test func theStylesStoredNamesInOrder() {
        #expect(DoerQuestionStyle.allCases.map(\.rawValue) == ["pronoun", "genderPersonNumber"])
        #expect(DoerQuestionStyle(rawValue: "genderPersonNumber") == .genderPersonNumber)
    }

    /// The app model starts a run with the style, the cover reads it back off the run, and the Full
    /// table asks which slots a card's rows mark. Each closure is made and never called.
    @Test func theAppStartsARunWithAStyleAndReadsItBack() {
        let _: @MainActor (QuizRunStarter, WordPool, SessionKind, DoerQuestionStyle) -> QuizRun? = {
            guard let run = $0.start(drawingFrom: $1, as: $2, doerQuestionStyle: $3) else { return nil }
            return run
        }
        let _: @MainActor (QuizRun) -> DoerQuestionStyle = { $0.doerQuestionStyle }
        let _: ([AxisRow], PronounSlot) -> Set<PronounSlot> = { doerSlotsMarkedRight(by: $0, drawnSlot: $1) }
        let _: (WordPool, DoerQuestionStyle) -> Relevance = {
            Relevance(of: $0, droppedForSession: [], doerQuestionStyle: $1)
        }
    }

    /// The chips' terms, as the parse card and Results name them.
    @Test func theChipsAreNamedByTheGlossary() {
        #expect(GrammaticalGender.feminine.term == Term("feminine", "مُؤَنَّث"))
        #expect(GrammaticalPerson.first.term == Term("1st", "مُتَكَلِّم"))
        #expect(GrammaticalNumber.dual.term == Term("dual", "مُثَنًّى"))
    }
}
