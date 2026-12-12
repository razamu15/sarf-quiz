// A plan's charts, and how a plan is saved.
//
// The chart checks are the ones in the JS smoke test ("The shared configuration:
// one plan, three quiz types"), ported one for one, plus every combination of the
// three axes against a second reading of the same rule.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

func plan(
    quizType: QuizType = .identify, tenses: Set<Tense> = [], voices: Set<Voice> = [],
    moods: Set<Mood> = [], forms: Set<VerbForm> = [], verbTypes: Set<VerbType> = [],
    derivedNounTypes: Set<DerivedNounType> = Set(DerivedNounType.allCases), length: QuizPlan.Length = .fixed(10)
) -> QuizPlan {
    QuizPlan(quizType: quizType, tenses: tenses, voices: voices, moods: moods,
             forms: forms, verbTypes: verbTypes, derivedNounTypes: derivedNounTypes, length: length)
}

private func shape(_ tense: Tense, _ voice: Voice, _ mood: Mood?) -> ChartShape {
    ChartShape(tense: tense, voice: voice, mood: mood)!
}

/// Every way of ticking some of a set of choices, including none.
private func everySelection<Value: CaseIterable & Hashable>(of _: Value.Type) -> [Set<Value>] {
    let all = Array(Value.allCases)
    return (0..<(1 << all.count)).map { bits in
        Set(all.indices.filter { bits & (1 << $0) != 0 }.map { all[$0] })
    }
}

@Suite("Plan charts")
struct PlanChartsTests {
    @Test func thePresentActiveInRafAndNasb() {
        let charts = plan(tenses: [.mudari], voices: [.malum], moods: [.raf, .nasb]).charts
        #expect(charts == [shape(.mudari, .malum, .raf), shape(.mudari, .malum, .nasb)])
    }

    @Test func theCommandIgnoresVoiceAndMood() {
        let charts = plan(tenses: [.madi, .amr], voices: [.malum, .majhul], moods: [.raf]).charts
        #expect(charts == [shape(.madi, .malum, nil), shape(.madi, .majhul, nil), shape(.amr, .malum, nil)])
    }

    @Test func theCommandStandsAloneWithNothingElseTicked() {
        #expect(plan(tenses: [.amr]).charts == [shape(.amr, .malum, nil)])
    }

    @Test func theMoodIsIrrelevantToThePast() {
        #expect(plan(tenses: [.madi], voices: [.majhul]).charts == [shape(.madi, .majhul, nil)])
    }

    /// A tense with no voice, or a present with no mood, admits nothing.
    @Test func anEmptyAxisAdmitsNothing() {
        #expect(plan(voices: [.malum], moods: [.raf]).charts.isEmpty)
        #expect(plan(tenses: [.madi]).charts.isEmpty)
        #expect(plan(tenses: [.mudari], moods: [.raf]).charts.isEmpty)
        #expect(plan(tenses: [.mudari], voices: [.malum]).charts.isEmpty)
    }

    /// The mood is kept when the present isn't ticked, and does nothing.
    @Test func aMoodWithoutThePresentChangesNoCharts() {
        let with = plan(tenses: [.madi], voices: [.malum], moods: [.raf, .jazm])
        let without = plan(tenses: [.madi], voices: [.malum])
        #expect(with.charts == without.charts)
        #expect(with.moods == [.raf, .jazm])
    }

    @Test func everythingTickedIsAllNineChartsInTablesOrder() {
        let all = plan(tenses: Set(Tense.allCases), voices: Set(Voice.allCases), moods: Set(Mood.allCases))
        #expect(all.charts == ChartShape.all)
    }

