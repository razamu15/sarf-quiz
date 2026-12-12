// A saved plan coming back: what is kept, what is left out and reported, and what
// can't be read at all.

import Foundation
import SarfCore
import Testing
@testable import SarfQuiz

private let everyType = VerbType.allCases

/// A saved plan written by hand, so a name that no longer exists can be in it.
private func saved(
    quizType: String = "identify", tenses: [String] = ["madi"], voices: [String] = ["malum"],
    moods: [String] = ["raf"], forms: [String] = ["I"], verbTypes: [String] = ["salim"],
    derivedNounTypes: [String]? = ["ismFail", "ismMaful", "masdar", "ismZarf", "ismAla"], length: String = "10"
) -> Data {
    func list(_ names: [String]) -> String { "[" + names.map { "\"\($0)\"" }.joined(separator: ",") + "]" }
    // A plan saved before the kinds could be chosen has no such key.
    let derivedNounTypesKey = derivedNounTypes.map { "\"derivedNounTypes\":\(list($0))," } ?? ""
    return Data("""
        {"quizType":"\(quizType)","tenses":\(list(tenses)),"voices":\(list(voices)),"moods":\(list(moods)),\
        "forms":\(list(forms)),"verbTypes":\(list(verbTypes)),\(derivedNounTypesKey)"length":\(length)}
        """.utf8)
}

@Suite("Restoring a plan")
struct PlanRestoreTests {
    /// What the app writes is what it reads, with nothing left out.
    @Test func aSavedPlanComesBackEqual() throws {
        let original = plan(
            quizType: .derived, tenses: [.madi, .mudari, .amr], voices: [.malum, .majhul], moods: [.raf, .jazm],
            forms: [.i, .ii, .x], verbTypes: [.salim, .ajwafWaw, .naqisYa], length: .endless)
        let back = try QuizPlan.restore(from: JSONEncoder().encode(original), playableTypes: everyType)
        #expect(back.plan == original)
        #expect(back.dropped.isEmpty)
    }

    @Test func everyQuizTypeAndLengthComesBack() throws {
        for quizType in QuizType.allCases {
            for length in [QuizPlan.Length.fixed(1), .fixed(20), .endless] {
                let original = plan(quizType: quizType, length: length)
                let back = try QuizPlan.restore(from: JSONEncoder().encode(original), playableTypes: everyType)
                #expect(back.plan == original, "\(quizType) \(length)")
            }
        }
    }

    /// An axis saved with nothing in it stays empty: nothing stands in for it.
    @Test func emptyAxesStayEmpty() throws {
        let back = try QuizPlan.restore(
            from: saved(tenses: [], voices: [], moods: [], forms: [], verbTypes: []), playableTypes: everyType)
        #expect(back.plan == plan())
        #expect(back.dropped.isEmpty)
    }

    /// A kind of derived noun that was ticked comes back ticked, and one left out stays out.
    @Test func theKindsOfDerivedNounComeBack() throws {
        let original = plan(quizType: .derived, derivedNounTypes: [.ismFail, .masdar])
        let back = try QuizPlan.restore(from: JSONEncoder().encode(original), playableTypes: everyType)
        #expect(back.plan.derivedNounTypes == [.ismFail, .masdar])
        let none = try QuizPlan.restore(from: saved(derivedNounTypes: []), playableTypes: everyType)
        #expect(none.plan.derivedNounTypes.isEmpty)
    }

    /// A plan saved before the kinds could be chosen drew three kinds, so it comes back with those three.
    @Test func aPlanSavedBeforeTheKindsWereChosenHasAllThree() throws {
        let back = try QuizPlan.restore(from: saved(quizType: "derived", derivedNounTypes: nil), playableTypes: everyType)
        #expect(back.plan.derivedNounTypes == [.ismFail, .ismMaful, .masdar])
        #expect(back.dropped.isEmpty)
    }

