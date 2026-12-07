// The word a missed parse row's one wrong pick would have made: the card's cell with that row changed, from the conjugation service.

import SarfCore

extension Answer {
    /// The word one missed row's pick would have made, beside the card's word: the
    /// card's cell with only this row changed to the chip picked, every other row as
    /// the card's word has it. Nil when there is no one honest word to show.
    ///
    ///     يُكْتَبُ, Voice, maʿrūf picked        →   يَكْتُبُ beside يُكْتَبُ
    ///     يَكْتُبُ, Iʿrāb, manṣūb picked        →   يَكْتُبَ beside يَكْتُبُ
    ///     يَكْتُبُ, Iʿrāb, mabnī picked         →   nil, mabnī has no chart
    ///
    /// Nil too when the row was right, when its picks hold more or fewer than one
    /// wrong chip, when the changed cell has no chart or no word, and when the word
    /// is spelt like the card's.
    ///
    /// `root` is the card's root, looked up by its key.
    ///
    /// Used by: the Quiz screen's Why? card, for each missed row.
    public func pickedWordPair(in axis: ParseAxis, root: Root, conjugation: ConjugationService) -> PickedWordPair? {
        precondition(root.key == question.wordSpec.rootKey,
                     "the root \(root.key) is not the card's, \(question.wordSpec.rootKey)")
        guard case .parse(let rows) = question.response, case .parse(let judgements) = given else {
            preconditionFailure("only a parse card's rows have a pick to change, not a \(question.category) question's")
        }
        guard let row = rows.first(where: { $0.axis == axis }),
              let judgement = judgements.first(where: { $0.axis == axis })
        else { preconditionFailure("the card asks no \(axis) row") }
        if judgement.isCorrect { return nil }
        // Two wrong chips make two words; none means a right chip was left out.
        let wrongPicks = judgement.picked.filter { !row.correctKeys.contains($0) }
        guard wrongPicks.count == 1, let wrongPick = wrongPicks.first else { return nil }
        guard case .chartCell(let shape, let slot) = question.wordSpec.position else {
            preconditionFailure("a parse card's word sits in a chart cell")
        }
        guard let cell = Self.cellPicked(wrongPick, from: shape, slot) else { return nil }
        let spec = ConjugationSpec(root: root, form: cell.form ?? question.wordSpec.form, shape: cell.shape)
        guard let word = conjugation.conjugate(spec, slot: cell.slot) else { return nil }
        return PickedWordPair(pickedWord: word, cardWord: question.feedback.word)
    }

    /// The cell one picked chip names: the card's cell with that one thing changed.
    /// `form` is nil when the form stays the card's. Nil when there is no such cell,
    /// or no one cell.
    ///
    ///     present maʿrūf marfūʿ he, voice(majhul)        →   present majhūl marfūʿ he
    ///     past maʿrūf he, tense(mudari)                  →   nil, a present needs a mood the past has not
    ///
    /// Used by: pickedWordPair(in:root:conjugation:).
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