    /// Every one of the 8 × 4 × 8 combinations, against the rule written out the
    /// long way: a loop per axis, with the command handled first.
    @Test func everyCombinationMatchesTheRuleWrittenOutByHand() {
        var combinations = 0
        for tenses in everySelection(of: Tense.self) {
            for voices in everySelection(of: Voice.self) {
                for moods in everySelection(of: Mood.self) {
                    var expected = Set<ChartShape>()
                    for tense in tenses {
                        if tense == .amr {
                            expected.insert(shape(.amr, .malum, nil))
                            continue
                        }
                        for voice in voices {
                            if tense == .madi {
                                expected.insert(shape(.madi, voice, nil))
                            } else {
                                for mood in moods { expected.insert(shape(.mudari, voice, mood)) }
                            }
                        }
                    }
                    let charts = plan(tenses: tenses, voices: voices, moods: moods).charts
                    #expect(charts == ChartShape.all.filter(expected.contains), "\(tenses) \(voices) \(moods)")
                    combinations += 1
                }
            }
        }
        #expect(combinations == 256)
    }
}

@Suite("Saved plans")
struct PlanStorageTests {
    private func json(_ plan: QuizPlan) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        return String(decoding: try encoder.encode(plan), as: UTF8.self)
    }

    @Test func aPlanIsSavedLikeThis() throws {
        let saved = plan(
            quizType: .produce, tenses: [.mudari, .madi], voices: [.malum], moods: [.raf],
            forms: [.x, .i], verbTypes: [.mudaaf, .salim], derivedNounTypes: [.masdar, .ismFail], length: .fixed(20))
        #expect(try json(saved) ==
            #"{"derivedNounTypes":["ismFail","masdar"],"forms":["I","X"],"length":20,"moods":["raf"],"quizType":"produce","tenses":["madi","mudari"],"verbTypes":["salim","mudaaf"],"voices":["malum"]}"#)
    }

    /// A set has no order of its own; the saved list does, so the same plan is
    /// always the same bytes. All ten forms make an accident unlikely.
    @Test func aListIsInTheOrderOfTheCases() throws {
        let saved = plan(forms: Set(VerbForm.allCases.reversed()), verbTypes: Set(VerbType.allCases.reversed()))
        let text = try json(saved)
        let forms = VerbForm.allCases.map { "\"\($0.rawValue)\"" }.joined(separator: ",")
        let types = VerbType.allCases.map { "\"\($0.rawValue)\"" }.joined(separator: ",")
        #expect(text.contains("\"forms\":[\(forms)]"))
        #expect(text.contains("\"verbTypes\":[\(types)]"))
    }

    /// The kinds of derived noun are saved in the order of the cases too.
    @Test func derivedNounTypesAreSavedInCaseOrder() throws {
        let text = try json(plan(derivedNounTypes: [.masdar, .ismMaful, .ismFail]))
        #expect(text.contains(#""derivedNounTypes":["ismFail","ismMaful","masdar"]"#))
    }

    @Test func emptyAxesAreSavedEmpty() throws {
        let text = try json(plan(derivedNounTypes: []))
        #expect(text == #"{"derivedNounTypes":[],"forms":[],"length":10,"moods":[],"quizType":"identify","tenses":[],"verbTypes":[],"voices":[]}"#)
    }

    @Test func aLengthIsANumberOrTheWordEndless() throws {
        let encoder = JSONEncoder()
        #expect(String(decoding: try encoder.encode(QuizPlan.Length.fixed(5)), as: UTF8.self) == "5")
        #expect(String(decoding: try encoder.encode(QuizPlan.Length.endless), as: UTF8.self) == "\"endless\"")
    }

    @Test func aLengthReadsBack() throws {
        let decoder = JSONDecoder()
        #expect(try decoder.decode(QuizPlan.Length.self, from: Data("20".utf8)) == .fixed(20))
        #expect(try decoder.decode(QuizPlan.Length.self, from: Data("\"endless\"".utf8)) == .endless)
    }

    @Test func aLengthBelowOneOrUnknownIsRefused() {
        for saved in ["0", "-3", "\"forever\"", "2.5", "null", "[]"] {
            #expect(throws: DecodingError.self, "\(saved)") {
                try JSONDecoder().decode(QuizPlan.Length.self, from: Data(saved.utf8))
            }
        }
    }
}
