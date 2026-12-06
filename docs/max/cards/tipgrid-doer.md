# tipgrid-doer · the doer row's tips, and the Gender, Person and Number rows'

*Branch `u/tipgrid-doer` · base `26c22b58` (`u/tipgrid-base`) · kind: Logic (SarfQuiz only) · merged at `<commit>` (I
fill this in at merge)*

## Needs the owner

1. **Every sentence below is a draft.** The signs are all written as "The ending ـتِ is أَنْتِ", after your "a ي ن on
   the end is the أَنْتِ ending". I wrote "the ending" and not "on the end" because of roots that end in ت or ن:
   فَاتَا is هُمَا (the ت is the root's), and أَذِنَّا is نَحْنُ. "On the end" would be false for them.
2. **Nāqiṣ cells, as the engine writes them** (checked on every lexicon word):
   - Muḍāriʿ marfūʿ, root ending in ي: أَنْتِ and أَنْتُنَّ are written the same in all 112 words, every form, both
     voices (تَرْمِينَ). The yāʾī cells for أَنْتِ and أَنْتُنَّ say so.
   - Root ending in و: Form I maʿrūf marfūʿ has أَنْتُمْ = أَنْتُنَّ (تَدْعُونَ) and هُمْ = هُنَّ (يَدْعُونَ), and أَنْتِ
     apart (تَدْعِينَ). But the majhūl and Forms II–X have أَنْتِ = أَنْتُنَّ (تُدْعَيْنَ, تُسَمِّينَ), like yāʾī. So the
     wāwī cells cannot say either share in a sentence about the verb type. Those shares are said only by the
     written-the-same tips, which open "Here …", and only on a word where the row marked both.
   - In the naṣb and jazm the two never share (تَرْمِي · تَرْمِينَ).
3. **Wāwī dual and plural look alike in the naṣb and the past**: يَدْعُوَا is هُمَا, يَدْعُوا is هُمْ; دَعَوَا · دَعَوْا.
   The māḍī has a nāqiṣ dual tip that names the و before ـَا. The muḍāriʿ and amr use the general dual tip, which is
   true but does not point at the fatḥa on the و. Want a nāqiṣ dual tip there too?
4. **Which pronoun's sign is shown** when several are right and a wrong one was picked: the first right pronoun, in
   chart order, that was left out. On تَرْمِينَ that is أَنْتِ, whose yāʾī tip names أَنْتُنَّ too. On يَدْعُونَ it is
   هُمْ, whose tip does not mention هُنَّ.
5. **Gender in the 1st person is none** (كَتَبْتُ, أَكْتُبُ), as the brief said. 7,217 lexicon words reach those cells.
6. **Gender reuses two doer tips**: on يَدْعُونَ and تَدْعُونَ, the Gender row's "it was feminine" (or masculine) cell
   gives doer-same-hum-hunna or doer-same-antum-antunna. Those are the only words that reach those cells.
7. **Hamzated أَنَا**: آخُذُ (21 words). The doer's hamzated cell and the Person tip both say "Before the root's hamza
   it is written آ".
8. **The Number row never spans two tenses** in the lexicon (each pair of readings has one number), so its report
   leaves the two-tense tip out. The lookup still checks it first.
9. **`TipMistake` gained two readings** (`wasRight`, `pickedWrongly`), in its own commit, `wiring: tipgrid-doer`.

## What was built

| File | What it is |
|---|---|
| `Tips/TipMistake.swift` | Two new readings: a key was right; a key was picked and not right. (wiring commit) |
| `Tips/Tables/DoerTips.swift` | The two-tense tip and the doer lookup: two tenses, then written the same, then the it-was grid. |
| `Tips/Tables/DoerTips+WrittenTheSame.swift` | Seven tips, keyed by verb type and the set of pronouns the row marked right. |
| `Tips/Tables/DoerTips+ItWasInMadi.swift`, `+ItWasInMudari.swift`, `+ItWasInAmr.swift` | The sign of each pronoun, by verb type: 14, 14 and 6 rows by 11 verb types. |
| `Tips/Tables/GenderTips.swift` | Ten tips; a grid of gender by tense, each cell split by the word's pronoun. |
| `Tips/Tables/PersonTips.swift`, `NumberTips.swift` | Seven and nine tips; a grid of the value it was by tense. |
| `Tests/…/DoerReading.swift` | A word's right pronouns on a card holding every chart. |
| `Tests/…/DoerTipReport.swift`, `Gender…`, `Person…`, `Number…TipReport.swift` | The four reports. |
| `Tests/…/DoerTipGridTests.swift` and three more | Cell check, report current, every tip given, every example a real word. |
| `Tests/…/TipExamples.swift` | Finds example words the engine does not write. |
| `Tests/…/DoerTipCards.swift`, `DoerTipsTests.swift` and three more | Real cards, either doer style, read through `Tip.answering` and `forEachMissedRow`. |
| `docs/tips/doer.md`, `gender.md`, `person.md`, `number.md` | Generated. |

Nothing public was added. The lookups are reached through `Tip.cell(for:)`, as before.

## Every tip worded

Word counts are from the reports. A doer word with several right pronouns lands twice (see the report's header).

| id | Sentence | Example | Cells | Words |
|---|---|---|---|---|
| `doer-two-tenses` | These letters also spell a word in another tense, so the row takes the doer of both readings. | تَكَاتَبُوا | Before any grid, on the doer, Gender, Person and Number rows. | 1,300 |
| `doer-same-hiya-anta` | In the muḍāriʿ, هِيَ and أَنْتَ are written the same: the prefix تـ with no ending. Both are right. | تَكْتُبُ | Written the same: هِيَ, أَنْتَ. | 5,478 |
| `doer-same-huma-antuma` | In the muḍāriʿ, هُمَا (f) and أَنْتُمَا are written the same: the prefix تـ with the dual ending. All three are right. | تَكْتُبَانِ | هُمَا (f), both أَنْتُمَا. | 8,217 |
| `doer-same-antuma` | أَنْتُمَا is one word for two men or two women. Both are right. | كَتَبْتُمَا · اُكْتُبَا | both أَنْتُمَا (past, amr). | 2,658 |
| `doer-same-anti-antunna-yai` | In a defective verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are written the same. Both are right. | تَرْمِينَ | yāʾī: أَنْتِ, أَنْتُنَّ. | 224 |
| `doer-same-anti-antunna` | Here أَنْتِ and أَنْتُنَّ are written the same: ـينَ is the أَنْتِ ending, and ي then ـنَ is the root's last letter with the أَنْتُنَّ ending. Both are right. | تُدْعَيْنَ | wāwī: أَنْتِ, أَنْتُنَّ. | 152 |
| `doer-same-antum-antunna` | Here أَنْتُمْ and أَنْتُنَّ are written the same: ـونَ is the أَنْتُمْ ending, and و then ـنَ is the root's last letter with the أَنْتُنَّ ending. Both are right. | تَدْعُونَ | wāwī: أَنْتُمْ, أَنْتُنَّ. Gender: تَدْعُونَ. | 24 |
| `doer-same-hum-hunna` | Here هُمْ and هُنَّ are written the same: ـونَ is the هُمْ ending, and و then ـنَ is the root's last letter with the هُنَّ ending. Both are right. | يَدْعُونَ | wāwī: هُمْ, هُنَّ. Gender: يَدْعُونَ. | 24 |
| `doer-madi-huwa` | A māḍī with no ending is هُوَ. | كَتَبَ | Māḍī هُوَ, all but nāqiṣ. | 618 |
| `doer-madi-huwa-defective` | In a defective verb, هُوَ has no ending. The ا, ى or ي on the end stands for the root's last letter. | دَعَا · رَمَى | Māḍī هُوَ, nāqiṣ. | 187 |
| `doer-madi-huma` | The ending ـَا is هُمَا. | كَتَبَا | Māḍī هُمَا, all but nāqiṣ. | 587 |
| `doer-madi-huma-defective` | In a defective verb, هُمَا has a و or ي before the ending ـَا. | دَعَوَا · دَعَا | Māḍī هُمَا, nāqiṣ. | 169 |
| `doer-madi-hum` | The ending ـوا is هُمْ. | كَتَبُوا | Māḍī هُمْ. | 756 |
| `doer-madi-hiya` | The ending ـَتْ is هِيَ. | كَتَبَتْ | Māḍī هِيَ. | 913 |
| `doer-madi-huma-feminine` | The ending ـَتَا is هُمَا (f). | كَتَبَتَا | Māḍī هُمَا (f). | 913 |
| `doer-madi-hunna` | The ending ـنَ is هُنَّ. | كَتَبْنَ | Māḍī هُنَّ. | 769 |
| `doer-madi-anta` | The ending ـتَ is أَنْتَ. | كَتَبْتَ | Māḍī أَنْتَ. | 913 |
| `doer-madi-antuma` | The ending ـتُمَا is أَنْتُمَا, for two men or two women. | كَتَبْتُمَا | Māḍī أَنْتُمَا, both. | 1,826 |
| `doer-madi-antum` | The ending ـتُم is أَنْتُمْ. | كَتَبْتُم | Māḍī أَنْتُمْ. | 913 |
| `doer-madi-anti` | The ending ـتِ is أَنْتِ. | كَتَبْتِ | Māḍī أَنْتِ. | 913 |
| `doer-madi-antunna` | The ending ـتُنَّ is أَنْتُنَّ. | كَتَبْتُنَّ | Māḍī أَنْتُنَّ. | 913 |
| `doer-madi-ana` | The ending ـتُ is أَنَا. | كَتَبْتُ | Māḍī أَنَا. | 913 |
| `doer-madi-nahnu` | The ending ـنَا is نَحْنُ. | كَتَبْنَا | Māḍī نَحْنُ. | 913 |
| `doer-mudari-huwa` | The prefix يـ with no ending is هُوَ. | يَكْتُبُ | Muḍāriʿ هُوَ, all but nāqiṣ. | 2,139 |
| `doer-mudari-huwa-defective` | In a defective verb, the prefix يـ with no ending is هُوَ. A و, ي or ى on the end stands for the root's last letter. | يَدْعُو · يَرْمِي | Muḍāriʿ هُوَ, nāqiṣ. | 600 |
| `doer-mudari-huma` | The prefix يـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا. | يَكْتُبَانِ · لَنْ يَكْتُبَا | Muḍāriʿ هُمَا. | 2,739 |
| `doer-mudari-hum` | The prefix يـ with the ending ـونَ, or ـوا once the nūn drops, is هُمْ. | يَكْتُبُونَ · لَنْ يَكْتُبُوا | Muḍāriʿ هُمْ. | 2,751 |
| `doer-mudari-hiya-or-anta` | The prefix تـ with no ending is هِيَ or أَنْتَ. | تَكْتُبُ | Muḍāriʿ هِيَ and أَنْتَ, all but nāqiṣ. | 4,278 |
| `doer-mudari-hiya-or-anta-defective` | In a defective verb, the prefix تـ with no ending is هِيَ or أَنْتَ. A و, ي or ى on the end stands for the root's last letter. | تَدْعُو · تَرْمِي | The same, nāqiṣ. | 1,200 |
| `doer-mudari-huma-feminine-or-antuma` | The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا. | تَكْتُبَانِ · لَنْ تَكْتُبَا | Muḍāriʿ هُمَا (f), both أَنْتُمَا. | 8,217 |
| `doer-mudari-hunna` | The prefix يـ with the ending ـْنَ is هُنَّ. | يَكْتُبْنَ | Muḍāriʿ هُنَّ, all but nāqiṣ. | 2,139 |
| `doer-mudari-hunna-defective` | In a defective verb, هُنَّ is the prefix يـ, then the root's last letter as و or ي, then ـنَ. | يَدْعُونَ · يَرْمِينَ | Muḍāriʿ هُنَّ, nāqiṣ. | 588 |
| `doer-mudari-antum` | The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is أَنْتُمْ. | تَكْتُبُونَ · لَنْ تَكْتُبُوا | Muḍāriʿ أَنْتُمْ. | 2,751 |
| `doer-mudari-anti` | The prefix تـ with the ending ـينَ, or ـي once the nūn drops, is أَنْتِ. | تَكْتُبِينَ · لَنْ تَكْتُبِي | Muḍāriʿ أَنْتِ, all but nāqiṣ yāʾī. | 2,479 |
| `doer-mudari-anti-defective-yai` | In a defective verb whose root ends in ي, the marfūʿ أَنْتِ and أَنْتُنَّ are both the prefix تـ with ـينَ. Once the nūn drops, ـي alone is أَنْتِ. | تَرْمِينَ · لَنْ تَرْمِي | Muḍāriʿ أَنْتِ, nāqiṣ yāʾī. | 448 |
| `doer-mudari-antunna` | The prefix تـ with the ending ـْنَ is أَنْتُنَّ. | تَكْتُبْنَ | Muḍāriʿ أَنْتُنَّ, all but nāqiṣ. | 2,139 |
| `doer-mudari-antunna-defective` | In a defective verb, أَنْتُنَّ is the prefix تـ, then the root's last letter as و or ي, then ـنَ. | تَدْعُونَ · تُدْعَيْنَ | Muḍāriʿ أَنْتُنَّ, nāqiṣ wāwī. | 176 |
| `doer-mudari-antunna-defective-yai` | In a defective verb whose root ends in ي, أَنْتُنَّ is the prefix تـ, the root's ي, then ـنَ. The marfūʿ أَنْتِ is written the same. | تَرْمِينَ | Muḍāriʿ أَنْتُنَّ, nāqiṣ yāʾī. | 224 |
| `doer-mudari-ana` | The prefix أ is أَنَا. | أَكْتُبُ | Muḍāriʿ أَنَا, all but mahmūz. | 2,477 |
| `doer-mudari-ana-hamzated` | The prefix أ is أَنَا. Before the root's hamza it is written آ. | آخُذُ · أَكْتُبُ | Muḍāriʿ أَنَا, mahmūz. | 175 |
| `doer-mudari-nahnu` | The prefix نـ is نَحْنُ. | نَكْتُبُ | Muḍāriʿ نَحْنُ. | 2,739 |
| `doer-amr-anta` | An amr with no ending is أَنْتَ. | اُكْتُبْ | Amr أَنْتَ. | 539 |
| `doer-amr-antuma` | The ending ـَا is أَنْتُمَا, for two men or two women. | اُكْتُبَا | Amr أَنْتُمَا, both. | 832 |
| `doer-amr-antum` | The ending ـوا is أَنْتُمْ. | اُكْتُبُوا | Amr أَنْتُمْ. | 416 |
| `doer-amr-anti` | The ending ـي is أَنْتِ. | اُكْتُبِي | Amr أَنْتِ. | 573 |
| `doer-amr-antunna` | The ending ـْنَ is أَنْتُنَّ. | اُكْتُبْنَ | Amr أَنْتُنَّ, all but nāqiṣ. | 333 |
| `doer-amr-antunna-defective` | In a defective verb, أَنْتُنَّ ends in the root's last letter as و or ي, then ـنَ. | اُدْعُونَ · اِرْمِينَ | Amr أَنْتُنَّ, nāqiṣ. | 98 |
| `gender-masculine-madi` | A māḍī with no ending is masculine, and so is one ending in ـَا, ـوا, ـتَ or ـتُم. | كَتَبَ · كَتَبْتَ | Masculine, māḍī: هُوَ, هُمَا, هُمْ, أَنْتَ, أَنْتُمْ. | 4,334 |
| `gender-feminine-madi` | The endings ـَتْ, ـَتَا, ـنَ, ـتِ and ـتُنَّ are feminine. | كَتَبَتْ · كَتَبْتِ | Feminine, māḍī: the five feminine pronouns. | 4,565 |
| `gender-antuma-both` | أَنْتُمَا is said to two men or two women, so both genders are right. | كَتَبْتُمَا | Both أَنْتُمَا, past and amr, either gender. | 5,316 |
| `gender-hiya-anta-both` | The prefix تـ with no ending is هِيَ or أَنْتَ, so both genders are right. | تَكْتُبُ | Muḍāriʿ هِيَ, أَنْتَ, either gender. | 10,956 |
| `gender-huma-antuma-both` | The prefix تـ with the ending ـَانِ, or ـَا once the nūn drops, is هُمَا (f) or أَنْتُمَا, so both genders are right. | تَكْتُبَانِ | Muḍāriʿ هُمَا (f), أَنْتُمَا, either gender. | 16,434 |
| `gender-prefix-ya-masculine` | The prefix يـ is masculine, unless the word ends in ـْنَ for هُنَّ. | يَكْتُبُونَ · يَكْتُبْنَ | Masculine, muḍāriʿ هُوَ, هُمَا, هُمْ. | 8,217 |
| `gender-antum-masculine` | The prefix تـ with the ending ـونَ, or ـوا once the nūn drops, is masculine: أَنْتُمْ. | تَكْتُبُونَ | Masculine, muḍāriʿ أَنْتُمْ. | 2,739 |
| `gender-feminine-mudari` | The endings ـينَ, or ـي once the nūn drops, and ـْنَ are feminine. | تَكْتُبِينَ · يَكْتُبْنَ | Feminine, muḍāriʿ هُنَّ, أَنْتِ, أَنْتُنَّ. | 8,217 |
| `gender-masculine-amr` | An amr with no ending is masculine, and so is one ending in ـوا. | اُكْتُبْ · اُكْتُبُوا | Masculine, amr أَنْتَ, أَنْتُمْ. | 1,146 |
| `gender-feminine-amr` | The endings ـي and ـْنَ are feminine. | اُكْتُبِي · اُكْتُبْنَ | Feminine, amr أَنْتِ, أَنْتُنَّ. | 1,146 |
| `person-first-madi` | The endings ـتُ and ـنَا are 1st person. | كَتَبْتُ · كَتَبْنَا | 1st, māḍī. | 1,826 |
| `person-second-madi` | The endings ـتَ, ـتِ, ـتُمَا, ـتُم and ـتُنَّ are 2nd person. | كَتَبْتَ · كَتَبْتُم | 2nd, māḍī. | 5,478 |
| `person-third-madi` | A māḍī with no ending is 3rd person, and so is one ending in ـَا, ـوا, ـَتْ, ـَتَا or ـنَ. | كَتَبَ · كَتَبَتْ | 3rd, māḍī. | 4,912 |
| `person-first-mudari` | The prefixes أ and نـ are 1st person. Before the root's hamza, أ is written آ. | أَكْتُبُ · نَكْتُبُ | 1st, muḍāriʿ. | 5,391 |
| `person-second-mudari` | The prefix تـ is 2nd person. It also opens هِيَ and هُمَا (f). | تَكْتُبُونَ · تَكْتُبُ | 2nd, muḍāriʿ. | 21,912 |
| `person-third-mudari` | The prefix يـ is 3rd person, and so is تـ in هِيَ and هُمَا (f). | يَكْتُبُ · تَكْتُبُ | 3rd, muḍāriʿ. | 24,651 |
| `person-second-amr` | An amr is always 2nd person. | اُكْتُبْ | 2nd, amr. | 2,791 |
| `number-singular-madi` | A māḍī with no ending is singular, and so is one ending in ـَتْ, ـتَ, ـتِ or ـتُ. | كَتَبَ · كَتَبَتْ | Singular, māḍī. | 4,565 |
| `number-dual-madi` | The endings ـَا, ـَتَا and ـتُمَا are dual. | كَتَبَا · كَتَبْتُمَا | Dual, māḍī. | 3,652 |
| `number-plural-madi` | The endings ـوا, ـنَ, ـتُم, ـتُنَّ and ـنَا are plural. | كَتَبُوا · كَتَبْنَا | Plural, māḍī. | 4,565 |
| `number-singular-mudari` | A muḍāriʿ with no ending is singular, and so is one ending in ـينَ, or ـي once the nūn drops. | تَكْتُبُ · تَكْتُبِينَ | Singular, muḍāriʿ. | 13,883 |
| `number-dual-mudari` | The ending ـَانِ, or ـَا once the nūn drops, is dual. | يَكْتُبَانِ · لَنْ يَكْتُبَا | Dual, muḍāriʿ. | 10,956 |
| `number-plural-mudari` | The endings ـونَ, or ـوا once the nūn drops, and ـْنَ are plural, and so is the prefix نـ. | يَكْتُبُونَ · نَكْتُبُ | Plural, muḍāriʿ. | 13,883 |
| `number-singular-amr` | An amr with no ending is singular, and so is one ending in ـي. | اُكْتُبْ · اُكْتُبِي | Singular, amr. | 1,146 |
| `number-dual-amr` | The ending ـَا is dual. | اُكْتُبَا | Dual, amr. | 1,146 |
| `number-plural-amr` | The endings ـوا and ـْنَ are plural. | اُكْتُبُوا · اُكْتُبْنَ | Plural, amr. | 1,146 |

## Cells written as none

- **Lafīf, both types, every doer grid cell**: no engine. The written-the-same table has no lafīf sets.
- **Gender, 1st person, every tense** (كَتَبْتُ, أَكْتُبُ): no sign of gender. 7,217 words.
- **Gender, a pronoun that cannot have the gender** (it was feminine on هُوَ, and so on): no word reaches them.
- **Person, 1st and 3rd in the amr**: the amr has neither.

## Choices to veto

| Choice | Where | The other way |
|---|---|---|
| The written-the-same table is keyed by verb type and the set of pronouns the row marked right. | `DoerTips+WrittenTheSame.swift` | Key it on the drawn pronoun by tense; the shares then also turn on voice, mood and form. |
| Written the same is shown only when nothing wrong was picked. With a wrong pick the sign of a left-out pronoun is shown. | `DoerTips.cell(for:)` | Show written the same whenever one right pronoun is left out. |
| The sign shown is the first right pronoun, in chart order, that was left out, or the first right one when none was. Gender, Person and Number do the same in chip order. | the four lookups | The drawn pronoun's own sign. |
| Gender splits each cell by the word's own pronoun; Person and Number do not. | `GenderTips.swift` | The same split everywhere, or none for Gender. |
| Gender, Person and Number show `doer-two-tenses`. | `DoerTips.swift` | A two-tense tip for each row. |
| A doer word with several right pronouns lands twice in the report. | `DoerTipReport.swift` | One landing per word. |
| `everyExampleIsAnEngineWord` checks each example against the lexicon's words, so `كَتَبْتُم` is spelt as the engine spells it, with no sukūn. | `TipExamples.swift` | No check, and the usual sukūn. |

## Tests run

| Command | Result |
|---|---|
| `swift test --package-path …/SarfQuiz --filter "DoerTip\|GenderTip\|PersonTip\|NumberTip"` | 41 tests in 8 suites, all pass. |
| `AWZAN_WRITE_TIPS=1 swift test … --filter "DoerTipGridTests\|GenderTipGridTests\|PersonTipGridTests\|NumberTipGridTests"` | Wrote the four reports, then reran without the variable: pass. |
| `swift build --package-path …/SarfQuiz` | Builds. |

Before writing any cell I ran a scratch probe over every lexicon word: which pronouns share a spelling, by verb type,
form, voice and mood; and each sign checked against every word of its cells. It is not in the repo.

## Not checked

- The whole SarfQuiz suite, SarfCore and the app. `TipGridTests`, `TipLookupTests` and the old `TipSweepTests` were
  not run.
- Whether the English reads well to a student. Every sentence is a draft.
- The lafīf cells, and made-up roots for (form, verb type) pairs the lexicon lacks.
- The converse of each sign over the whole lexicon (that no other pronoun's word ends that way) was checked by the
  scratch probe, not by a committed test. The roots ending in ت or ن are the known cases, covered by "the ending".

## Leaves for later

None.
