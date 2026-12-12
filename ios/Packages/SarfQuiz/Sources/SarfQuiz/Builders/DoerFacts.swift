// What the answer sheet says about the word's pronoun: the pronoun drawn, then the parts of every pronoun the word is.

import SarfCore

/// The facts about a word's pronoun, in the order the sheet reads them: the pronoun
/// that was drawn, then one run for each pronoun the word is, in the order given. A
/// run is the pronoun's gender when it has one of its own, its number, then its
/// person, which ends the run.
///
///     تَنْصُرُ, drawn as هِيَ, also أَنْتَ   she · feminine, singular, 3rd · masculine, singular, 2nd
///     يُقَدِّمَانِ, drawn as هُمَا (m)        they two (m) · masculine, dual, 3rd
///     أَنْصُرُ, drawn as أَنَا               I · singular, 1st
///
/// Used by: the parse builder, with every pronoun of the word's chart spelt like it;
/// the from-meaning builder, with the drawn pronoun alone, as its meaning names one.
func doerFacts(drawn: PronounSlot, everyPronounOfTheWord slots: [PronounSlot]) -> [FeedbackFact] {
    precondition(slots.contains(drawn), "the word's pronouns include the one it was drawn as")
    var facts = [FeedbackFact(doer: drawn)]
    for slot in slots {
        switch slot.gender {
        case .masculine: facts.append(FeedbackFact(doerGender: .masculine))
        case .feminine:  facts.append(FeedbackFact(doerGender: .feminine))
        // أَنَا and نَحْنُ are said by both, so no gender is named.
        case .common:    break
        }
        switch slot.number {
        case .singular: facts.append(FeedbackFact(doerNumber: .singular))
        case .dual:     facts.append(FeedbackFact(doerNumber: .dual))
        case .plural:   facts.append(FeedbackFact(doerNumber: .plural))
        }
        facts.append(FeedbackFact(doerPerson: slot.person))
    }
    return facts
}
