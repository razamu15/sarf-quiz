// Which mistake a missed row is, as a row's tip lookup reads it: picks against right keys, on the word asked.

import SarfCore
import SarfQuiz

/// One wrong verdict of a question as a row's lookup reads it: the keys picked
/// against the keys that were right, or a typed word against the accepted one,
/// and the word the question drew.
///
///     يُكْتِبُ answered majhūl        wrongPicks [majhūl]
///     تَنْصُرُ answered هِيَ alone     wrongPicks [] · severalRight
///     يَنْصُرُ typed for يَنْصُرَ       divergesAtLastLetter
///
/// A test of picked keys stops on a typed word, and a test of a typed word stops
/// on picked keys.
///
/// Used by: TipBook.cell(for:) and every row's lookup.
struct TipMistake {
    let confusion: Confusion
    let question: Question

    init(_ confusion: Confusion, in question: Question) {
        self.confusion = confusion
        self.question = question
    }

    /// The row the verdict counts in, which picks the lookup.
    var category: JudgementCategory { confusion.category }

    /// The word the question drew: its tense, form, verb type and pronoun key the grids.
    var wordSpec: WordSpec { question.wordSpec }

    /// The keys picked and the keys that were right.
    private var keys: (picked: [OptionKey], wanted: [OptionKey]) {
        switch confusion {
        case .keys(_, let picked, let wanted): return (picked, wanted)
        case .typed:
            preconditionFailure("a \(category) row read picked keys, and this verdict was typed")
        }
    }

    // MARK: Picked keys

    /// The keys picked that were not right, in the order shown.
    ///
    ///     تَكْتُبُ answered هِيَ and هُوَ   →   [هُوَ]
    var wrongPicks: [OptionKey] {
        keys.picked.filter { !keys.wanted.contains($0) }
    }

    /// The key was right on this word, picked or not: هِيَ on تَنْصُرُ's doer row.
    func wasRight(_ key: OptionKey) -> Bool {
        keys.wanted.contains(key)
    }

    /// The key was right and was not picked: أَنْتَ left out of تَنْصُرُ's doer row.
    ///
    /// Used by: the Person row, for the person its tip names.
    func leftOut(_ key: OptionKey) -> Bool {
        wasRight(key) && !keys.picked.contains(key)
    }

    /// More than one key was right on this word: تَنْصُرُ is هِيَ and أَنْتَ.
    var severalRight: Bool {
        keys.wanted.count > 1
    }

    // CHOICE: the row must take more than one key. تَعَلَّمُوا is past and command,
    // both maʿrūf, so its Voice row takes maʿrūf alone, and the one-tense tips are
    // true of it.
    // ACCEPTED TRADE-OFF: read off the Tense row, so on بِعْنَ and زِدْنَ (4 cells) the
    // Voice row shows the two-tense tip, not the written-the-same one; both are true.
    /// The row's right keys come from readings in two tenses: it takes more than
    /// one key, and the card's Tense row takes another tense besides the word's
    /// own. أُكْتِبَ is past majhūl هُوَ and present maʿrūf manṣūb أَنَا, so its
    /// Voice row takes both voices.
    var spellsAnotherTenseToo: Bool {
        guard case .parse(let rows) = question.response else {
            preconditionFailure("the two-tense test reads a parse card's Tense row, and this is a \(question.category) card")
        }
        // A card with no Tense row is drawn from one tense, so no other tense spells its word.
        guard let tenseRow = rows.first(where: { $0.axis == .tense }) else { return false }
        guard let drawnTense = wordSpec.tense else {
            preconditionFailure("a parse card's word is a chart cell, so it has a tense")
        }
        // The Tense row's right chips are the tenses whose charts in the pool spell the word.
        return keys.wanted.count > 1 && tenseRow.correctKeys.contains { $0 != .tense(drawnTense) }
    }

    /// The card's word ends in a yāʾ with no vowel on it: تَرْمِي, not تَرْمِيَ or تَنْسَى.
    ///
    /// Used by: the Iʿrāb row, to tell a word that is also أَنْتِ without its nūn.
    var cardWordEndsInABareYa: Bool {
        guard case .word(let text, _) = question.prompt else {
            preconditionFailure("the bare-yāʾ test reads the word a parse card shows, and this is a \(question.category) card")
        }
        return text.unicodeScalars.last == "\u{064A}"
    }

    // MARK: The word picked

    /// The word the picked option stands for, on a one-pick question whose
    /// options are words: مُسْتَخْرَج picked for مُسْتَخْرِج is خرج X's ism mafʿūl.
    ///
    /// Used by: Pick the derivative and Pick the verb from its meaning, to tell what the picked word differs in.
    var pickedWordSpec: WordSpec {
        guard case .keys(_, let picked, _) = confusion, case .choice(_, let options) = question.response else {
            preconditionFailure("the picked word is read on a choice of words, and this verdict was not one")
        }
        // grade() takes exactly one pick on a one-pick question.
        guard picked.count == 1, let option = options.first(where: { $0.key == picked[0] }) else {
            preconditionFailure("a wrong one-pick answer picks one offered option, and this one picked \(picked)")
        }
        guard let wordSpec = option.wordSpec else {
            preconditionFailure("a word option keeps its word spec, and \(option.key) has none")
        }
        return wordSpec
    }

    // MARK: A typed word

    /// The typed word has the right word's letters with other vowels: يُكْتِبُ for يَكْتُبُ.
    var sameLettersOtherVowels: Bool {
        switch confusion {
        case .typed(_, let text, let acceptedWord, _):
            // Marks with no letter under them share no letters.
            return text != acceptedWord && bareLetters(text) == bareLetters(acceptedWord) && !bareLetters(text).isEmpty
        case .keys:
            preconditionFailure("the same-letters test reads a typed word, and this verdict was picked")
        }
    }

    /// The typed word first differs from the accepted word at its last letter:
    /// يَنْصُرُ for يَنْصُرَ.
    var divergesAtLastLetter: Bool {
        switch confusion {
        case .typed(_, _, let acceptedWord, let divergeAt):
            // A typed word that matches has no divergence.
            guard let divergeAt else { return false }
            return divergeAt == ArabicText.clusters(acceptedWord).count - 1
        case .keys:
            preconditionFailure("the last-letter test reads a typed word, and this verdict was picked")
        }
    }

    /// The typed word's letters, vowels aside, are the accepted word's with
    /// letters added or left off at the end: يَرْمِي for لَمْ يَرْمِ, يَكْتُبْ for
    /// يَكْتُبُونَ.
    ///
    /// Used by: Write the word, which reads it with divergesAtLastLetter as a miss at the end.
    var otherLettersAtTheEnd: Bool {
        switch confusion {
        case .typed(_, let text, let acceptedWord, _):
            let typed = bareLetters(text)
            let accepted = bareLetters(acceptedWord)
            return typed != accepted && !typed.isEmpty && (typed.hasPrefix(accepted) || accepted.hasPrefix(typed))
        case .keys:
            preconditionFailure("the letters-at-the-end test reads a typed word, and this verdict was picked")
        }
    }
}

/// A word with every tashkeel mark taken off: the tanwīns through the sukūn
/// (U+064B to U+0652) and the superscript alif (U+0670).
///
///     كَتَبَ  →  كتب
///
/// Used by: TipMistake.sameLettersOtherVowels, TipMistake.otherLettersAtTheEnd.
private func bareLetters(_ word: String) -> String {
    String(word.unicodeScalars.filter { !(0x064B...0x0652).contains($0.value) && $0.value != 0x0670 })
}
