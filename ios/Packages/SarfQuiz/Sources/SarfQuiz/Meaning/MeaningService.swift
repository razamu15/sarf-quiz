// The English reading of a word, and the particle that makes a manṣūb or majzūm muḍāriʿ sayable in English.

import SarfCore

// CHOICE: the readings live here in SarfQuiz, apart from the particle table in
// SarfCore, because they are display strings.
// CHOICE: a caseless enum of static functions, because it holds no state.
/// The English for a conjugated word or a derived noun, and the Arabic phrase
/// that says the same when a particle governs the verb.
///
///     كتب I, past active, 3ms              he wrote
///     نصر I, present active manṣūb, 3ms    he will not help      لَنْ يَنْصُرَ
///     علم II, ism fāʿil                    one who teaches
///
/// A bare muḍāriʿ reads the same in all three moods: يَنْصُرُ, يَنْصُرَ and يَنْصُرْ
/// are all "he helps". The particle before it is what tells them apart in
/// English, so a governed muḍāriʿ is read through it.
///
/// Used by: the quiz builders (the meaning prompt and its options, every reading
/// on the answer sheet).
public enum MeaningService {
    // MARK: Governing particles

    // CHOICE: the lookups by mood live here, not on GoverningParticle, so the
    // SarfCore file stays a table.
    /// Every particle that forces this mood, in registry order. Empty for raf.
    ///
    /// Used by: particle(forcing:), a meaning question that wants another
    /// particle than the usual one.
    public static func particles(forcing mood: Mood) -> [GoverningParticle] {
        GoverningParticle.allCases.filter { $0.mood == mood }
    }

    /// The usual particle for a mood: the first one registered. Nil for raf,
    /// which no particle forces.
    ///
    ///     nasb   لَنْ      jazm   لَمْ
    ///
    /// Used by: governingParticle(for:preferring:), the meaning question's feedback; the words
    /// of a wrong pick on the parse card's Iʿrāb row (PickedWord, WrongPickWords), and of a
    /// right chip on any row (RightChipPlace).
    public static func particle(forcing mood: Mood) -> GoverningParticle? {
        particles(forcing: mood).first
    }

    /// The particle a word is read through, or nil when nothing governs it: a
    /// marfūʿ muḍāriʿ, the māḍī, the amr.
    ///
    /// The mood decides, and `preferred` only picks among the particles that
    /// force it. A preferred particle for another mood gives the usual one, never
    /// the bare reading, which would bring back the ambiguity the particle removes.
    ///
    /// One owner, so the English and the Arabic of a word always name the same
    /// particle.
    ///
    /// Used by: verbMeaning, verbPhrase, the meaning question's options.
    static func governingParticle(for spec: ConjugationSpec, preferring preferred: GoverningParticle?) -> GoverningParticle? {
        // CHOICE: the tense needs no test of its own, because a ChartShape gives
        // the past and the command no mood. The marfūʿ is ruled out by name,
        // though no particle forces it, so the rule reads here.
        guard let mood = spec.mood, mood != .raf else { return nil }
        if let preferred, preferred.mood == mood { return preferred }
        return particle(forcing: mood)
    }

    // MARK: Readings

    // CHOICE: `preferring` defaults to nil, the mood's usual particle, here and
    // in verbMeaning, so a caller names a particle only to pick another one.
    /// The Arabic as a meaning question shows it: the word behind its particle
    /// when one governs it, the bare word otherwise.
    ///
    ///     لَنْ تُكْسَرَ      لَمْ يَنْصُرْ      يَنْصُرُ
    ///
    /// Shown only where the English reading is what is matched: on an iʿrāb
    /// chip the particle would give the answer away.
    ///
    /// Used by: the meaning question (its feedback).
    public static func verbPhrase(_ spec: ConjugationSpec, word: String,
                                  preferring preferred: GoverningParticle? = nil) -> String {
        guard let particle = governingParticle(for: spec, preferring: preferred) else { return word }
        return "\(particle.arabic) \(word)"
    }

