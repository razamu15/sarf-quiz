// The English readings and the governing particles, with smoke.mjs's meaning cases ported as they are.

import SarfCore
import Testing
@testable import SarfQuiz

@Suite("Meaning service")
struct MeaningServiceTests {
    // MARK: Helpers

    /// A root from the bundled lexicon, or the test fails.
    ///
    /// Used by: every test here.
    private func root(_ key: String) throws -> Root {
        try #require(try LexiconService.load().root(forKey: key), "\(key) is not in the lexicon")
    }

    /// One of the nine charts of a root's form, or the test fails.
    ///
    /// Used by: every verb reading here.
    private func spec(_ key: String, _ form: VerbForm, _ tense: Tense, _ voice: Voice,
                      _ mood: Mood? = nil) throws -> ConjugationSpec {
        ConjugationSpec(root: try root(key), form: form,
                        shape: try #require(ChartShape(tense: tense, voice: voice, mood: mood)))
    }

    /// The reading of one cell of نصر, Form I: the present in a mood, or the past
    /// active when `mood` is nil.
    ///
    /// Used by: the iʿrāb-aware readings below.
    private func nasara(_ mood: Mood?, _ slot: PronounSlot = .p3ms, _ voice: Voice = .malum,
                        preferring particle: GoverningParticle? = nil) throws -> String? {
        let chart = mood == nil ? try spec("نصر", .i, .madi, .malum) : try spec("نصر", .i, .mudari, voice, mood)
        return MeaningService.verbMeaning(chart, slot: slot, preferring: particle)
    }

    /// نصر's word in a chart, behind the particle that governs it.
    ///
    /// Used by: the verbPhrase tests below.
    private func phrase(_ tense: Tense, _ mood: Mood?, _ slot: PronounSlot,
                        preferring particle: GoverningParticle? = nil) throws -> String {
        let chart = try spec("نصر", .i, tense, .malum, mood)
        let word = try #require(try ConjugationService.load().conjugate(chart, slot: slot))
        return MeaningService.verbPhrase(chart, word: word, preferring: particle)
    }

    // MARK: smoke.mjs, "English meaning rendering"

    @Test func verbReadings() throws {
        #expect(MeaningService.verbMeaning(try spec("كتب", .i, .madi, .malum), slot: .p3ms) == "he wrote")
        #expect(MeaningService.verbMeaning(try spec("كتب", .i, .madi, .majhul), slot: .p3fs) == "she was written")
        #expect(MeaningService.verbMeaning(try spec("علم", .ii, .mudari, .malum, .raf), slot: .p3fs)
                == "she teaches / will teach")
        #expect(MeaningService.verbMeaning(try spec("علم", .ii, .mudari, .malum, .raf), slot: .p3mp)
                == "they (m, 3+) teach / will teach")
        #expect(MeaningService.verbMeaning(try spec("علم", .ii, .madi, .majhul), slot: .p1s) == "I was taught")
        #expect(MeaningService.verbMeaning(try spec("كتب", .i, .amr, .malum), slot: .p2fs) == "write! (you (f))")
        #expect(MeaningService.verbMeaning(try spec("سلم", .i, .madi, .malum), slot: .p3mp) == "they (m, 3+) were safe")
        #expect(MeaningService.verbMeaning(try spec("سلم", .i, .mudari, .malum, .raf), slot: .p3ms)
                == "he is safe / will be safe")
        #expect(MeaningService.verbMeaning(try spec("قول", .i, .madi, .majhul), slot: .p3ms) == "he was said")
    }

    @Test func derivedNounReadings() throws {
        #expect(MeaningService.derivedNounMeaning(try root("علم"), form: .ii, type: .ismFail) == "one who teaches")
        #expect(MeaningService.derivedNounMeaning(try root("كتب"), form: .i, type: .ismMaful) == "that which is written")
        #expect(MeaningService.derivedNounMeaning(try root("كتب"), form: .i, type: .masdar) == "writing (the act itself)")
    }

    // MARK: smoke.mjs, "Iʿrāb-aware meanings"

    @Test func eachIrabStateReadsThroughItsParticle() throws {
        #expect(try nasara(.raf) == "he helps / will help", "marfūʿ keeps the plain present/future reading")
        #expect(try nasara(.nasb) == "he will not help", "manṣūb is read through لَنْ — negated future")
        #expect(try nasara(.jazm) == "he did not help", "majzūm is read through لَمْ — negated PAST, not present")
        #expect(Set([try nasara(.raf), try nasara(.nasb), try nasara(.jazm), try nasara(nil)]).count == 4,
                "all three iʿrāb states and the māḍī are distinct in English")
    }

    @Test func theParticleReadingsCarryVoiceAndPronoun() throws {
        #expect(try nasara(.nasb, .p3ms, .majhul) == "he will not be helped", "naṣb majhūl negates the future passive")
        #expect(try nasara(.jazm, .p3ms, .majhul) == "he was not helped", "jazm majhūl negates the past passive")
        #expect(try nasara(.jazm, .p3mp) == "they (m, 3+) did not help", "the particle reading carries the pronoun")
    }

    @Test func statesNegateThroughTheParticleToo() throws {
        #expect(MeaningService.verbMeaning(try spec("سلم", .i, .mudari, .malum, .nasb), slot: .p3ms)
                == "he will not be safe", "stative verbs negate through the particle too")
    }

    @Test func theParticleRegistry() {
        #expect(!MeaningService.particles(forcing: .nasb).isEmpty
                && MeaningService.particles(forcing: .nasb).allSatisfy { $0.mood == .nasb },
                "particlesFor returns only particles that force that mood")
        #expect(MeaningService.particle(forcing: .nasb)?.arabic == "لَنْ"
                && MeaningService.particle(forcing: .jazm)?.arabic == "لَمْ",
                "the canonical particles are لَنْ for naṣb and لَمْ for jazm")
        #expect(MeaningService.particle(forcing: .raf) == nil, "the marfūʿ is ungoverned — no particle")
    }

    @Test func verbPhraseVoicesTheSameParticle() throws {
        #expect(try phrase(.mudari, .nasb, .p3ms) == "لَنْ يَنْصُرَ", "verbPhrase voices a manṣūb muḍāriʿ through لَنْ")
        #expect(try phrase(.mudari, .jazm, .p3ms) == "لَمْ يَنْصُرْ", "verbPhrase voices a majzūm muḍāriʿ through لَمْ")
        #expect(try phrase(.mudari, .raf, .p3ms) == "يَنْصُرُ",
                "a marfūʿ muḍāriʿ is ungoverned, so verbPhrase leaves it bare")
        #expect(try phrase(.madi, nil, .p3ms) == "نَصَرَ", "the māḍī has no iʿrāb, so verbPhrase leaves it bare")
        #expect(try phrase(.mudari, .nasb, .p3ms, preferring: .lam) == "لَنْ يَنْصُرَ",
                "a particle that governs another mood falls back to the canonical one")
        #expect(try nasara(.jazm, preferring: .lam) == "he did not help"
                && phrase(.mudari, .jazm, .p3ms, preferring: .lam) == "لَمْ يَنْصُرْ",
                "the English and the Arabic name the same particle")
    }

    @Test func everyParticleDeclaresItsArabicMoodAndEnglish() {
        #expect(GoverningParticle.allCases.allSatisfy { !$0.arabic.isEmpty && $0.mood != .raf && !$0.effect.isEmpty },
                "every registered particle declares an id, an Arabic form, its mood and a renderer")
    }

    @Test func aNamedParticleIsUsedOnlyForItsOwnMood() throws {
        #expect(try nasara(.nasb, preferring: .lan) == "he will not help", "a named particle renders that particle")
        #expect(try nasara(.nasb, preferring: .lam) == "he will not help",
                "a particle whose mood does not match is ignored, not misapplied")
    }

    // MARK: Beyond smoke.mjs

    /// A mood's usual particle is the first one registered for it. Each mood has
    /// one particle today, so this starts to bite when a second one joins.
    @Test func theUsualParticleIsTheFirstRegistered() {
        for mood in Mood.allCases {
            #expect(MeaningService.particle(forcing: mood) == GoverningParticle.allCases.first { $0.mood == mood },
                    "\(mood)")
        }
    }

    /// The particle's effect, as the meaning question's feedback says it after the particle.
    @Test func whatEachParticleDoes() {
        #expect(GoverningParticle.lan.effect == "negates the future")
        #expect(GoverningParticle.lam.effect == "negates the past, despite the jussive form")
    }

    /// A stative reads the same in both voices: مسس III, "to be in contact with".
    @Test func aStativeReadsTheSameInBothVoices() throws {
        #expect(MeaningService.verbMeaning(try spec("مسس", .iii, .madi, .malum), slot: .p3ms) == "he was in contact with")
        #expect(MeaningService.verbMeaning(try spec("مسس", .iii, .madi, .majhul), slot: .p3ms) == "he was in contact with")
    }

    /// A present passive is "being" done, then "will be" done (the dump's own reading).
    @Test func aPresentPassiveReadsBeing() throws {
        let chart = try spec("كتب", .i, .mudari, .majhul, .raf)
        #expect(MeaningService.verbMeaning(chart, slot: .p3ms) == "he is being written / will be written")
        #expect(MeaningService.verbMeaning(chart, slot: .p1s) == "I am being written / will be written")
    }

    /// A command reads its first sense only: "massacre! (you (m))", not the whole gloss.
    @Test func anActionReadsItsFirstSense() throws {
        #expect(MeaningService.verbMeaning(try spec("قتل", .ii, .mudari, .malum, .raf), slot: .p3ms)
                == "he massacres / will massacre")
        #expect(MeaningService.verbMeaning(try spec("قتل", .ii, .amr, .malum), slot: .p2ms) == "massacre! (you (m))")
    }

    /// Each part of a stative's "to be … / to be …" loses its "to be".
    @Test func aStativeWithTwoSensesReadsBoth() throws {
        #expect(MeaningService.verbMeaning(try spec("خلو", .i, .madi, .malum), slot: .p3ms) == "he was empty / free of")
    }

    @Test func aStativeHasNoIsmMafulReading() throws {
        let salima = try root("سلم")
        #expect(MeaningService.derivedNounMeaning(salima, form: .i, type: .ismFail) == "one who is safe")
        #expect(MeaningService.derivedNounMeaning(salima, form: .i, type: .ismMaful) == nil)
        #expect(MeaningService.derivedNounMeaning(salima, form: .i, type: .masdar) == "being safe (the quality itself)")
    }

    /// A form the root isn't used in has no reading: نصر has no Form IX.
    @Test func aFormTheRootLacksHasNoReading() throws {
        let nasara = try root("نصر")
        #expect(nasara.forms[.ix] == nil)
        let chart = ConjugationSpec(root: nasara, form: .ix, shape: .madiMalum)
        #expect(MeaningService.verbMeaning(chart, slot: .p3ms) == nil)
        #expect(MeaningService.derivedNounMeaning(nasara, form: .ix, type: .ismFail) == nil)
    }
}
