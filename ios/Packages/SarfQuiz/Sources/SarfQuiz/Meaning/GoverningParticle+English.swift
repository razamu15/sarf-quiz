// What each governing particle does to a verb's English: لَنْ negates the future, لَمْ the past.

import SarfCore

extension GoverningParticle {
    /// What the particle does to the meaning, as the feedback says it after the
    /// particle.
    ///
    ///     lan   لَنْ negates the future
    ///
    /// Used by: the meaning question's feedback.
    var effect: String {
        switch self {
        case .lan: return "negates the future"
        case .lam: return "negates the past, despite the jussive form"
        }
    }

    /// The reading of a muḍāriʿ this particle governs.
    ///
    ///     lan   he will not help · he will not be helped · he will not be safe
    ///     lam   he did not help · he was not helped · he was not safe
    ///
    /// Used by: MeaningService.verbMeaning.
    func reading(subject: String, slot: PronounSlot, verb: EnglishVerb, voice: Voice) -> String {
        switch self {
        case .lan:
            switch (verb, voice) {
            case (.stative(let quality), _):    return "\(subject) will not be \(quality)"
            case (.action(let action), .majhul): return "\(subject) will not be \(action.pastParticiple)"
            case (.action(let action), .malum):  return "\(subject) will not \(action.base)"
            }
        case .lam:
            switch (verb, voice) {
            case (.stative(let quality), _):    return "\(subject) \(slot.pastOfBe) not \(quality)"
            case (.action(let action), .majhul): return "\(subject) \(slot.pastOfBe) not \(action.pastParticiple)"
            case (.action(let action), .malum):  return "\(subject) did not \(action.base)"
            }
        }
    }
}
