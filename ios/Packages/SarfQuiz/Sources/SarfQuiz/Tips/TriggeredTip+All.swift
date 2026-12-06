// The recognition tips, one row each: the category, the trigger, and the rule in English with its Arabic example.

extension TriggeredTip {
    /// Every tip, grouped by category: the parse rows' here, then the question
    /// kinds' from TriggeredTip+QuestionKinds. Within a category the rows are in the
    /// order the sheet shows them, the first two that fire.
    ///
    ///     tense   missed(.tense(.mudari))   "Every muḍāriʿ opens with one of أ ن ي ت, …"   أَنَيْتُ
    ///
    /// Adding a tip is adding a row.
    ///
    /// Used by: Tip.fitting(_:in:), Tip.all, and the tests that check the table.
    static let all: [TriggeredTip] = [
        // MARK: Tense

        TriggeredTip(
            id: "mudari-prefix-letters", category: .tense,
            trigger: .missed(.tense(.mudari)),
            english: """
                Every muḍāriʿ opens with one of أ ن ي ت, and the four are remembered as one word. A verb \
                starting with any other letter cannot be a muḍāriʿ, whatever else it looks like.
                """,
            arabicExample: "أَنَيْتُ"),
        TriggeredTip(
            id: "madi-carries-its-pronoun-behind", category: .tense,
            trigger: .missed(.tense(.madi)),
            english: """
                A māḍī carries its pronoun BEHIND it as a suffix — كَتَبْتُ، كَتَبُوا — and never takes a \
                prefix. A muḍāriʿ carries it in front.
                """,
            arabicExample: nil),
        TriggeredTip(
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
        TriggeredTip(
            id: "two-tense-voice-row-takes-both", category: .voice,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        // A tip below whose trigger is readingsInOneTense gives one tense's reason, so it stays off a
        // two-tense row: أُكْتِبَ's maʿrūf reading is the present, and its majhūl the past.
        // CHOICE: the Forms II–IV tip fires either way round, and leads, since in those forms the prefix
        // tells the voices nothing. The forms where both voices open on a ḍamma: يُكْتِبُ · يُكْتَبُ.
        TriggeredTip(
            id: "forms-ii-to-iv-damma-in-both-voices", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms([.ii, .iii, .iv],
                                                       .confusedOnTense(.mudari, .voice(.malum), .voice(.majhul)))),
            english: """
                In Forms II–IV both voices take a ḍamma on the prefix; the vowel before the last letter tells \
                them apart: a kasra in the maʿlūm, a fatḥa in the majhūl.
                """,
            arabicExample: "يُكْتِبُ · يُكْتَبُ"),
        TriggeredTip(
            id: "majhul-mudari-shows-twice", category: .voice,
            trigger: .readingsInOneTense(.pickedOnTense(.mudari, picked: .voice(.malum), wanted: .voice(.majhul))),
            english: """
                A majhūl muḍāriʿ marks itself twice — a ḍamma on the أ ن ي ت prefix, and a fatḥa on the letter \
                before the last. Check both ends of the word, not just one.
                """,
            arabicExample: "يُكْتَبُ · يَكْتُبُ"),
        // This tip and the next keep to a past whose voices carry the marks they name: not قِيلَ, مُدَّ or
        // رُمُوا, which the hollow and doubled tips below answer.
        TriggeredTip(
            id: "majhul-madi-first-and-last", category: .voice,
            trigger: .drawnWithPastVoiceSigns(
                [.dammaFirstKasraBeforeLast],
                .pickedOnTense(.madi, picked: .voice(.malum), wanted: .voice(.majhul))),
            english: """
                A majhūl māḍī takes a ḍamma on the first letter and a kasra before the last. Both marks move \
                together, so either one confirms it.
                """,
            arabicExample: "كُتِبَ · كَتَبَ"),
        // The forms whose maʿrūf māḍī opens on a fatḥa: كَتَبَ · أَكْتَبَ · تَكَاتَبَ.
        TriggeredTip(
            id: "malum-madi-opens-on-a-fatha", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms(
                [.i, .ii, .iii, .iv, .v, .vi],
                .drawnWithPastVoiceSigns(
                    [.dammaFirstKasraBeforeLast],
                    .pickedOnTense(.madi, picked: .voice(.majhul), wanted: .voice(.malum))))),
            english: """
                A maʿlūm māḍī opens on a fatḥa. The majhūl’s ḍamma-then-kasra shows on the very first letter, so \
                this one is decided before the ending.
                """,
            arabicExample: "كَتَبَ · كُتِبَ"),
        // The forms whose maʿrūf māḍī opens on a kasra: اِكْتَتَبَ · اِسْتَكْتَبَ.
        TriggeredTip(
            id: "forms-vii-to-x-past-opens-on-a-kasra", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms(
                [.vii, .viii, .ix, .x],
                .pickedOnTense(.madi, picked: .voice(.majhul), wanted: .voice(.malum)))),
            english: "In Forms VII–X the first vowel decides: a maʿlūm māḍī opens on a kasra, its majhūl on a ḍamma.",
            arabicExample: "اِكْتَتَبَ · اُكْتُتِبَ"),
        // Only where the voices are spelled apart: بِعْتُ is both, and the row takes both.
        TriggeredTip(
            id: "hollow-past-first-vowel-decides", category: .voice,
            trigger: .readingsInOneTense(.drawnWithPastVoiceSigns(
                [.hollowFirstVowel],
                .oneKeyRight(.confused(.voice(.malum), .voice(.majhul))))),
            english: """
                In a hollow verb the first vowel decides: the majhūl opens on a kasra, the maʿlūm on a fatḥa or a \
                ḍamma.
                """,
            arabicExample: "قَالَ · قِيلَ"),
        // CHOICE: Forms I–VI, where the maʿrūf opens on a fatḥa: اُمْتُدَّ (VIII) also turns its tāʾ's fatḥa to a
        // ḍamma.
        TriggeredTip(
            id: "doubled-past-damma-is-the-one-sign", category: .voice,
            trigger: .readingsInOneTense(.drawnInForms(
                [.i, .ii, .iii, .iv, .v, .vi],
                .drawnWithPastVoiceSigns([.doubledKasraInShadda], .confused(.voice(.malum), .voice(.majhul))))),
            english: """
                In a doubled verb the kasra hides in the shadda, so the ḍamma on the first letter is the majhūl's \
                one sign.
                """,
            arabicExample: "مَدَّ · مُدَّ"),
        // The forms whose maʿrūf muḍāriʿ opens on a fatḥa: يَكْتُبُ · يَتَفَعَّلُ · يَسْتَفْعِلُ.
        TriggeredTip(
            id: "malum-prefix-is-fatha", category: .voice,
            trigger: .drawnInForms([.i, .v, .vi, .vii, .viii, .ix, .x],
                                   .pickedOnTense(.mudari, picked: .voice(.majhul), wanted: .voice(.malum))),
            english: """
                A maʿlūm muḍāriʿ takes a FATḤA on its prefix; the ḍamma there belongs to the majhūl. The prefix \
                vowel settles this before you have read to the end of the word.
                """,
            arabicExample: "يَكْتُبُ · يُكْتَبُ"),
        TriggeredTip(
            id: "voice-collapses-in-writing", category: .voice,
            trigger: .readingsInOneTense(.severalRight),
            english: """
                This word is written the same in both voices, so both answers are right and both had to be \
                selected. It happens where the vowel that would tell them apart has been swallowed — by an \
                idghām, or by a dropped ʿayn.
                """,
            arabicExample: nil),

