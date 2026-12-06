// The tips of the questions that aren't parse cards: the derived nouns, writing the word, the verb from its meaning.

extension TriggeredTip {
    /// The tips of the questions that aren't parse cards, grouped by category,
    /// in the order the sheet shows them.
    ///
    ///     derivedPick   sameLettersOtherVowels   "Those two words have the same letters …"   مُسْتَخْرِج · مُسْتَخْرَج
    ///
    /// Used by: TriggeredTip.all, after the parse rows' tips.
    static let questionKindTips: [TriggeredTip] = [
        // MARK: Pick the derivative

        TriggeredTip(
            id: "derived-pick-one-vowel-apart", category: .derivedPick,
            trigger: .sameLettersOtherVowels,
            english: """
                Those two words have the same letters and differ by a single vowel: kasra before the last letter \
                for the DOER, fatḥa for the DONE-TO. That vowel is the entire question.
                """,
            arabicExample: "مُسْتَخْرِج · مُسْتَخْرَج"),
        TriggeredTip(
            id: "derived-pick-prefix-first", category: .derivedPick,
            trigger: .always,
            english: """
                Sort by the prefix first: in every mazīd form both participles open with مُـ and the maṣdar does \
                not. Then the vowel before the last letter separates the two participles.
                """,
            arabicExample: nil),

        // MARK: Which derivative it is

        TriggeredTip(
            id: "fail-against-maful-is-one-vowel", category: .derivedKind,
            trigger: .confused(.derivedNounType(.ismFail), .derivedNounType(.ismMaful)),
            english: """
                Ism fāʿil takes a KASRA before the last letter and ism mafʿūl a FATḤA. Nothing else in the two \
                words differs, so that one mark is the whole answer.
                """,
            arabicExample: "مُكْرِم · مُكْرَم"),
        TriggeredTip(
            id: "masdar-names-the-act", category: .derivedKind,
            trigger: .touches([.derivedNounType(.masdar)]),
            english: """
                A maṣdar names the ACT itself; the two participles name a doer or a done-to. In the mazīd forms \
                that shows on the front of the word — the participles open with مُـ and the maṣdar does not.
                """,
            arabicExample: nil),

        // MARK: Which form it is from

        TriggeredTip(
            id: "form-is-legible-in-the-prefix", category: .derivedForm,
            trigger: .always,
            english: """
                The form is written on the front of the word: مُتَـ is V or VI, مُنْـ is VII, مُسْتَـ is X, and \
                a plain مُـ over a doubled ʿayn is II. Read the shape before the meaning.
                """,
            arabicExample: nil),

        // MARK: Write the word

        // FUTURE FIX, final ḥaraka of a māḍī: this also fires on a māḍī, where the
        // last ḥaraka is bināʾ, not iʿrāb (نَصَرُ typed for نَصَرَ). It should need a
        // muḍāriʿ.
        // FUTURE FIX, one letter short: this also fires on a typed word that stops
        // one letter early (تُضْرَ for تُضْرَبْ), where no ḥaraka is off. It should
        // need as many letters as the accepted word.
        TriggeredTip(
            id: "produce-final-haraka-is-the-irab", category: .produce,
            trigger: .divergesAtLastLetter,
            english: """
                One ḥaraka off, and it was the last one — which is the iʿrāb, and the part the question is \
                really asking for. Marfūʿ ḍamma, manṣūb fatḥa, majzūm sukūn.
                """,
            arabicExample: nil),
        TriggeredTip(
            id: "produce-letters-right-vowels-wrong", category: .produce,
            trigger: .sameLettersOtherVowels,
            english: """
                The letters are right and the vowels are not. Take the chips in order: the form and voice set \
                the prefix vowel, the bāb sets the ʿayn’s, and the iʿrāb sets the last one.
                """,
            arabicExample: nil),
        TriggeredTip(
            id: "produce-check-the-form-first", category: .produce,
            trigger: .otherLetters,
            english: """
                The consonants themselves are off, so this is a wrong shape rather than a wrong vowel. Build the \
                form first — its prefix, its doubled ʿayn, its infixed tāʾ — and only then pour the root into \
                it.
                """,
            arabicExample: nil),

        // MARK: Pick the verb from its meaning

        TriggeredTip(
            id: "the-particle-names-the-irab", category: .fromMeaning,
            trigger: .drawnInMoods([.nasb, .jazm]),
            english: """
                The English carries the particle, and the particle names the iʿrāb: “will not” governs naṣb, \
                “did not” governs jazm. Read the negation before you read the verb.
                """,
            arabicExample: "لَنْ يَكْتُبَ · لَمْ يَكْتُبْ"),
        TriggeredTip(
            id: "all-four-share-the-root", category: .fromMeaning,
            trigger: .always,
            english: """
                All four options are built from the same root, so the root tells you nothing here. What \
                separates them is exactly the grammar the reading states — who, when, and whether the doer is \
                known.
                """,
            arabicExample: nil),
    ]
}
