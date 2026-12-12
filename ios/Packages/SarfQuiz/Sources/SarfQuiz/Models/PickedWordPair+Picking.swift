// The word one picked chip would have made in place of a word in a chart cell: that cell with one thing changed, from the conjugation service.

import SarfCore

extension PickedWordPair {
    /// The word picking `key` would have made, beside `cardWord`: `cardWord`'s cell
    /// with only what `key` names changed, every other fact as `cardWord` has it. Nil
    /// when the changed cell has no chart or no word, when `key` names no one cell, and
    /// when the word is spelt like `cardWord`.
    ///
    ///     يُكْتَبُ, voice(maʿrūf) picked       →   يَكْتُبُ beside يُكْتَبُ
    ///     يَكْتُبُونَ, irabState(nasb) picked   →   يَكْتُبُوا beside يَكْتُبُونَ
    ///     يَكْتُبُ, irabState(mabni) picked     →   nil, mabnī has no chart
    ///
    /// `cardWord` is `root` conjugated at `form`, `shape` and `slot`.
    ///
    /// Used by: Answer.pickedWordPair(in:root:conjugation:), for a missed parse row;
    /// IntroductionExample.pickedWordPair(root:conjugation:), for the welcome screen's example.
    init?(picking key: OptionKey, inPlaceOf cardWord: String, form: VerbForm, shape: ChartShape,
          slot: PronounSlot, root: Root, conjugation: ConjugationService) {
        guard let cell = Self.cellPicked(key, from: shape, slot) else { return nil }
        let spec = ConjugationSpec(root: root, form: cell.form ?? form, shape: cell.shape)
        guard let word = conjugation.conjugate(spec, slot: cell.slot) else { return nil }
        self.init(pickedWord: word, cardWord: cardWord)
    }

    /// The cell one picked chip names: the card's cell with that one thing changed.
    /// `form` is nil when the form stays the card's. Nil when there is no such cell,
    /// or no one cell.
    ///
    ///     present maʿrūf marfūʿ he, voice(majhul)        →   present majhūl marfūʿ he
    ///     past maʿrūf he, tense(mudari)                  →   nil, a present needs a mood the past has not
    ///
    /// Used by: init(picking:inPlaceOf:form:shape:slot:root:conjugation:).
    private static func cellPicked(_ key: OptionKey, from shape: ChartShape, _ slot: PronounSlot)
        -> (form: VerbForm?, shape: ChartShape, slot: PronounSlot)? {
        switch key {
        case .form(let form):
            return (form, shape, slot)

        case .tense(let tense):
            switch tense {
            // A past keeps the voice and has no mood: يَكْتُبُ, past picked, is كَتَبَ.
            case .madi:
                return ChartShape(tense: .madi, voice: shape.voice, mood: nil).map { (nil, $0, slot) }
            // FUTURE FIX, which present: a past or a command has no mood, so a present picked
            // for one has three words, marfūʿ, manṣūb and majzūm, and none is shown.
            case .mudari:
                return nil
            // A command has no majhūl, and only "you": nil for يُكْتَبُ and for يَكْتُبُ.
            case .amr:
                return ChartShape(tense: .amr, voice: shape.voice, mood: nil).map { (nil, $0, slot) }
            }

        case .irabState(let irabState):
            let mood: Mood
            switch irabState {
            case .raf:   mood = .raf
            case .nasb:  mood = .nasb
            case .jazm:  mood = .jazm
            // Mabnī is no chart's mood.
            case .mabni: return nil
            }
            // A past or a command takes no mood: the past's chart has no marfūʿ.
            return ChartShape(tense: shape.tense, voice: shape.voice, mood: mood).map { (nil, $0, slot) }

        case .voice(let voice):
            // The command has no majhūl chart.
            return ChartShape(tense: shape.tense, voice: voice, mood: shape.mood).map { (nil, $0, slot) }

        case .pronounSlot(let picked):
            return (nil, shape, picked)

        case .grammaticalGender(let gender):
            let slots = shape.tense.slots.filter {
                $0.person == slot.person && $0.number == slot.number && $0.gender.grammaticalGenders.contains(gender)
            }
            return oneSlot(of: slots).map { (nil, shape, $0) }

        case .grammaticalPerson(let person):
            // أَنَا is either gender, so يَكْتُبُ with 1st picked is أَكْتُبُ.
            let genders = Set(slot.gender.grammaticalGenders)
            let slots = shape.tense.slots.filter {
                $0.person == person && $0.number == slot.number && !genders.isDisjoint(with: $0.gender.grammaticalGenders)
            }
            return oneSlot(of: slots).map { (nil, shape, $0) }

        case .grammaticalNumber(let number):
            let genders = Set(slot.gender.grammaticalGenders)
            let slots = shape.tense.slots.filter {
                $0.number.grammaticalNumbers.contains(number) && $0.person == slot.person
                    && !genders.isDisjoint(with: $0.gender.grammaticalGenders)
            }
            return oneSlot(of: slots).map { (nil, shape, $0) }

        case .derivedNounType, .word:
            preconditionFailure("a parse row's chip is a form, tense, iʿrāb state, voice or doer, not \(key)")
        }
    }

    /// The one slot left, or nil when none or several are: أَنَا with 3rd picked is
    /// هُوَ or هِيَ, so neither is shown.
    ///
    /// Used by: cellPicked(_:from:_:), for the Gender, Person and Number rows.
    private static func oneSlot(of slots: [PronounSlot]) -> PronounSlot? {
        slots.count == 1 ? slots.first : nil
    }
}