        // MARK: Who the doer can be

        // CHOICE: the Gender, Person and Number rows have no tips, so a miss on one
        // shows none: a tip follows only the verdicts of its own category.
        // FUTURE FIX, tips for Gender, Person and Number: read-both-ends-of-the-word,
        // dual-is-alif-plus-nun and the two-tense tip would each serve them, as rows
        // of their own categories once the owner words them.
        TriggeredTip(
            id: "two-tense-doer-row-takes-both", category: .doer,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        TriggeredTip(
            id: "taa-serves-hiya-and-anta", category: .doer,
            trigger: .confused(.pronounSlot(.p3fs), .pronounSlot(.p2ms)),
            english: """
                The تـ prefix serves هِيَ and أَنْتَ alike — one written form, two pronouns, both correct. Where \
                that happens, every matching pronoun has to be selected.
                """,
            arabicExample: "تَكْتُبُ"),
        TriggeredTip(
            id: "dual-is-alif-plus-nun", category: .doer,
            trigger: .touches([.pronounSlot(.p3md), .pronounSlot(.p3fd), .pronounSlot(.p2md), .pronounSlot(.p2fd)]),
            english: """
                A dual is ا + ن in the muḍāriʿ and ا alone in the māḍī. The alif carries the number; the nūn \
                carries the iʿrāb, and drops in naṣb and jazm.
                """,
            arabicExample: "يَكْتُبَانِ · كَتَبَا"),
        TriggeredTip(
            id: "nun-al-niswa", category: .doer,
            trigger: .touches([.pronounSlot(.p3fp), .pronounSlot(.p2fp)]),
            english: """
                A نَ on the end is nūn al-niswa. It makes the muḍāriʿ mabnī: naṣb and jazm cannot move it, so \
                one form serves all three iʿrāb states.
                """,
            arabicExample: "يَكْتُبْنَ"),
        TriggeredTip(
            id: "select-every-matching-pronoun", category: .doer,
            trigger: .severalRightFewerPicked,
            english: """
                Several pronouns share this written form, and all of them count. Picking one of a set is not the \
                same as picking the set — the ambiguity is what the question is testing.
                """,
            arabicExample: nil),
        TriggeredTip(
            id: "read-both-ends-of-the-word", category: .doer,
            trigger: .always,
            english: """
                Work the two ends and ignore the middle: in a muḍāriʿ the PREFIX gives the person and the SUFFIX \
                gives number and gender. In a māḍī there is no prefix, so the suffix carries all three.
                """,
            arabicExample: "تَكْتُبُونَ"),

        // MARK: Iʿrāb

        TriggeredTip(
            id: "two-tense-irab-row-takes-both", category: .mood,
            trigger: .readingsSpanTwoTenses,
            english: "These letters spell a word in another tense too, so this row takes what BOTH readings need.",
            arabicExample: "أُكْتِبَ · لَنْ أُكْتِبَ"),
        TriggeredTip(
            id: "lam-is-jussive-in-form-past-in-meaning", category: .mood,
            trigger: .wanted(.irabState(.jazm)),
            english: """
                لَمْ is jussive in FORM and past in MEANING — “he did not write”, not “he does not write”. The \
                shape says jazm while the sense says māḍī, and that mismatch is the trap.
                """,
            arabicExample: "لَمْ يَكْتُبْ"),
        TriggeredTip(
            id: "raf-keeps-the-nun", category: .mood,
            trigger: .pickedWrongly(.irabState(.raf)),
            english: """
                Rafʿ keeps the nūn — يَكْتُبَانِ، يَكْتُبُونَ، تَكْتُبِينَ — and naṣb and jazm both drop it. So \
                a missing nūn rules rafʿ out, but it does not choose between the other two.
                """,
            arabicExample: nil),
        TriggeredTip(
            id: "raf-is-the-default", category: .mood,
            trigger: .missed(.irabState(.raf)),
            english: """
                Rafʿ is the muḍāriʿ’s default — it is what the verb does when nothing governs it. Naṣb and jazm \
                are things done TO it by a particle, so with no particle in front and the nūn still in place, it \
                is marfūʿ.
                """,
            arabicExample: nil),
        TriggeredTip(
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
        TriggeredTip(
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
        TriggeredTip(
            id: "nun-al-niswa-is-mabni", category: .mood,
            trigger: .wantedOnSlots(.irabState(.mabni), [.p3fp, .p2fp]),
            english: #"""
                Nūn al-niswa fixes the ending: يَكْتُبْنَ is the same after لَنْ and لَمْ as it is on its own. \#
                It is the one place a muḍāriʿ is mabnī, and it is why "muḍāriʿ ⇒ muʿrab" is a rule with an \#
                exception rather than a definition.
                """#,
            arabicExample: "يَكْتُبْنَ · لَنْ يَكْتُبْنَ · لَمْ يَكْتُبْنَ"),
        TriggeredTip(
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
        TriggeredTip(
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
        TriggeredTip(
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

        TriggeredTip(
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
        TriggeredTip(
            id: "form-ii-against-iv", category: .form,
            trigger: .confused(.form(.ii), .form(.iv)),
            english: """
                Form II doubles the ʿayn; Form IV puts a hamza in front and leaves the ʿayn alone. Both make a \
                verb transitive, which is why they are confused — but only one of them thickens the middle \
                letter.
                """,
            arabicExample: "عَلَّمَ · أَعْلَمَ"),
    ] + questionKindTips
}
