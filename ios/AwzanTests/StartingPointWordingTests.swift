// The lines the coverage questions work out: each row's small line, a folded section's summary, the Forms row, the button and the Arabic on each card and row.

import SarfCore
import SarfQuiz
import Testing
@testable import Awzan

struct StartingPointWordingTests {
    private let playable: [VerbType] = [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa]

    private func list(_ coverage: Coverage) -> CoverageList {
        CoverageList(changing: coverage, playableTypes: playable)
    }

    private func list(tables: Set<CoveredTable>) -> CoverageList {
        list(Coverage(tables: tables, verbs: .commonVerbs, forms: [.i]))
    }

    @Test func aChartCoveredInPartSaysWhichPart() {
        func detail(_ chart: CoverageListChart, _ tables: Set<CoveredTable>) -> String? {
            StartingPointWording.detail(of: chart, in: list(tables: tables))
        }
        #expect(detail(.present, []) == "with iʿrāb")
        #expect(detail(.present, [.present, .mansubAndMajzum]) == "with iʿrāb")
        #expect(detail(.present, [.present]) == "marfūʿ only")
        #expect(detail(.present, [.mansubAndMajzum]) == "manṣūb and majzūm only")
        #expect(detail(.passive, []) == nil)
        #expect(detail(.passive, [.passivePast, .passivePresent]) == nil)
        #expect(detail(.passive, [.passivePast]) == "past only")
        #expect(detail(.passive, [.passivePresent]) == "present only")
        #expect(detail(.past, [.past]) == nil)
        #expect(detail(.command, []) == nil)
    }

    @Test func aFoldedSectionSaysWhatIsTicked() {
        let everything = list(.startingPoint(for: .advanced))
        #expect(StartingPointWording.summary(of: .charts, in: everything) == "Past · Present · Command · Passive")
        #expect(StartingPointWording.summary(of: .kindsOfVerb, in: everything) == "Sound · Doubled · Weak")
        #expect(StartingPointWording.summary(of: .forms, in: everything)
                == "I · II · III · IV · V · VI · VII · VIII · X")

        let some = list(Coverage(tables: [.past, .present], verbs: .verbTypes([.salim, .ajwafWaw, .ajwafYa]), forms: []))
        #expect(StartingPointWording.summary(of: .charts, in: some) == "Past · Present (marfūʿ only)")
        #expect(StartingPointWording.summary(of: .kindsOfVerb, in: some) == "Sound · Weak (Hollow only)")
        #expect(StartingPointWording.summary(of: .forms, in: some) == "None picked")

        #expect(StartingPointWording.summary(of: .kindsOfVerb, in: list(tables: [.past])) == "Common verbs")
    }

    @Test func theFormsRowNamesOneFormInFull() {
        func value(_ forms: Set<VerbForm>) -> String {
            StartingPointWording.formsValue(in: list(Coverage(tables: [.past], verbs: .verbTypes([.salim]), forms: forms)))
        }
        #expect(value([.i]) == "Form I")
        #expect(value([.x, .ii]) == "II · X")
        #expect(value([]) == "None picked")
    }

    @Test func theButtonIsStartOrDone() {
        #expect(StartingPointWording.button(for: .startingPoint(.beginner)) == "Start")
        #expect(StartingPointWording.button(for: .savedCoverage) == "Done")
    }

    /// Each card's word and each form's pattern are made, or the glossary's.
    @MainActor @Test func theArabicOnTheCardsAndRows() throws {
        let app = try AppModel.load(guidesSeenStore: GuidesSeenStoreInMemory())
        let words = StartingPointWords.make(tables: app.coverageExamples, lexicon: app.lexicon,
                                            conjugation: app.conjugation)
        #expect(StudentLevel.allCases.map(words.word(for:)) == ["كَتَبَ", "يُنْصَرُ", "اِسْتَفْعَلَ"])
        #expect(words.pattern(of: .i) == "فَعَلَ")
        #expect(words.pattern(of: .viii) == "اِفْتَعَلَ")
    }
}
