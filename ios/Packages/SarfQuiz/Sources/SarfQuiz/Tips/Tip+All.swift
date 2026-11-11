// The recognition tips, one row each: the category, the trigger, and the rule in English with its Arabic example.

extension Tip {
    /// Every tip, grouped by category. Within a category the rows are in the
    /// order the sheet shows them, the first two that fire.
    ///
    ///     tense   missed(.tense(.mudari))   "Every muḍāriʿ opens with one of أ ن ي ت, …"   أَنَيْتُ
    ///
    /// Adding a tip is adding a row.
    ///
    /// Used by: Tip.fitting(_:in:), and the tests that check the table.
    static let all: [Tip] = [
        // MARK: Tense

        Tip(
            id: "mudari-prefix-letters", category: .tense,
            trigger: .missed(.tense(.mudari)),
            english: """
                Every muḍāriʿ opens with one of أ ن ي ت, and the four are remembered as one word. A verb \
                starting with any other letter cannot be a muḍāriʿ, whatever else it looks like.
                """,
            arabicExample: "أَنَيْتُ"),
        Tip(
            id: "madi-carries-its-pronoun-behind", category: .tense,
            trigger: .missed(.tense(.madi)),
            english: """
                A māḍī carries its pronoun BEHIND it as a suffix — كَتَبْتُ، كَتَبُوا — and never takes a \
                prefix. A muḍāriʿ carries it in front.
                """,
            arabicExample: nil),
        Tip(
            id: "amr-is-majzum-minus-prefix", category: .tense,
            trigger: .wanted(.tense(.amr)),
            english: """
                The amr IS the majzūm muḍāriʿ with its prefix taken off. So no أ ن ي ت at the front, and a hamza \
                propped on the start when the stem would otherwise open on a sukūn.
                """,
            arabicExample: "تَكْتُبْ ← اُكْتُبْ"),

        // MARK: Voice

        // CHOICE: each two-tense tip leads its row's tips, since a second reading is what the row's
        // chips turn on.
        Tip(
            id: "two-tense-voice-row-takes-both", category: .voice,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        // A tip below whose trigger is readingsInOneTense gives one tense's reason, so it stays off a
        // two-tense row: أُكْتِبَ's maʿrūf reading is the present, and its majhūl the past.
        // CHOICE: the Forms II–IV tip fires either way round, and leads, since in those forms the prefix
        // tells the voices nothing. The forms where both voices open on a ḍamma: يُكْتِبُ · يُكْتَبُ.
        Tip(
            id: "forms-ii-to-iv-damma-in-both-voices", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms([.ii, .iii, .iv],
                                                       .confusedOnTense(.mudari, .voice(.malum), .voice(.majhul)))),
            english: """
                In Forms II–IV both voices take a ḍamma on the prefix; the vowel before the last letter tells \
                them apart: a kasra in the maʿlūm, a fatḥa in the majhūl.
                """,
            arabicExample: "يُكْتِبُ · يُكْتَبُ"),
        Tip(
            id: "majhul-mudari-shows-twice", category: .voice,
            trigger: .readingsInOneTense(.pickedOnTense(.mudari, picked: .voice(.malum), wanted: .voice(.majhul))),
            english: """
                A majhūl muḍāriʿ marks itself twice — a ḍamma on the أ ن ي ت prefix, and a fatḥa on the letter \
                before the last. Check both ends of the word, not just one.
                """,
            arabicExample: "يُكْتَبُ · يَكْتُبُ"),
        // FUTURE FIX, hollow passives: a Form I hollow majhūl opens on a kasra (قِيلَ, بِيعَ), so this,
        // and malum-madi-opens-on-a-fatha's second sentence, are false there.
        Tip(
            id: "majhul-madi-first-and-last", category: .voice,
            trigger: .pickedOnTense(.madi, picked: .voice(.malum), wanted: .voice(.majhul)),
            english: """
                A majhūl māḍī takes a ḍamma on the first letter and a kasra before the last. Both marks move \
                together, so either one confirms it.
                """,
            arabicExample: "كُتِبَ · كَتَبَ"),
        // The forms whose maʿrūf māḍī opens on a fatḥa: كَتَبَ · أَكْتَبَ · تَكَاتَبَ.
        Tip(
            id: "malum-madi-opens-on-a-fatha", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms(
                [.i, .ii, .iii, .iv, .v, .vi],
                .pickedOnTense(.madi, picked: .voice(.majhul), wanted: .voice(.malum)))),
            english: """
                A maʿlūm māḍī opens on a fatḥa. The majhūl’s ḍamma-then-kasra shows on the very first letter, so \
                this one is decided before the ending.
                """,
            arabicExample: "كَتَبَ · كُتِبَ"),
        // The forms whose maʿrūf māḍī opens on a kasra: اِكْتَتَبَ · اِسْتَكْتَبَ.
        Tip(
            id: "forms-vii-to-x-past-opens-on-a-kasra", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms(
                [.vii, .viii, .ix, .x],
                .pickedOnTense(.madi, picked: .voice(.majhul), wanted: .voice(.malum)))),
            english: "In Forms VII–X the first vowel decides: a maʿlūm māḍī opens on a kasra, its majhūl on a ḍamma.",
            arabicExample: "اِكْتَتَبَ · اُكْتُتِبَ"),
        // The forms whose maʿrūf muḍāriʿ opens on a fatḥa: يَكْتُبُ · يَتَفَعَّلُ · يَسْتَفْعِلُ.
        Tip(
            id: "malum-prefix-is-fatha", category: .voice,
            trigger: .drawnInForms([.i, .v, .vi, .vii, .viii, .ix, .x],
                                   .pickedOnTense(.mudari, picked: .voice(.majhul), wanted: .voice(.malum))),
            english: """
                A maʿlūm muḍāriʿ takes a FATḤA on its prefix; the ḍamma there belongs to the majhūl. The prefix \
                vowel settles this before you have read to the end of the word.
                """,
            arabicExample: "يَكْتُبُ · يُكْتَبُ"),
        Tip(
            id: "voice-collapses-in-writing", category: .voice,
            trigger: .readingsInOneTense(.severalRight),
            english: """
                This word is written the same in both voices, so both answers are right and both had to be \
                selected. It happens where the vowel that would tell them apart has been swallowed — by an \
                idghām, or by a dropped ʿayn.
                """,
            arabicExample: nil),

        // MARK: Who the doer can be

        Tip(
            id: "two-tense-doer-row-takes-both", category: .doer,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        Tip(
            id: "taa-serves-hiya-and-anta", category: .doer,
            trigger: .confused(.pronounSlot(.p3fs), .pronounSlot(.p2ms)),
            english: """
                The تـ prefix serves هِيَ and أَنْتَ alike — one written form, two pronouns, both correct. Where \
                that happens, every matching pronoun has to be selected.
                """,
            arabicExample: "تَكْتُبُ"),
        Tip(
            id: "dual-is-alif-plus-nun", category: .doer,
            trigger: .touches([.pronounSlot(.p3md), .pronounSlot(.p3fd), .pronounSlot(.p2md), .pronounSlot(.p2fd)]),
            english: """
                A dual is ا + ن in the muḍāriʿ and ا alone in the māḍī. The alif carries the number; the nūn \
                carries the iʿrāb, and drops in naṣb and jazm.
                """,
            arabicExample: "يَكْتُبَانِ · كَتَبَا"),
        Tip(
            id: "nun-al-niswa", category: .doer,
            trigger: .touches([.pronounSlot(.p3fp), .pronounSlot(.p2fp)]),
            english: """
                A نَ on the end is nūn al-niswa. It makes the muḍāriʿ mabnī: naṣb and jazm cannot move it, so \
                one form serves all three iʿrāb states.
                """,
            arabicExample: "يَكْتُبْنَ"),
        Tip(
            id: "select-every-matching-pronoun", category: .doer,
            trigger: .severalRightFewerPicked,
            english: """
                Several pronouns share this written form, and all of them count. Picking one of a set is not the \
                same as picking the set — the ambiguity is what the question is testing.
                """,
            arabicExample: nil),
        Tip(
            id: "read-both-ends-of-the-word", category: .doer,
            trigger: .always,
            english: """
                Work the two ends and ignore the middle: in a muḍāriʿ the PREFIX gives the person and the SUFFIX \
                gives number and gender. In a māḍī there is no prefix, so the suffix carries all three.
                """,
            arabicExample: "تَكْتُبُونَ"),

        // MARK: Iʿrāb

        Tip(
            id: "two-tense-irab-row-takes-both", category: .mood,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        Tip(
            id: "lam-is-jussive-in-form-past-in-meaning", category: .mood,
            trigger: .wanted(.irabState(.jazm)),
            english: """
                لَمْ is jussive in FORM and past in MEANING — “he did not write”, not “he does not write”. The \
                shape says jazm while the sense says māḍī, and that mismatch is the trap.
                """,
            arabicExample: "لَمْ يَكْتُبْ"),
        Tip(
            id: "raf-keeps-the-nun", category: .mood,
            trigger: .pickedWrongly(.irabState(.raf)),
            english: """
                Rafʿ keeps the nūn — يَكْتُبَانِ، يَكْتُبُونَ، تَكْتُبِينَ — and naṣb and jazm both drop it. So \
                a missing nūn rules rafʿ out, but it does not choose between the other two.
                """,
            arabicExample: nil),
        Tip(
            id: "raf-is-the-default", category: .mood,
            trigger: .missed(.irabState(.raf)),
            english: """
                Rafʿ is the muḍāriʿ’s default — it is what the verb does when nothing governs it. Naṣb and jazm \
                are things done TO it by a particle, so with no particle in front and the nūn still in place, it \
                is marfūʿ.
                """,
            arabicExample: nil),
        Tip(
            id: "nasb-against-jazm-is-the-last-haraka", category: .mood,
            trigger: .confused(.irabState(.nasb), .irabState(.jazm)),
            english: """
                Naṣb and jazm look alike wherever the nūn drops. On the five ṣīghah that show it, the difference \
                is the final ḥaraka alone: fatḥa for naṣb, sukūn for jazm.
                """,
            arabicExample: "لَنْ يَكْتُبَ · لَمْ يَكْتُبْ"),
        // Four cells in ten take no iʿrāb: every māḍī and amr, and nūn al-niswa.
        // This one and the two part-right tips below stay off a two-tense row: أُكْتِبَ's row wants
        // mabnī for its past and manṣūb for its present.
        Tip(
            id: "mabni-takes-no-irab", category: .mood,
            trigger: .readingsInOneTense(.missed(.irabState(.mabni))),
            english: """
                This word is mabnī: its ending is fixed and no particle in front of it can change it. Only the \
                muḍāriʿ is muʿrab — a māḍī and an amr never are — so before choosing between rafʿ, naṣb and \
                jazm, check that the word can be inflected at all.
                """,
            arabicExample: "نَصَرَ · اُنْصُرْ"),
        // The one place a muḍāriʿ is mabnī, so the rule "the muḍāriʿ is muʿrab" has
        // exactly this exception.
        Tip(
            id: "nun-al-niswa-is-mabni", category: .mood,
            trigger: .wantedOnSlots(.irabState(.mabni), [.p3fp, .p2fp]),
            english: #"""
                Nūn al-niswa fixes the ending: يَكْتُبْنَ is the same after لَنْ and لَمْ as it is on its own. \#
                It is the one place a muḍāriʿ is mabnī, and it is why "muḍāriʿ ⇒ muʿrab" is a rule with an \#
                exception rather than a definition.
                """#,
            arabicExample: "يَكْتُبْنَ · لَنْ يَكْتُبْنَ · لَمْ يَكْتُبْنَ"),
        Tip(
            id: "mudari-is-murab", category: .mood,
            trigger: .pickedWrongly(.irabState(.mabni)),
            english: """
                This one IS inflected. The muḍāriʿ is muʿrab everywhere except nūn al-niswa, so unless the \
                ending is ـْنَ, read the last ḥaraka — or the presence of the nūn — and pick a state.
                """,
            arabicExample: nil),
        // The row answered part right: a wrong state beside the right ones, or a right one left out.
        // CHOICE: these two come after the other iʿrāb tips, so where one of those fires, it is shown first.
        // CHOICE: one row, which also covers a state picked beside mabnī, in its last sentence.
        Tip(
            id: "one-ending-one-irab", category: .mood,
            trigger: .readingsInOneTense(.everyRightPickedAndMore),
            english: """
                An ending names ONE iʿrāb, unless the sign that tells two apart cannot show on it — as when the \
                nūn drops in both naṣb and jazm. Pick only the states the ending can be. Mabnī means none of \
                them, so it is always picked alone.
                """,
            arabicExample: "يَكْتُبُ · لَنْ يَكْتُبَ · لَمْ يَكْتُبْ"),
        // CHOICE: the doer row's trigger, so this also fires on one wrong state picked for a word with two, where
        // two other tips fire first.
        Tip(
            id: "select-every-matching-irab", category: .mood,
            trigger: .readingsInOneTense(.severalRightFewerPicked),
            english: """
                This ending is the same in more than one iʿrāb, so every state it can be is right and each had \
                to be selected. It happens where the sign that would tell them apart cannot show — a nūn dropped \
                in naṣb and jazm alike, an alif that takes no fatḥa, or a doubled letter that cannot rest on a \
                sukūn.
                """,
            arabicExample: "يَنْسَى · لَنْ يَنْسَى"),

        // MARK: Form

        Tip(
            id: "form-is-the-pattern-not-the-root", category: .form,
            trigger: .always,
            english: """
                The form lives in the PATTERN, not in the radicals: كَتَبَ, كَتَّبَ and أَكْتَبَ are the same \
                three letters and three different forms. Read the shadda, the prefix and the long vowels — the \
                root tells you nothing here.
                """,
            arabicExample: "فَعَلَ · فَعَّلَ · أَفْعَلَ"),
        // The two mazīd forms most confused: both make a verb transitive, and both
        // add exactly one thing to the bare stem.
        Tip(
            id: "form-ii-against-iv", category: .form,
            trigger: .confused(.form(.ii), .form(.iv)),
            english: """
                Form II doubles the ʿayn; Form IV puts a hamza in front and leaves the ʿayn alone. Both make a \
                verb transitive, which is why they are confused — but only one of them thickens the middle \
                letter.
                """,
            arabicExample: "عَلَّمَ · أَعْلَمَ"),

        // MARK: Pick the derivative

        Tip(
            id: "derived-pick-one-vowel-apart", category: .derivedPick,
            trigger: .sameLettersOtherVowels,
            english: """
                Those two words have the same letters and differ by a single vowel: kasra before the last letter \
                for the DOER, fatḥa for the DONE-TO. That vowel is the entire question.
                """,
            arabicExample: "مُسْتَخْرِج · مُسْتَخْرَج"),
        Tip(
            id: "derived-pick-prefix-first", category: .derivedPick,
            trigger: .always,
            english: """
                Sort by the prefix first: in every mazīd form both participles open with مُـ and the maṣdar does \
                not. Then the vowel before the last letter separates the two participles.
                """,
            arabicExample: nil),

        // MARK: Which derivative it is

        Tip(
            id: "fail-against-maful-is-one-vowel", category: .derivedKind,
            trigger: .confused(.derivedNounType(.ismFail), .derivedNounType(.ismMaful)),
            english: """
                Ism fāʿil takes a KASRA before the last letter and ism mafʿūl a FATḤA. Nothing else in the two \
                words differs, so that one mark is the whole answer.
                """,
            arabicExample: "مُكْرِم · مُكْرَم"),
        Tip(
            id: "masdar-names-the-act", category: .derivedKind,
            trigger: .touches([.derivedNounType(.masdar)]),
            english: """
                A maṣdar names the ACT itself; the two participles name a doer or a done-to. In the mazīd forms \
                that shows on the front of the word — the participles open with مُـ and the maṣdar does not.
                """,
            arabicExample: nil),

        // MARK: Which form it is from

        Tip(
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
        Tip(
            id: "produce-final-haraka-is-the-irab", category: .produce,
            trigger: .divergesAtLastLetter,
            english: """
                One ḥaraka off, and it was the last one — which is the iʿrāb, and the part the question is \
                really asking for. Marfūʿ ḍamma, manṣūb fatḥa, majzūm sukūn.
                """,
            arabicExample: nil),
        Tip(
            id: "produce-letters-right-vowels-wrong", category: .produce,
            trigger: .sameLettersOtherVowels,
            english: """
                The letters are right and the vowels are not. Take the chips in order: the form and voice set \
                the prefix vowel, the bāb sets the ʿayn’s, and the iʿrāb sets the last one.
                """,
            arabicExample: nil),
        Tip(
            id: "produce-check-the-form-first", category: .produce,
            trigger: .otherLetters,
            english: """
                The consonants themselves are off, so this is a wrong shape rather than a wrong vowel. Build the \
                form first — its prefix, its doubled ʿayn, its infixed tāʾ — and only then pour the root into \
                it.
                """,
            arabicExample: nil),

        // MARK: Pick the verb from its meaning

        Tip(
            id: "the-particle-names-the-irab", category: .fromMeaning,
            trigger: .drawnInMoods([.nasb, .jazm]),
            english: """
                The English carries the particle, and the particle names the iʿrāb: “will not” governs naṣb, \
                “did not” governs jazm. Read the negation before you read the verb.
                """,
            arabicExample: "لَنْ يَكْتُبَ · لَمْ يَكْتُبْ"),
        Tip(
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
