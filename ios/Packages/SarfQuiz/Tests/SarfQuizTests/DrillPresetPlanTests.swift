// Each Home drill's plan, and each drill started as Home starts it: its pool walked, drawn by the run's drawing start.

import Foundation
import SarfCore
// CHOICE: not @testable, so every call below is one Home can make.
import SarfQuiz
import Testing

/// The bundled lexicon and service, loaded once for every test below.
///
/// Used by: the tests below.
private let bundled = Result { (lexicon: try LexiconService.load(), conjugation: try ConjugationService.load()) }

/// The types a student can drill under this gate.
///
/// Used by: the tests below.
private func playableTypes(_ gate: ContentGate) throws -> [VerbType] {
    let (lexicon, conjugation) = try bundled.get()
    return lexicon.availableTypes(gate: gate, conjugation: conjugation)
}

/// A drill's pool, walked as Home walks it.
///
/// Used by: the tests below.
private func pool(of drill: DrillPreset, playableTypes: [VerbType]) throws -> WordPool {
    let (lexicon, conjugation) = try bundled.get()
    return WordPool(plan: drill.plan(playableTypes: playableTypes), lexicon: lexicon, conjugation: conjugation)
}

/// A drill started as Home starts it, from a seeded source, on a stopped clock.
///
/// Used by: the tests below.
@MainActor
private func started(_ drill: DrillPreset, from pool: WordPool, seed: UInt64,
                     recorder: any SessionRecorder = NoHistoryRecorder()) -> QuizRun? {
    QuizRun.start(drawingFrom: pool, as: .preset(drill), recorder: recorder, random: SeededRandomSource(seed: seed),
                  now: { Date(timeIntervalSince1970: 1_793_784_600) })   // 2026-11-04 09:30 UTC
}

/// The words a run's cards show, in order.
///
/// Used by: aSeededDrillIsFiveParseCardsWithNoWordTwice.
@MainActor
private func wordsShown(_ run: QuizRun) -> [String] {
    run.questions.compactMap { question in
        guard case .word(let text, _) = question.prompt else { return nil }
        return text
    }
}

/// The gate v1 ships with, mahmūz and lafīf held back.
///
/// Used by: the tests below.
private let shippedGate = ContentGate(mahmuz: false, lafif: false)

