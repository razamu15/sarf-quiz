// What one picked chip makes of a word in a chart cell: that cell with one thing changed, from the conjugation service.

import SarfCore

extension PickedWord {
    /// What picking `key` makes of `cardWord`: the word of `cardWord`'s cell with only
    /// what `key` names changed, or why there is none.
    ///
    ///     يُكْتَبُ, voice(maʿrūf) picked       →   يَكْتُبُ beside يُكْتَبُ
    ///     يَكْتُبُونَ, irabState(nasb) picked   →   يَكْتُبُوا beside يَكْتُبُونَ, after لَنْ
    ///     يَكْتُبُ, irabState(mabni) picked     →   no word, presentIsMurab
    ///
    /// `cardWord` is `root` conjugated at `form`, `shape` and `slot`, and `key` is not one
    /// of its own facts.
    ///
    /// Used by: Answer.wrongPickWords(in:root:conjugation:), for a missed parse row;
    /// IntroductionExample.pickedWordPair(root:conjugation:), for the welcome screen's example.
    static func picking(_ key: OptionKey, inPlaceOf cardWord: String, form: VerbForm, shape: ChartShape,
                        slot: PronounSlot, root: Root, conjugation: ConjugationService) -> PickedWord {
        switch cellPicked(key, from: shape, slot) {
        case .noCell(let reason):
            return .noWord(reason)
        case .form(let pickedForm) where root.forms[pickedForm] == nil:
            return asIfInUnlistedForm(pickedForm, inPlaceOf: cardWord, shape: shape, slot: slot, root: root,
                                      conjugation: conjugation)
        case .form(let pickedForm):
            return word(inPlaceOf: cardWord, form: pickedForm, shape: shape, slot: slot, after: nil, root: root,
                        conjugation: conjugation)
        case .cell(let pickedShape, let pickedSlot, let particle):
            return word(inPlaceOf: cardWord, form: form, shape: pickedShape, slot: pickedSlot, after: particle,
                        root: root, conjugation: conjugation)
        }
    }

    /// The word of a whole cell, in a form the verb is listed in or not.
    ///
    ///     Form III, present majhūl marfūʿ, she, for تَنْصُرُ   →   تُنَاصَرُ beside تَنْصُرُ
    ///
    /// Used by: Answer.wholeAnswerWords(root:conjugation:), for every pick together.
    static func inCell(_ cell: ChartCell, form: VerbForm, after particle: GoverningParticle?,
                       inPlaceOf cardWord: String, root: Root, conjugation: ConjugationService) -> PickedWord {
        guard root.forms[form] != nil else {
            return asIfInUnlistedForm(form, inPlaceOf: cardWord, shape: cell.shape, slot: cell.slot, root: root,
                                      conjugation: conjugation)
        }
        return word(inPlaceOf: cardWord, form: form, shape: cell.shape, slot: cell.slot, after: particle, root: root,
                    conjugation: conjugation)
    }

    /// The word of a cell in a form the verb is listed in.
    ///
    /// Used by: picking(_:inPlaceOf:form:shape:slot:root:conjugation:); inCell(_:form:after:inPlaceOf:root:conjugation:).
    private static func word(inPlaceOf cardWord: String, form: VerbForm, shape: ChartShape, slot: PronounSlot,
                             after particle: GoverningParticle?, root: Root,
                             conjugation: ConjugationService) -> PickedWord {
        if shape.voice == .majhul && !conjugation.hasPassive(root, form: form) {
            return .noWord(.noMajhulInForm(form))
        }
        guard let word = conjugation.conjugate(ConjugationSpec(root: root, form: form, shape: shape), slot: slot) else {
            return .noWord(.notWrittenByTheEngine)
        }
        guard let pair = PickedWordPair(pickedWord: word, cardWord: cardWord) else { return .noWord(.speltTheSame) }
        return .word(pair, after: particle)
    }

    /// The word a form the verb isn't listed in would make of its root.
    ///
    /// Used by: picking(_:inPlaceOf:form:shape:slot:root:conjugation:), for the Form row;
    /// inCell(_:form:after:inPlaceOf:root:conjugation:).
    private static func asIfInUnlistedForm(_ form: VerbForm, inPlaceOf cardWord: String, shape: ChartShape,
                                           slot: PronounSlot, root: Root,
                                           conjugation: ConjugationService) -> PickedWord {
        guard let word = conjugation.conjugate(root, asIfInForm: form, shape: shape, slot: slot) else {
            return .noWord(.formNotListed(form))
        }
        guard let pair = PickedWordPair(pickedWord: word, cardWord: cardWord) else {
            return .noWord(.unlistedFormSpeltTheSame(form))
        }
        return .asIfInUnlistedForm(pair, form)
    }

    /// What one picked chip names.
    ///
    /// Used by: cellPicked(_:from:_:), which finds it.
    private enum CellPicked {
        /// The card's own cell in another form.
        case form(VerbForm)
        /// Another cell of the card's form, and the particle an iʿrāb state is read behind.
        case cell(ChartShape, PronounSlot, after: GoverningParticle?)
        /// No cell, or no one cell.
        case noCell(NoPickedWordReason)
    }

