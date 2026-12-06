// Which mistake a missed row is, as a row's tip lookup reads it: picks against right keys, on the word asked.

import SarfCore

// CHOICE: a set of tests a row asks in its own order, not one enum of mistake
// kinds: one miss is often two at once (أُكْتِبَ's Voice row has several right
// keys and spans two tenses), and which comes first is the row's own call.
/// One wrong verdict of a question as a row's lookup reads it: the keys picked
/// against the keys that were right, or a typed word against the accepted one,
/// and the word the question drew.
///
///     يُكْتِبُ answered majhūl          mixedUp(.voice(.malum), .voice(.majhul))   true
///     تَنْصُرُ answered هِيَ alone       leftOut(.pronounSlot(.p2ms))             true
///     يَنْصُرُ typed for يَنْصُرَ         divergesAtLastLetter                     true
///
/// A test of picked keys stops on a typed word, and a test of a typed word stops
/// on picked keys: a row asking the wrong one is a mistake in its table.
///
/// Used by: Tip.cell(for:) and every row's lookup under Tables/; TipTrigger, for
/// the two-tense test and the typed-word tests.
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

    /// One of the pair was picked where the other was right, either way round:
    /// majhūl said for maʿrūf, or maʿrūf for majhūl.
    func mixedUp(_ one: OptionKey, _ other: OptionKey) -> Bool {
        said(one, for: other) || said(other, for: one)
    }

    // CHOICE: `was` may have been picked too: maʿrūf and majhūl both picked where
    // maʿrūf alone was right still says majhūl for maʿrūf.
    /// `said` was picked and was not right, and `was` was right: marfūʿ said
    /// where mabnī was.
    func said(_ said: OptionKey, for was: OptionKey) -> Bool {
        keys.picked.contains(said) && !keys.wanted.contains(said) && keys.wanted.contains(was)
    }

    /// The key was right and was not picked: أَنْتَ left out of تَنْصُرُ's doer row.
    func leftOut(_ key: OptionKey) -> Bool {
        keys.wanted.contains(key) && !keys.picked.contains(key)
    }

    /// The key was right on this word, picked or not: هِيَ on تَنْصُرُ's doer row.
    ///
    /// Used by: DoerTips, GenderTips, PersonTips and NumberTips, for the value the tip names.
    func wasRight(_ key: OptionKey) -> Bool {
        keys.wanted.contains(key)
    }

    /// The key was picked and was not right: هُوَ picked on تَنْصُرُ's doer row.
    ///
    /// Used by: DoerTips, which keeps its written-the-same tip for a row with nothing wrong picked.
    func pickedWrongly(_ key: OptionKey) -> Bool {
        keys.picked.contains(key) && !keys.wanted.contains(key)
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

    // MARK: A word picked or typed

    /// The word picked first, or the word typed, has the right word's letters
    /// with other vowels: مُسْتَخْرِج for مُسْتَخْرَج.
    var sameLettersOtherVowels: Bool {
        switch confusion {
        case .keys(_, let picked, let wanted):
            // Nothing picked is no near miss.
            guard let pickedKey = picked.first, let wantedKey = wanted.first else { return false }
            guard case .word(let pickedWord) = pickedKey, case .word(let wantedWord) = wantedKey else {
                preconditionFailure("the same-letters test compares words, and this verdict's keys are chips")
            }
            return sameSkeleton(pickedWord, wantedWord)
        case .typed(_, let text, let acceptedWord, _):
            return sameSkeleton(text, acceptedWord)
        }
    }

    /// The typed word's letters, vowels aside, are not the accepted word's:
    /// يَكْتُبَ for يَنْصُرَ.
    var otherLetters: Bool {
        switch confusion {
        case .typed(_, let text, let acceptedWord, _):
            return !sameSkeleton(text, acceptedWord)
        case .keys:
            preconditionFailure("the other-letters test reads a typed word, and this verdict was picked")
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

    // MARK: The word picked, and a typed word's last letters

    /// The word the picked option stands for, on a one-pick question whose
    /// options are words: مُسْتَخْرَج picked for مُسْتَخْرِج is خرج X's ism mafʿūl.
    ///
    /// Used by: DerivedPickTips and FromMeaningTips, to tell what the picked word differs in.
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

    /// The typed word's letters, vowels aside, are the accepted word's with
    /// letters added or left off at the end: يَرْمِي for لَمْ يَرْمِ, يَكْتُبْ for
    /// يَكْتُبُونَ.
    ///
    /// Used by: ProduceTips, which reads it with divergesAtLastLetter as a miss at the end.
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

/// Two different words with the same letters once the vowels are off: the near
/// miss every derived-noun distractor is.
///
///     مُسْتَخْرِج · مُسْتَخْرَج    true
///     مُسْتَخْرِج · مُخْرَج        false
///
/// Used by: TipMistake's sameLettersOtherVowels and otherLetters.
private func sameSkeleton(_ given: String, _ wanted: String) -> Bool {
    // Marks with no letter under them share no letters.
    given != wanted && bareLetters(given) == bareLetters(wanted) && !bareLetters(given).isEmpty
}

/// A word with every tashkeel mark taken off: the tanwīns through the sukūn
/// (U+064B to U+0652) and the superscript alif (U+0670).
///
///     كَتَبَ  →  كتب
///
/// Used by: sameSkeleton(_:_:).
private func bareLetters(_ word: String) -> String {
    String(word.unicodeScalars.filter { !(0x064B...0x0652).contains($0.value) && $0.value != 0x0670 })
}
