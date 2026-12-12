// The Pick the verb from its meaning row's tips on real questions: each way the word picked can differ, read through the public lookup.

import SarfCore
import Testing
@testable import SarfQuiz
@testable import SarfTips

@Suite("FromMeaningTips on real questions")
struct FromMeaningTipsTests {
    private let questions: TipQuestions

    init() throws {
        questions = try TipQuestions()
    }

    /// 'He will not write' answered without لَنْ gets the لَنْ tip.
    @Test func willNotAnsweredWithoutLan() throws {
        #expect(try tip(for: ("كتب", .mudari, .malum, .nasb, .p3ms), picking: { $0.mood != .nasb })
            == .named("from-meaning-will-not-is-lan"))
    }

    /// 'He did not write' answered without لَمْ gets the لَمْ tip.
    @Test func didNotAnsweredWithoutLam() throws {
        #expect(try tip(for: ("كتب", .mudari, .malum, .jazm, .p3ms), picking: { $0.mood != .jazm })
            == .named("from-meaning-did-not-is-lam"))
    }

    /// لَنْ or لَمْ picked for 'he wrote' gets the tip on that particle.
    @Test func aParticlePickedForAMeaningWithNoNot() throws {
        #expect(try tip(for: ("كتب", .madi, .malum, nil, .p3ms), picking: { $0.mood == .nasb })
            == .named("from-meaning-will-not-is-lan"))
        #expect(try tip(for: ("كتب", .madi, .malum, nil, .p3ms), picking: { $0.mood == .jazm })
            == .named("from-meaning-did-not-is-lam"))
    }

    /// The marfūʿ muḍāriʿ picked for 'he wrote' gets the past-or-present tip.
    @Test func anotherTensePicked() throws {
        #expect(try tip(for: ("كتب", .madi, .malum, nil, .p3ms), picking: { $0.tense == .mudari && $0.mood == .raf })
            == .named("from-meaning-past-or-present"))
    }

    /// The māḍī picked for 'write!' gets the command tip.
    @Test func aCommandMissed() throws {
        #expect(try tip(for: ("كتب", .amr, .malum, nil, .p2ms), picking: { $0.tense == .madi })
            == .named("from-meaning-command-is-amr"))
    }

    /// كُتِبَ picked for 'he wrote' reads the Voice row's grid.
    @Test func anotherVoicePicked() throws {
        #expect(try tip(for: ("كتب", .madi, .malum, nil, .p3ms),
                        picking: { $0.tense == .madi && $0.voice == .majhul && $0.slot == .p3ms })
            == .named("voice-damma-then-kasra"))
    }

    /// كَتَبَتْ picked for 'he wrote' reads the Pronoun row's grid, for the two pronouns.
    @Test func anotherDoerPicked() throws {
        #expect(try tip(for: ("كتب", .madi, .malum, nil, .p3ms),
                        picking: { $0.tense == .madi && $0.voice == .malum && $0.slot == .p3fs })
            == .named("pronoun-madi-huwa-hiya"))
    }

    /// لَنْ يَكْتُبُوا picked for 'he will not write': the student had لَنْ right, so the tip is on the pronouns.
    @Test func anotherDoerPickedAfterTheSameParticle() throws {
        #expect(try tip(for: ("كتب", .mudari, .malum, .nasb, .p3ms),
                        picking: { $0.mood == .nasb && $0.voice == .malum && $0.slot == .p3mp })
            == .named("pronoun-mudari-huwa-hum"))
        #expect(try tip(for: ("كتب", .mudari, .malum, .jazm, .p3ms),
                        picking: { $0.mood == .jazm && $0.voice == .malum && $0.slot == .p3mp })
            == .named("pronoun-mudari-huwa-hum"))
    }

    /// The tip for this Form I word's meaning, the first offered word `picking`
    /// accepts picked, from the first seed that offers one.
    private func tip(for word: (rootKey: String, tense: Tense, voice: Voice, mood: Mood?, slot: PronounSlot),
                     picking: (WordSpec) -> Bool) throws -> Tip? {
        let drawn = try questions.drawn(word.rootKey, .i, word.tense, word.voice, word.mood, word.slot)
        let pool = questions.everyChart(of: .fromMeaning, verbTypes: [.salim], forms: [.i])
        for seed in UInt64(0)..<400 {
            var random = SeededRandomSource(seed: seed)
            guard let question = fromMeaningQuestion(about: drawn, in: pool, using: &random) else { continue }
            let offered = try TipQuestions.options(of: question).first { option in
                !option.isCorrect && option.wordSpec.map(picking) == true
            }
            guard let offered else { continue }
            return try TipQuestions.tip(answering: question, with: .choice(picked: [offered.key]))
        }
        Issue.record("no seed offers the word wanted")
        return nil
    }
}