    /// The cell one picked chip names: the card's cell with that one thing changed.
    ///
    ///     present maʿrūf marfūʿ he, voice(majhul)     →   present majhūl marfūʿ he
    ///     past maʿrūf he, tense(mudari)               →   present maʿrūf marfūʿ he
    ///     past maʿrūf he, tense(amr)                  →   no cell, noCommandForPronoun(he)
    ///
    /// Used by: picking(_:inPlaceOf:form:shape:slot:root:conjugation:).
    private static func cellPicked(_ key: OptionKey, from shape: ChartShape, _ slot: PronounSlot) -> CellPicked {
        switch key {
        case .form(let form):
            return .form(form)

        case .tense(let tense):
            switch tense {
            // A past keeps the voice and has no mood: يَكْتُبُ, past picked, is كَتَبَ.
            case .madi:
                return .cell(chart(.madi, shape.voice, nil), slot, after: nil)
            // CHOICE: a past or a command has no mood to keep, so its present is the marfūʿ
            // one, as a verb is named: كَتَبَ يَكْتُبُ.
            case .mudari:
                return .cell(chart(.mudari, shape.voice, .raf), slot, after: nil)
            case .amr:
                guard Tense.amr.slots.contains(slot) else { return .noCell(.noCommandForPronoun(slot)) }
                guard shape.voice == .malum else { return .noCell(.commandHasNoMajhul) }
                return .cell(chart(.amr, .malum, nil), slot, after: nil)
            }

        case .irabState(let irabState):
            switch irabState {
            case .raf:   return moodPicked(.raf, from: shape, slot)
            case .nasb:  return moodPicked(.nasb, from: shape, slot)
            case .jazm:  return moodPicked(.jazm, from: shape, slot)
            case .mabni:
                precondition(shape.tense == .mudari && slot.mudariEndingClass != .mabni,
                             "mabnī is right for the \(shape.tense) \(slot), not a wrong pick")
                return .noCell(.presentIsMurab)
            }

        case .voice(let voice):
            if shape.tense == .amr && voice == .majhul { return .noCell(.commandHasNoMajhul) }
            return .cell(chart(shape.tense, voice, shape.mood), slot, after: nil)

        case .pronounSlot(let picked):
            guard shape.tense.slots.contains(picked) else { return .noCell(.noCommandForPronoun(picked)) }
            return .cell(shape, picked, after: nil)

        case .grammaticalGender(let gender):
            let slots = shape.tense.slots.filter {
                $0.person == slot.person && $0.number == slot.number && $0.gender.grammaticalGenders.contains(gender)
            }
            return oneCell(of: slots, in: shape)

        case .grammaticalPerson(let person):
            if shape.tense == .amr && person != .second { return .noCell(.noCommandForPerson(person)) }
            if person == .first && slot.number == .dual { return .noCell(.noFirstPersonDual) }
            // أَنَا is either gender, so يَكْتُبُ with 1st picked is أَكْتُبُ.
            let genders = Set(slot.gender.grammaticalGenders)
            let slots = shape.tense.slots.filter {
                $0.person == person && $0.number == slot.number && !genders.isDisjoint(with: $0.gender.grammaticalGenders)
            }
            return oneCell(of: slots, in: shape)

        case .grammaticalNumber(let number):
            if slot.person == .first && number == .dual { return .noCell(.noFirstPersonDual) }
            let genders = Set(slot.gender.grammaticalGenders)
            let slots = shape.tense.slots.filter {
                $0.number.grammaticalNumbers.contains(number) && $0.person == slot.person
                    && !genders.isDisjoint(with: $0.gender.grammaticalGenders)
            }
            return oneCell(of: slots, in: shape)

        case .derivedNounType, .word:
            preconditionFailure("a parse row's chip is a form, tense, iʿrāb state, voice or doer, not \(key)")
        }
    }

    /// The cell of an iʿrāb state picked: the same present in that mood, behind the
    /// particle that forces it. None where the word has no iʿrāb or never shows it.
    ///
    ///     يَكْتُبُ, majzūm    →   لَمْ يَكْتُبْ
    ///     يَكْتُبْنَ, majzūm   →   no cell, sameWordInEveryMood(هُنَّ)
    ///
    /// Used by: cellPicked(_:from:_:), for the Iʿrāb row.
    private static func moodPicked(_ mood: Mood, from shape: ChartShape, _ slot: PronounSlot) -> CellPicked {
        switch shape.tense {
        case .madi: return .noCell(.pastHasNoIrab)
        case .amr:  return .noCell(.commandHasNoIrab)
        case .mudari:
            if slot.mudariEndingClass == .mabni { return .noCell(.sameWordInEveryMood(slot)) }
            return .cell(chart(.mudari, shape.voice, mood), slot, after: MeaningService.particle(forcing: mood))
        }
    }

    /// The cell of the one pronoun a gender, person or number leaves, or why there is no
    /// one cell: أَنَا with 3rd picked is هُوَ or هِيَ.
    ///
    /// Used by: cellPicked(_:from:_:), for the Gender, Person and Number rows.
    private static func oneCell(of slots: [PronounSlot], in shape: ChartShape) -> CellPicked {
        guard let slot = slots.first else {
            preconditionFailure("every gender, person and number but a first person dual has a pronoun in the \(shape.tense)")
        }
        return slots.count == 1 ? .cell(shape, slot, after: nil) : .noCell(.severalPronouns(slots))
    }

    /// One of the nine charts, for a tense, voice and mood known to go together.
    ///
    /// Used by: cellPicked(_:from:_:) and moodPicked(_:from:_:).
    private static func chart(_ tense: Tense, _ voice: Voice, _ mood: Mood?) -> ChartShape {
        guard let shape = ChartShape(tense: tense, voice: voice, mood: mood) else {
            preconditionFailure("\(tense), \(voice) and \(String(describing: mood)) make no chart")
        }
        return shape
    }
}
