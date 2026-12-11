// What the answer sheet says about the word's pronoun: the pronoun, then its gender, number and person.

import SarfCore

/// The facts about a word's pronoun, in the order the sheet reads them: the pronoun,
/// its gender when it has one of its own, its number, its person.
///
///     هِيَ      she · feminine · singular · 3rd
///     هُمَا (m)  they two (m) · masculine · dual · 3rd
///     أَنَا      I · singular · 1st
///
/// Used by: the parse and from-meaning builders.
func doerFacts(of slot: PronounSlot) -> [FeedbackFact] {
    var facts = [FeedbackFact(doer: slot)]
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
    return facts
}
