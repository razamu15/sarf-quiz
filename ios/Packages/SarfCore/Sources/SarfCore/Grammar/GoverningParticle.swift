// The particles that govern a muḍāriʿ, and the mood each one forces on it.

// CHOICE: this table (the particle and the mood it forces) is grammar, so it is
// SarfCore's; what the particle does to the English is wording, so that and
// MeaningService are SarfQuiz's. SarfCore has no display strings.
// CHOICE: the cases have no raw value, because the id is never saved.
/// A particle that comes before a muḍāriʿ and fixes its mood.
///
///     lan   لَنْ   nasb   لَنْ يَنْصُرَ
///     lam   لَمْ   jazm   لَمْ يَنْصُرْ
///
/// The cases are in registry order: the first one that forces a mood is that
/// mood's usual particle. A new particle (أَنْ، كَيْ، لَمَّا) is one more case
/// here, and its English in SarfQuiz.
///
/// Used by: SarfQuiz's MeaningService (which particle voices a manṣūb or majzūm
/// verb, in English and in Arabic), the meaning question's options.
public enum GoverningParticle: CaseIterable, Sendable {
    case lan, lam

    /// The particle as it is written before the verb.
    ///
    /// Used by: MeaningService.verbPhrase (the particle before the word), the
    /// meaning question's options, the Why? card's words on the Iʿrāb row.
    public var arabic: String {
        switch self {
        case .lan: return "لَنْ"
        case .lam: return "لَمْ"
        }
    }

    /// The mood the particle puts the muḍāriʿ in.
    ///
    /// Used by: MeaningService.particles(forcing:) (the particles for a mood),
    /// MeaningService.governingParticle (a preferred particle must force the
    /// word's own mood).
    public var mood: Mood {
        switch self {
        case .lan: return .nasb
        case .lam: return .jazm
        }
    }
}
