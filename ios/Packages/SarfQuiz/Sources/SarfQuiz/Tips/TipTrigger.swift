// When a tip is shown: one test of a wrong verdict, held in the table as a value.

import SarfCore

// CHOICE: a trigger is a value the table holds, one case for each kind of
// test, not a closure, so every row can be read and compared.
/// What must be true of a wrong verdict for a tip to follow it. Each case is
/// one test, read off the verdict and the word the question drew.
///
///     missed(.tense(.mudari))                          the muḍāriʿ was right and was not picked
///     confused(.irabState(.nasb), .irabState(.jazm))   naṣb picked for jazm, or jazm for naṣb
///     divergesAtLastLetter                             a typed word wrong only from its last letter
///
/// A trigger on keys belongs to a category answered with keys, and one on a
/// typed word to one answered by typing.
///
/// Used by: TriggeredTip (each row's trigger), Tip.fitting(_:in:).
enum TipTrigger: Hashable, Sendable {
    /// Every wrong verdict of the tip's category.
    case always

    /// The key was right and was not picked.
    case missed(OptionKey)

    /// The key was right, picked or not.
    case wanted(OptionKey)

    /// The key was picked and was not right.
    case pickedWrongly(OptionKey)

    /// One key of the pair was picked where the other was right, either way
    /// round.
    case confused(OptionKey, OptionKey)

    /// One of the keys was picked, or was right.
    case touches([OptionKey])

    /// The word drawn is in this tense, `picked` was picked and `wanted` was
    /// right.
    case pickedOnTense(Tense, picked: OptionKey, wanted: OptionKey)

    /// The word drawn is in this tense, and one key of the pair was picked where
    /// the other was right, either way round.
    case confusedOnTense(Tense, OptionKey, OptionKey)

    /// More than one key was right.
    case severalRight

    /// More than one key was right, and fewer were picked.
    case severalRightFewerPicked

    // CHOICE: every right key and more, not a count of picks against right keys,
    // so it fires only where the one mistake is the key picked beside them.
    /// Every right key was picked, and another beside them: يَنْصُرُ picked
    /// marfūʿ and manṣūb.
    case everyRightPickedAndMore

    /// The key was right, and the word drawn is in one of these slots.
    case wantedOnSlots(OptionKey, [PronounSlot])

    /// The word drawn is in one of these moods.
    case drawnInMoods([Mood])

    /// The row's right keys come from readings in two tenses, as
    /// TipMistake.spellsAnotherTenseToo tests it: أُكْتِبَ's Voice row takes both
    /// voices.
    case readingsSpanTwoTenses

    /// The trigger holds, and the row's readings are in one tense: a tip giving
    /// one tense's reason.
    indirect case readingsInOneTense(TipTrigger)

    /// The trigger holds, and the word drawn is in one of these forms: يُكْتِبُ is
    /// in Form IV.
    indirect case drawnInForms([VerbForm], TipTrigger)

    /// The trigger holds, and the word drawn is a past whose voices differ by
    /// one of these signs: قَالَ · قِيلَ by the first vowel alone.
    indirect case drawnWithPastVoiceSigns([PastVoiceSigns], TipTrigger)

    /// The trigger holds, and one key was right: زُرْتِ's Voice row takes maʿrūf
    /// alone, where بِعْتَ's takes both.
    indirect case oneKeyRight(TipTrigger)

    /// The word picked first, or the word typed, has the right word's letters
    /// with other vowels.
    case sameLettersOtherVowels

    /// The typed word's letters, vowels aside, are not the accepted word's.
    case otherLetters

    /// The typed word first differs from the accepted word at its last letter.
    case divergesAtLastLetter
}