    /// A kind that no longer exists is left out and reported, like any other choice.
    @Test func aDerivedNounTypeThatNoLongerExistsIsLeftOutAndReported() throws {
        let back = try QuizPlan.restore(from: saved(derivedNounTypes: ["ismFail", "ismSifa"]), playableTypes: everyType)
        #expect(back.plan.derivedNounTypes == [.ismFail])
        #expect(back.dropped == [DroppedChoice(axis: .derivedNounType, value: "ismSifa")])
    }

    @Test func aVerbTypeThatNoLongerExistsIsLeftOutAndReported() throws {
        let back = try QuizPlan.restore(
            from: saved(verbTypes: ["salim", "naqis_mixed", "mudaaf"]), playableTypes: everyType)
        #expect(back.plan.verbTypes == [.salim, .mudaaf])
        #expect(back.dropped == [DroppedChoice(axis: .verbType, value: "naqis_mixed")])
    }

    /// A type that exists but isn't offered right now is left out the same way.
    @Test func aVerbTypeThatIsNotPlayableIsLeftOutAndReported() throws {
        let back = try QuizPlan.restore(
            from: saved(verbTypes: ["salim", "lafif_mafruq", "lafif_maqrun"]), playableTypes: [.salim, .mudaaf])
        #expect(back.plan.verbTypes == [.salim])
        #expect(back.dropped == [
            DroppedChoice(axis: .verbType, value: "lafif_mafruq"),
            DroppedChoice(axis: .verbType, value: "lafif_maqrun"),
        ])
    }

    @Test func nothingPlayableLeavesNoVerbTypes() throws {
        let back = try QuizPlan.restore(from: saved(verbTypes: ["salim", "mudaaf"]), playableTypes: [])
        #expect(back.plan.verbTypes.isEmpty)
        #expect(back.dropped.count == 2)
    }

    @Test func everyAxisReportsWhatItLost() throws {
        let back = try QuizPlan.restore(
            from: saved(tenses: ["madi", "future"], voices: ["malum", "neuter"], moods: ["raf", "subjunctive"],
                        forms: ["I", "XI"], verbTypes: ["salim", "weak"]),
            playableTypes: everyType)
        #expect(back.plan == plan(tenses: [.madi], voices: [.malum], moods: [.raf], forms: [.i], verbTypes: [.salim]))
        #expect(back.dropped == [
            DroppedChoice(axis: .tense, value: "future"),
            DroppedChoice(axis: .voice, value: "neuter"),
            DroppedChoice(axis: .mood, value: "subjunctive"),
            DroppedChoice(axis: .form, value: "XI"),
            DroppedChoice(axis: .verbType, value: "weak"),
        ])
    }

    /// Form IX has no charts but is a real form, so a plan keeps it.
    @Test func recognitionOnlyFormIXIsKept() throws {
        let back = try QuizPlan.restore(from: saved(forms: ["I", "IX"]), playableTypes: everyType)
        #expect(back.plan.forms == [.i, .ix])
        #expect(back.dropped.isEmpty)
    }

    /// No other quiz type stands in for one that is gone.
    @Test func anUnknownQuizTypeCannotBeRestored() {
        #expect(throws: PlanRestoreError.unknownQuizType("tamyiz")) {
            try QuizPlan.restore(from: saved(quizType: "tamyiz"), playableTypes: everyType)
        }
    }

    @Test func aPlanThatIsNotAPlanCannotBeRestored() {
        let unreadable = [
            Data("not json".utf8),
            Data("[]".utf8),
            Data(#"{"quizType":"identify"}"#.utf8),
            saved(length: "0"),
            saved(length: "\"forever\""),
            saved(length: "null"),
        ]
        for data in unreadable {
            #expect(throws: PlanRestoreError.unreadable, "\(String(decoding: data, as: UTF8.self))") {
                try QuizPlan.restore(from: data, playableTypes: everyType)
            }
        }
    }
}
