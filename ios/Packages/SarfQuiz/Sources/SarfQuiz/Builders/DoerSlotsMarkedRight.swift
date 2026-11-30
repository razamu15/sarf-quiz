// The pronoun slots a parse card's rows mark right together: the doer row's, or those whose gender, person and number all are.

import SarfCore

/// Every pronoun slot a parse card's rows mark right together: the doer row's
/// right chips, or each slot whose gender, person and number the card's rows
/// all mark right. A row the card doesn't ask keeps the drawn slot's own value,
/// so a card that asks nothing of the doer names the drawn slot alone.
///
///     تَنْصُرُ, doer she ✓ you (m) ✓                                    →   she, you (m)
///     تَنْصُرُ, gender m ✓ f ✓ · person 2nd ✓ 3rd ✓ · number singular ✓   →   he, she, you (m), you (f)
///     تَنْصُرُ, drawn as she, no doer row                               →   she
///
/// Gender, Person and Number don't say which gender goes with which person, so
/// they name more slots than the doer row would. Only the ones spelt like the
/// word are its readings.
///
/// Used by: the parse card's readings (which cells to read); the app's Full
/// table (the cells it outlines, among those spelt like the word).
public func doerSlotsMarkedRight(by rows: [AxisRow], drawnSlot: PronounSlot) -> Set<PronounSlot> {
    var genders = Set(drawnSlot.gender.grammaticalGenders)
    var persons: Set<GrammaticalPerson> = [drawnSlot.person]
    var numbers = Set(drawnSlot.number.grammaticalNumbers)
    for row in rows {
        switch row.axis {
        case .form, .tense, .mood, .voice:
            continue
        // A card asks the doer one way, so the doer row's slots are the whole answer.
        case .doer:
            return Set(row.correctKeys.map { key in
                guard case .pronounSlot(let slot) = key else { preconditionFailure("the doer row has a \(key) chip") }
                return slot
            })
        case .gender:
            genders = Set(row.correctKeys.map { key in
                guard case .grammaticalGender(let gender) = key else {
                    preconditionFailure("the gender row has a \(key) chip")
                }
                return gender
            })
        case .person:
            persons = Set(row.correctKeys.map { key in
                guard case .grammaticalPerson(let person) = key else {
                    preconditionFailure("the person row has a \(key) chip")
                }
                return person
            })
        case .number:
            numbers = Set(row.correctKeys.map { key in
                guard case .grammaticalNumber(let number) = key else {
                    preconditionFailure("the number row has a \(key) chip")
                }
                return number
            })
        }
    }
    // A slot said in two genders needs both marked: أَنَا, not هُوَ, needs feminine too.
    return Set(PronounSlot.allCases.filter { slot in
        Set(slot.gender.grammaticalGenders).isSubset(of: genders)
            && persons.contains(slot.person)
            && Set(slot.number.grammaticalNumbers).isSubset(of: numbers)
    })
}