extension TipTrigger {
    // CHOICE: a trigger read against the other kind of answer (keys against a
    // typed word, a typed word against keys, the letters of a chip) stops rather
    // than answering no. It is a mistake in the table, and a tip that never fires
    // would hide it.
    /// Whether the trigger holds for a wrong verdict of a question.
    ///
    /// Used by: Tip.fitting(_:in:).
    func fires(on confusion: Confusion, in question: Question) -> Bool {
        switch (self, confusion) {
        case (.always, _):
            return true

        case (.drawnInMoods(let moods), _):
            guard let mood = question.wordSpec.mood else { return false }
            return moods.contains(mood)

        case (.readingsSpanTwoTenses, .keys):
            return TipMistake(confusion, in: question).spellsAnotherTenseToo

        case (.readingsInOneTense(let trigger), _):
            return !TipTrigger.readingsSpanTwoTenses.fires(on: confusion, in: question)
                && trigger.fires(on: confusion, in: question)

        case (.drawnInForms(let forms, let trigger), _):
            return forms.contains(question.wordSpec.form) && trigger.fires(on: confusion, in: question)

        case (.drawnWithPastVoiceSigns(let signs, let trigger), _):
            guard let wordsSigns = PastVoiceSigns(of: question.wordSpec) else { return false }
            return signs.contains(wordsSigns) && trigger.fires(on: confusion, in: question)

        case (.oneKeyRight(let trigger), .keys(_, _, let wanted)):
            return wanted.count == 1 && trigger.fires(on: confusion, in: question)

        case (.missed(let key), .keys(_, let picked, let wanted)):
            return wanted.contains(key) && !picked.contains(key)

        case (.wanted(let key), .keys(_, _, let wanted)):
            return wanted.contains(key)

        case (.pickedWrongly(let key), .keys(_, let picked, let wanted)):
            return picked.contains(key) && !wanted.contains(key)

        case (.confused(let one, let other), .keys(_, let picked, let wanted)):
            return (picked.contains(one) && wanted.contains(other))
                || (picked.contains(other) && wanted.contains(one))

        case (.touches(let keys), .keys(_, let picked, let wanted)):
            return keys.contains { picked.contains($0) || wanted.contains($0) }

        case (.pickedOnTense(let tense, let pickedKey, let wantedKey), .keys(_, let picked, let wanted)):
            return question.wordSpec.tense == tense && wanted.contains(wantedKey) && picked.contains(pickedKey)

        case (.confusedOnTense(let tense, let one, let other), .keys(_, let picked, let wanted)):
            return question.wordSpec.tense == tense
                && ((picked.contains(one) && wanted.contains(other))
                    || (picked.contains(other) && wanted.contains(one)))

        case (.severalRight, .keys(_, _, let wanted)):
            return wanted.count > 1

        case (.severalRightFewerPicked, .keys(_, let picked, let wanted)):
            return wanted.count > 1 && picked.count < wanted.count

        case (.everyRightPickedAndMore, .keys(_, let picked, let wanted)):
            return wanted.allSatisfy(picked.contains) && picked.count > wanted.count

        case (.wantedOnSlots(let key, let slots), .keys(_, _, let wanted)):
            guard let slot = question.wordSpec.slot else { return false }
            return wanted.contains(key) && slots.contains(slot)

        case (.sameLettersOtherVowels, _):
            return TipMistake(confusion, in: question).sameLettersOtherVowels

        case (.otherLetters, .typed):
            return TipMistake(confusion, in: question).otherLetters

        case (.divergesAtLastLetter, .typed):
            return TipMistake(confusion, in: question).divergesAtLastLetter

        case (.missed, .typed), (.wanted, .typed), (.pickedWrongly, .typed), (.confused, .typed),
             (.touches, .typed), (.pickedOnTense, .typed), (.confusedOnTense, .typed), (.severalRight, .typed),
             (.severalRightFewerPicked, .typed), (.everyRightPickedAndMore, .typed), (.wantedOnSlots, .typed),
             (.readingsSpanTwoTenses, .typed), (.oneKeyRight, .typed):
            preconditionFailure("\(self) reads the keys picked, and a typed answer has none")

        case (.otherLetters, .keys), (.divergesAtLastLetter, .keys):
            preconditionFailure("\(self) reads a typed word, and this verdict was picked")
        }
    }
}