@Suite("Home's drills") @MainActor
struct DrillPresetPlanTests {
    /// Each drill's plan under v1's gate, typed out from the Home spec's table.
    /// Mahmūz is held back, and lafīf has no engine, so neither is in a plan. Only
    /// Mazīd fīhi takes majhūl.
    @Test func theShippedPlans() throws {
        let playable = try playableTypes(shippedGate)
        let charts = (tenses: Set<Tense>([.madi, .mudari]), voices: Set<Voice>([.malum]), moods: Set<Mood>([.raf]))
        #expect(DrillPreset.salim.plan(playableTypes: playable) == QuizPlan(
            quizType: .identify, tenses: charts.tenses, voices: charts.voices, moods: charts.moods,
            forms: [.i], verbTypes: [.salim, .mudaaf], derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5)))
        #expect(DrillPreset.mutall.plan(playableTypes: playable) == QuizPlan(
            quizType: .identify, tenses: charts.tenses, voices: charts.voices, moods: charts.moods,
            forms: [.i], verbTypes: [.ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa, .mithalWaw, .mithalYa],
            derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5)))
        #expect(DrillPreset.mazeed.plan(playableTypes: playable) == QuizPlan(
            quizType: .identify, tenses: charts.tenses, voices: [.malum, .majhul], moods: charts.moods,
            forms: [.ii, .iii, .iv, .v, .vi, .vii, .viii, .ix, .x],
            verbTypes: [.salim, .mudaaf, .mithalWaw, .mithalYa, .ajwafWaw, .ajwafYa, .naqisWaw, .naqisYa],
            derivedNounTypes: Set(DerivedNounType.allCases), length: .fixed(5)))
    }

    /// The startup guard the Home spec asks for: every drill, under v1's gate and
    /// with every engine type released, has words, and a seeded drill of it is five
    /// parse cards with no word twice. These pools are large, so a repeat is rare
    /// here; DrillPresetNoWordTwiceTests pins the rule on a pool of one verb.
    @Test(arguments: DrillPreset.allCases, [shippedGate, ContentGate(mahmuz: true, lafif: true)])
    func aSeededDrillIsFiveParseCardsWithNoWordTwice(drill: DrillPreset, gate: ContentGate) throws {
        let pool = try pool(of: drill, playableTypes: try playableTypes(gate))
        #expect(pool.wordCount > 0, "\(drill) has no words")
        for seed in UInt64(0)..<100 {
            let run = try #require(started(drill, from: pool, seed: seed))
            #expect(run.questions.count == 5 && run.total == 5)
            #expect(run.questions.allSatisfy { $0.category == .parse })
            let words = wordsShown(run)
            #expect(words.count == 5 && Set(words).count == 5, "\(drill) with seed \(seed): \(words)")
        }
    }

    /// The session opens as the drill that started it, with the drill's plan, so
    /// Home's Quick practice and Results' label can say which drill it was.
    @Test(arguments: DrillPreset.allCases)
    func theSessionOpensAsTheDrill(drill: DrillPreset) throws {
        let playable = try playableTypes(shippedGate)
        let recorder = RecorderKeepingALog()
        let run = try #require(started(drill, from: try pool(of: drill, playableTypes: playable), seed: 0,
                                       recorder: recorder))
        #expect(run.sessionKind == .preset(drill))
        #expect(run.plan == drill.plan(playableTypes: playable))
        #expect(recorder.log == ["open \(drill.rawValue)"])
        #expect(recorder.plansOpened.map(\.length) == [.fixed(5)])
    }

    /// A drill none of whose types is playable has no words, so Home greys it out,
    /// and a start gives no run and opens no session.
    @Test func aDrillWithNoPlayableTypeStartsNothing() throws {
        let pool = try pool(of: .mutall, playableTypes: [.salim])
        #expect(pool.plan.verbTypes.isEmpty)
        #expect(pool.wordCount == 0)
        let recorder = RecorderKeepingALog()
        #expect(started(.mutall, from: pool, seed: 0, recorder: recorder) == nil)
        #expect(recorder.log.isEmpty)
    }

    /// One mood: no drill asks the iʿrāb. Only the mazīd drill, with its many forms
    /// and both voices, asks the form and Voice.
    @Test(arguments: [
        (DrillPreset.salim, [ParseAxis.tense, .doer]),
        (.mutall, [.tense, .doer]),
        (.mazeed, [.form, .tense, .voice, .doer]),
    ])
    func eachDrillAsksTheseRows(drill: DrillPreset, rows: [ParseAxis]) throws {
        let run = try #require(started(drill, from: try pool(of: drill, playableTypes: try playableTypes(shippedGate)),
                                       seed: 0))
        for question in run.questions {
            guard case .parse(let asked) = question.response else {
                Issue.record("\(drill) dealt a card that is not a parse card")
                return
            }
            #expect(asked.map(\.axis) == rows)
        }
    }

    /// A Mazīd fīhi drill still deals five cards, each with a Voice row, and across
    /// seeds it deals words of both voices.
    @Test func aMazidDrillDealsBothVoices() throws {
        let pool = try pool(of: .mazeed, playableTypes: try playableTypes(shippedGate))
        var voicesDealt: Set<Voice> = []
        for seed in UInt64(0)..<20 {
            let run = try #require(started(.mazeed, from: pool, seed: seed))
            #expect(run.questions.count == 5)
            for question in run.questions {
                guard case .parse(let asked) = question.response else {
                    Issue.record("Mazīd fīhi dealt a card that is not a parse card")
                    return
                }
                #expect(asked.contains { $0.axis == .voice })
                voicesDealt.insert(try #require(question.wordSpec.shape, "a parse card's word sits in a chart").voice)
            }
        }
        #expect(voicesDealt == [.malum, .majhul])
    }
}
