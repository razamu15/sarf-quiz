// Why a wrong pick on a parse row makes no word to show beside the card's.

import SarfCore

/// Why the pick of one wrong chip makes no word to set beside the card's word. Each
/// case is one fact; the app puts it in a sentence.
///
///     command picked for نَوَّلْنَ   →   noCommandForPronoun(.p3fp)
///     marfūʿ picked for كَتَبَ     →   pastHasNoIrab
///
/// Used by: PickedWord.noWord; PickedWord.picking(_:inPlaceOf:form:shape:slot:root:conjugation:),
/// which finds it; the app's QuizCopy, which words it.
public enum NoPickedWordReason: Hashable, Sendable {
    // MARK: The Form row

    /// The verb isn't listed in the form, and the form's pattern makes no word to show
    /// as if it were: Form I, whose bāb isn't known, or a form the engine can't write.
    case formNotListed(VerbForm)
    /// The verb isn't listed in the form, and its word there would be spelt like the
    /// card's: يُنْصَرُ is also how Form IV would write it.
    case unlistedFormSpeltTheSame(VerbForm)

    // MARK: The Tense row

    /// A command is only said to "you": هُنَّ has none.
    case noCommandForPronoun(PronounSlot)

    // MARK: The Tense and Voice rows

    /// A command is always maʿrūf: a majhūl word has no command, nor a command a majhūl.
    case commandHasNoMajhul

    // MARK: The Form and Voice rows

    /// The verb takes no object in this form, so it has no majhūl there: خَرَجَ.
    case noMajhulInForm(VerbForm)

    // MARK: The Iʿrāb row

    /// Marfūʿ, manṣūb or majzūm picked for a past.
    case pastHasNoIrab
    /// Marfūʿ, manṣūb or majzūm picked for a command.
    case commandHasNoIrab
    /// Marfūʿ, manṣūb or majzūm picked for a present of هُنَّ or أَنْتُنَّ, which is
    /// written one way in all three: يَكْتُبْنَ.
    case sameWordInEveryMood(PronounSlot)
    /// Mabnī picked for a present whose ending changes: يَكْتُبُ.
    case presentIsMurab

    // MARK: The Gender, Person and Number rows

    /// The pick fits more than one pronoun, in chart order: أَكْتُبُ with 3rd picked is
    /// هُوَ or هِيَ.
    case severalPronouns([PronounSlot])
    /// 1st picked for a dual, or dual for a 1st person: no pronoun is both.
    case noFirstPersonDual
    /// 1st or 3rd picked for a command, which is only said to "you".
    case noCommandForPerson(GrammaticalPerson)

    // MARK: Any row

    /// The pick is wrong, and its word is spelt like the card's.
    case speltTheSame
    /// The word exists, and the app's engine doesn't write it: Form VIII of a root whose
    /// first letter merges with the tāʾ, اِدَّعَى.
    case notWrittenByTheEngine
}