    // CHOICE: no reading is nil, never an empty string, here and in
    // derivedNounMeaning.
    /// The English for one cell of a chart.
    ///
    ///     he wrote · she was taught · they write / will write · write! (you (f))
    ///     he will not help (manṣūb) · he did not help (majzūm)
    ///
    /// `preferred` picks the particle for a manṣūb or majzūm muḍāriʿ; nil is the
    /// mood's usual one. Every other chart ignores it.
    ///
    /// Nil when the root isn't used in this form, or its meaning has no English
    /// parts.
    ///
    /// Used by: the quiz builders (the meaning prompt and its distractors, each
    /// answer sheet's readings); Answer.partlyFoundRow(in:root:conjugation:), for two
    /// voices written alike.
    public static func verbMeaning(_ spec: ConjugationSpec, slot: PronounSlot,
                                   preferring preferred: GoverningParticle? = nil) -> String? {
        guard let rootForm = spec.root.forms[spec.form], let verb = EnglishVerb(rootForm) else { return nil }
        let subject = slot.term.english

        if let particle = governingParticle(for: spec, preferring: preferred) {
            return particle.reading(subject: subject, slot: slot, verb: verb, voice: spec.voice)
        }

        switch verb {
        // A stative reads the same in both voices.
        case .stative(let quality):
            switch spec.tense {
            case .madi:   return "\(subject) \(slot.pastOfBe) \(quality)"
            case .mudari: return "\(subject) \(slot.presentOfBe) \(quality) / will be \(quality)"
            // FUTURE FIX, stative command: this reads "safe! (you (m))" where
            // English says "be safe!"; the dump has it too, so both change together.
            case .amr:    return "\(quality)! (\(subject))"
            }
        case .action(let action):
            switch (spec.tense, spec.voice) {
            case (.madi, .majhul):
                return "\(subject) \(slot.pastOfBe) \(action.pastParticiple)"
            case (.madi, .malum):
                return "\(subject) \(action.past)"
            case (.mudari, .majhul):
                return "\(subject) \(slot.presentOfBe) being \(action.pastParticiple) / will be \(action.pastParticiple)"
            case (.mudari, .malum):
                let present = slot.presentTakesS ? action.thirdPersonPresent : action.base
                return "\(subject) \(present) / will \(action.base)"
            case (.amr, _):
                return "\(action.base)! (\(subject))"
            }
        }
    }

    /// The English for a derived noun.
    ///
    ///     ismFail    one who teaches
    ///     ismMaful   that which is written
    ///     masdar     teaching (the act itself)
    ///     ismZarf    the place or time of writing
    ///     ismAla     key                              (its own English, from the lexicon)
    ///
    /// A stative reads its ism fāʿil as the one who has the quality and its
    /// maṣdar as the quality; it has no ism mafʿūl reading, since nothing is
    /// done to anything.
    ///
    /// Nil when the root isn't used in this form, its meaning has no English parts,
    /// or there is no sensible English.
    ///
    /// Used by: the derived-noun builders (the prompt's reading, each sheet's
    /// reading).
    public static func derivedNounMeaning(_ root: Root, form: VerbForm, type: DerivedNounType) -> String? {
        guard let rootForm = root.forms[form] else { return nil }
        // A tool's English is the tool's name, not built from the verb's.
        if type == .ismAla { return rootForm.toolNouns.first?.meaning }
        guard let verb = EnglishVerb(rootForm) else { return nil }
        switch verb {
        case .stative(let quality):
            switch type {
            case .ismFail:  return "one who is \(quality)"
            case .ismMaful: return nil
            case .masdar:   return "being \(quality) (the quality itself)"
            case .ismZarf:  return "the place or time of being \(quality)"
            case .ismAla:   return nil
            }
        case .action(let action):
            switch type {
            case .ismFail:  return "one who \(action.thirdPersonPresent)"
            case .ismMaful: return "that which is \(action.pastParticiple)"
            case .masdar:   return "\(action.gerund) (the act itself)"
            case .ismZarf:  return "the place or time of \(action.gerund)"
            case .ismAla:   return nil
            }
        }
    }
}
