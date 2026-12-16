// The Explain card's words: its button, its heads, the line that says why a pick makes no word, and those of a row whose picks were all right.

import SarfCore
import SarfQuiz

extension QuizCopy {
    /// The button on a missed parse row that opens its Explain card.
    ///
    /// Used by: QuizParseAnswers; QuizCopyTests.
    static let why = "Explain"

    /// The head of the Explain card's column of what was picked.
    ///
    /// Used by: whyPickedHead(_:), the welcome screen's third step; QuizCopyTests.
    static let whyYouPicked = "You picked"

    /// The head of that column when its word is made up, in a form the verb isn't listed in.
    ///
    /// Used by: whyPickedHead(_:); QuizCopyTests.
    static let whyItWouldBe = "It would be"

    /// The head of the Explain card's column of what the row is, with one right chip.
    ///
    /// Used by: whyRightHead(rightCount:), the welcome screen's third step; QuizCopyWhyCardTests.
    static let whyItIs = "It is"

    /// The Explain card's main button, which closes it.
    ///
    /// Used by: QuizWhySection; QuizCopyTests.
    static let gotIt = "Got it"

    /// The card's second button, on a row about the pronoun: it opens the full table.
    ///
    /// Used by: QuizWhySection; QuizCopyWhyCardTests.
    static let seeTheFullTable = "See the full table"

    /// The table's one button when it was opened from an Explain card, which it goes back to.
    ///
    /// Used by: QuizWhySection; QuizCopyWhyCardTests.
    static let backToTheMistake = "Back to the mistake"

    /// The head of the picked column, by what the column holds. Nil words are a row with
    /// no one wrong pick, whose column holds the picks alone.
    ///
    ///     يُدَالَى, made up in Form III   →   It would be
    ///     anything else                →   You picked
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:); QuizCopyWhyCardTests.
    static func whyPickedHead(_ words: WrongPickWords?) -> String {
        guard let words else { return whyYouPicked }
        switch words.pickedWord {
        case .asIfInUnlistedForm: return whyItWouldBe
        case .word, .noWord:      return whyYouPicked
        }
    }

    /// The head of the column of right chips when it holds more than one. It is a label, like
    /// You picked, so it can't be read as your pick and the app's both being right.
    ///
    /// Used by: whyRightHead(rightCount:); QuizCopyWhyCardTests.
    static let whyRightAnswers = "Right answers"

    /// The head of the column of right chips, by how many it holds.
    ///
    ///     1   It is        2 or more   Right answers
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:); ResultsModel's
    /// miss pop-up; QuizCopyWhyCardTests.
    static func whyRightHead(rightCount: Int) -> String {
        rightCount == 1 ? whyItIs : whyRightAnswers
    }

    /// The line under the title of a card whose picks were all right, with some right
    /// chips left out: that every answer is right, and how many were found.
    ///
    ///     تَنْصُرُ, she picked of she and you (m)      Both are right. You found one of the two.
    ///     تُسَامِي, two of its three iʿrābs picked   All three are right. You found two.
    ///
    /// Used by: QuizModel.rowExplanations(of:doerRowName:lexicon:conjugation:); QuizCopyWhyCardTests.
    static func whyPartlyFound(_ row: PartlyFoundRow) -> String {
        let found = row.rightChips.filter(\.isPicked).count
        let right = row.rightChips.count
        if right == 2 { return "\(allAreRight(2)). You found one of the two." }
        return "\(allAreRight(right)). You found \(numberWord(found))."
    }

    /// Under a right answer that was picked, and under one that was left out.
    ///
    /// Used by: WhyCardRightAnswer.init(_:cardWord:); QuizCopyWhyCardTests.
    static let whyYouPickedThis = "you picked this"
    static let whyYouMissedThis = "you missed this"

    /// That several answers are all right: `Both are right`, `All three are right`.
    ///
    /// Used by: whyPartlyFound(_:).
    private static func allAreRight(_ count: Int) -> String {
        count == 2 ? "Both are right" : "All \(numberWord(count)) are right"
    }

    /// A count of chips as a word. No row has more than three right; a larger count would
    /// read in digits.
    ///
    /// Used by: allAreRight(_:); whyPartlyFound(_:).
    private static func numberWord(_ count: Int) -> String {
        switch count {
        case 1:  return "one"
        case 2:  return "two"
        case 3:  return "three"
        default: return String(count)
        }
    }

    // CHOICE: it says what our list holds, never that the verb has no such form: the
    // app's word list is not a dictionary.
    /// The line under a made-up word, and the whole line when the form makes no word.
    ///
    /// Used by: WhyCardWords.init(_: WrongPickWords); whyNoWord(_:); QuizCopyWhyCardTests.
    static let notAListedForm = "not a form we list for this verb"

    // CHOICE: a line with Arabic in it is cut into phrases that keep each Arabic word
    // with the English before it, so a narrow box never leaves one alone on a line.
    /// The line in the picked column that says why the pick makes no word, in the phrases
    /// it breaks between. It finishes the column's head and label, so it opens in lower
    /// case and has no full stop.
    ///
    ///     noCommandForPronoun(.p3fp)   →   there is no command | for هُنَّ
    ///     presentIsMurab               →   a present is mabnī | only for هُنَّ and أَنْتُنَّ
    ///     pastHasNoIrab                →   a past has no iʿrāb
    ///
    /// Used by: WhyCardWords.init(_: WrongPickWords); QuizCopyWhyCardTests.
    static func whyNoWord(_ reason: NoPickedWordReason) -> WhyCardNote {
        switch reason {
        case .formNotListed:
            return WhyCardNote(notAListedForm)
        case .unlistedFormSpeltTheSame(let form):
            return WhyCardNote("\(form.name) would look the same, but it’s \(notAListedForm)")
        case .noCommandForPronoun(let slot):
            return WhyCardNote("there is no command", "for \(slot.term.arabic)")
        case .commandHasNoMajhul:
            return WhyCardNote("a command has no majhūl")
        case .noMajhulInForm(let form):
            return WhyCardNote("it takes no object in \(form.name), so it has no majhūl")
        case .pastHasNoIrab:
            return WhyCardNote("a past has no iʿrāb")
        case .commandHasNoIrab:
            return WhyCardNote("a command has no iʿrāb")
        case .sameWordInEveryMood(let slot):
            return WhyCardNote("for \(slot.term.arabic) the word is", "the same in all three")
        case .presentIsMurab:
            return WhyCardNote("a present is mabnī", "only for هُنَّ and أَنْتُنَّ")
        case .severalPronouns(let slots):
            return WhyCardNote("that could be", slots.map(\.term.arabic).joined(separator: " or "))
        case .noFirstPersonDual:
            return WhyCardNote("there is no 1st person dual")
        case .noCommandForPerson:
            return WhyCardNote("a command is only for “you”")
        case .speltTheSame:
            return WhyCardNote("it looks the same as the word on the card")
        case .notWrittenByTheEngine:
            return WhyCardNote("we can’t write this word yet")
        }
    }
}
