// The old one-paragraph wording of a question's feedback, rebuilt from its facts, so the dumped cards can still be compared.

@testable import SarfQuiz

extension Feedback {
    /// The paragraph the answer sheet used to say, put back together from the word, the
    /// citation, the facts and the notes. The dumped cards hold that paragraph; matching
    /// it shows no builder dropped a piece of information.
    ///
    ///     parse   تَنْصُرُ — Form I · فِعْل مُضَارِع · مَعْرُوف · مَرْفُوع · هِيَ, from نَصَرَ يَنْصُرُ. It follows …
    ///
    /// Used by: the parse, from-meaning, write-the-word and derived-noun parity tests.
    func sentence(for category: QuestionCategory) -> String {
        switch category {
        case .parse:
            // The root and the pronoun's parts were added after the cards were dumped.
            let parse = facts.filter { ![.bab, .root, .doerGender, .doerNumber, .doerPerson].contains($0.kind) }.map { fact -> String in
                switch fact.kind {
                case .form:  return fact.english ?? ""
                case .tense: return "فِعْل \(fact.arabic ?? "")"
                default:     return fact.arabic ?? ""
                }
            }
            var sentence = "\(word) — \(parse.joined(separator: " · ")), from \(citation)."
            if let bab = facts.first(where: { $0.kind == .bab }) {
                sentence += " It follows \(bab.arabic ?? "") — \(bab.english ?? "")."
            }
            return ([sentence] + notes).joined(separator: " ")
        case .fromMeaning:
            let meaning = readings.first ?? ""
            let doer = facts.first { $0.kind == .doer }
            let named = facts.filter { [.tense, .voice, .irabState].contains($0.kind) }.map { $0.arabic ?? "" }
            var sentence = "\(word) — \"\(meaning)\": فِعْل \(named.joined(separator: " ")), "
                + "\(doer?.arabic ?? "") (\(doer?.english ?? ""))"
            for note in notes {
                sentence += ", as in " + note.dropFirst("As in ".count).dropLast()
            }
            return sentence + ". From \(citation)."
        case .produce:
            let gloss = facts.first { $0.kind == .meaning }?.english ?? ""
            return "\(word) — \(citation), \"\(gloss)\"."
        case .derivedPick, .derivedKind:
            let types = facts.filter { $0.kind == .derivedNounType }.map { $0.arabic ?? "" }
            return "\(word) is the \(types.joined(separator: " and the ")) of \(citation)."
        case .derivedForm:
            let form = facts.first { $0.kind == .form }
            return "\(word) is on the pattern of \(form?.arabic ?? "") — \(citation)."
        }
    }
}
