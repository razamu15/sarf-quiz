// singleCorrect: one right option among wrong ones, each offered once in a shuffled order, answered with one tap.

import Foundation
import Testing
@testable import SarfQuiz

// FUTURE FIX, one seeded source: use the pool's SeededRandomSource once it
// exists, and drop this one.
/// A source seeded by a number, stepping as SplitMix64 does: the same seed
/// gives the same draws on every run.
///
/// Used by: the tests below.
private struct SeededSource: RandomSource {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

/// The meaning sample's options: لَنْ تُنْصَرَ right; تَنْصُرْ, نُصِرَتْ and تُنْصَرُ wrong.
///
/// Used by: the tests below.
private func meaningOptions() throws -> (right: AnswerOption, wrong: [AnswerOption]) {
    let sample = try QuestionSamples.fromMeaning()
    let options = try #require(oneTapOptions(sample.response))
    let right = try #require(options.first { $0.isCorrect })
    return (right, options.filter { !$0.isCorrect })
}

/// A response's options, or nil if it isn't a choice that one tap answers.
///
/// Used by: the tests below.
private func oneTapOptions(_ response: Response) -> [AnswerOption]? {
    guard case .choice(.one, let options) = response else { return nil }
    return options
}

@Suite("One right option among wrong ones")
struct SingleCorrectTests {
    /// Over 64 seeds: every option offered once, the right one still the only
    /// right one, and one tap answers it.
    @Test func everyOptionIsOfferedOnce() throws {
        let (right, wrong) = try meaningOptions()
        for seed in UInt64(0)..<64 {
            var random = SeededSource(seed: seed)
            let options = try #require(oneTapOptions(singleCorrect(right, among: wrong, using: &random)))
            #expect(options.count == wrong.count + 1)
            #expect(Set(options) == Set([right] + wrong))
            #expect(options.filter(\.isCorrect) == [right])
        }
    }

    /// The options are shuffled: over 64 seeds the right one sits in each place.
    @Test func theRightOptionCanSitAnywhere() throws {
        let (right, wrong) = try meaningOptions()
        var places: Set<Int> = []
        for seed in UInt64(0)..<64 {
            var random = SeededSource(seed: seed)
            let options = try #require(oneTapOptions(singleCorrect(right, among: wrong, using: &random)))
            places.insert(try #require(options.firstIndex(of: right)))
        }
        #expect(places == [0, 1, 2, 3])
    }

    /// Two sources with the same seed give the same order.
    @Test func theSameSeedGivesTheSameOrder() throws {
        let (right, wrong) = try meaningOptions()
        var first = SeededSource(seed: 7)
        var second = SeededSource(seed: 7)
        #expect(singleCorrect(right, among: wrong, using: &first) == singleCorrect(right, among: wrong, using: &second))
    }

    /// Whatever the order, tapping the right option is right and any other is wrong.
    @Test func tappingTheRightOptionIsRight() throws {
        let (right, wrong) = try meaningOptions()
        let sample = try QuestionSamples.fromMeaning()
        var random = SeededSource(seed: 3)
        let question = Question(category: sample.category, wordSpec: sample.wordSpec, prompt: sample.prompt,
                                response: singleCorrect(right, among: wrong, using: &random), feedback: sample.feedback)
        #expect(grade(question, .choice(picked: [right.key]), answeredAt: Date()).isCorrect)
        for option in wrong {
            #expect(!grade(question, .choice(picked: [option.key]), answeredAt: Date()).isCorrect)
        }
    }

    // The iOS simulator has no exit tests, so these run only under `swift test` on the Mac.
    #if os(macOS)
    @Test func aRightOptionMarkedWrongStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let (right, wrong) = try meaningOptions()
            let marked = AnswerOption(key: right.key, wordSpec: right.wordSpec, isCorrect: false,
                                      governingParticle: right.governingParticle)
            var random = SeededSource(seed: 0)
            _ = singleCorrect(marked, among: wrong, using: &random)
        }
        #expect(standardError(result).contains("is marked wrong"))
    }

    @Test func aWrongOptionMarkedRightStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let (right, wrong) = try meaningOptions()
            var random = SeededSource(seed: 0)
            _ = singleCorrect(right, among: wrong + [right], using: &random)
        }
        #expect(standardError(result).contains("a wrong option is marked right"))
    }

    /// تَنْصُرْ offered twice, once after لَمْ and once after لَنْ: one key, so
    /// one option.
    @Test func aKeyOfferedTwiceStops() async {
        let result = await #expect(processExitsWith: .failure, observing: [\.standardErrorContent]) {
            let (right, wrong) = try meaningOptions()
            let first = try #require(wrong.first)
            let again = AnswerOption(key: first.key, wordSpec: first.wordSpec, isCorrect: false, governingParticle: "لَنْ")
            var random = SeededSource(seed: 0)
            _ = singleCorrect(right, among: wrong + [again], using: &random)
        }
        #expect(standardError(result).contains("an option key is offered twice"))
    }
    #endif
}
