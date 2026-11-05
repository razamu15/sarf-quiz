// The particles that govern a muḍāriʿ, and the mood each one forces on it.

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
    public var arabic: String {
        switch self {
        case .lan: return "لَنْ"
        case .lam: return "لَمْ"
        }
    }

    /// The mood the particle puts the muḍāriʿ in.
    public var mood: Mood {
        switch self {
        case .lan: return .nasb
        case .lam: return .jazm
        }
    }
}
