# notes-pronoun: the pronoun matrix's tips, in the owner's way

A pronoun tip now gives the sign of both pronouns, then the reason where the verb does something of its own. See them
with `node ios/Packages/SarfTips/Editor/serve.mjs`, the pronoun matrix.

| | Tips before | Tips now |
|---|---|---|
| Past | 115 | 232 |
| Present | 107 | 165 |
| Command | 17 | 35 |
| All | 239 | 432 |

All 432 are drafts for the owner. Both directions of a pair share a tip. 213 tips kept their id and 26 ids are gone,
their boxes now using the plain tip or a closer one. The plain tips are short and give no reason, because there is none.

## Which squares were split, and why

| Kind of word | What the tip explains | Example |
|---|---|---|
| Ajwaf, Forms I, IV, VII, VIII, X | Two sukūns meet, so the weak letter is dropped | قَالَ · قُلْتَ |
| Ajwaf, majzūm | It is dropped in both, so it tells nothing | لَمْ يَقُلْ · لَمْ يَقُلْنَ |
| Muḍāʿaf, every form but II and V | The ل kalima has a sukūn, so the shadda separates | مَدَّتْ · مَدَدْتَ |
| Nāqiṣ, past | The weak letter is dropped for هُمْ, هِيَ and هُمَا (f), and the رَضِيَ kind keeps its yāʾ | دَعَا · دَعَتْ |
| Nāqiṣ, past majhūl | Only هُمْ drops it | دُعِيَ · دُعُوا |
| Nāqiṣ, present and command | Which of the two dropped it, and which is on its original pattern | يَدْعُونَ · يَدْعُونَ |
| Nāqiṣ wāw, Form I maʿrūf | The look-alike pair is هُمْ with هُنَّ, not أَنْتِ with أَنْتُنَّ | لَنْ يَدْعُوا · لَنْ يَدْعُونَ |
| Forms V and VI, past | The ت at the front is the form's | تَعَلَّمَ · تَعَلَّمْتَ |
| Form IV, هُوَ with أَنَا, past | The hamza at the front is the form's | أَكْرَمَ · أَكْرَمْتُ |
| Mahmūz, present, with أَنَا | The root's hamza is not the prefix | يَأْخُذُ · آخُذُ |

A verb type in a form where nothing is dropped or separated (قَوَّلَ, مَدَّدَ) uses the plain tip. So does the past majhūl of
muḍāʿaf Forms III and VI, which the engine writes separated for every pronoun: رُودِدَ.

The lookup needed no change. In the editor, a grid beside another group now starts level with it, and a verb type with
one tip fills its column.

## How it was checked

Every claim was read off every real word its tip can land on: 709,250 words, 7,155,132 landings, all 432 tips reached.
That covers the endings and prefixes, what is dropped in which of the two, where a shadda separates, the vowel changes,
and that a plain tip is used only where nothing differs. One kind of landing fails, 72 of them, on the four verbs below.
`PronounTipsTests` holds 20 pairs of real words to the tip they get. All 121 Swift tests and all 14 editor tests pass.

## Please look at these

- **"The verb ends just like the pronoun does"** (8 tips) is not from the notes.
- **"The weak letter won't help you in majzūm"** (8 tips) is not from the notes either.
- **The same reason many times.** "Two sukūns can't meet" is in 42 tips and "the shadda has to separate" in 66, one for
  each pair.
- **Loading.** The book took about 50 ms to load in a debug build before and takes about 90 ms now, as the matrix file
  has more boxes.

## Found, not touched

- Four imported verbs have wrong words in the present: مشو and طلو are listed as nāqiṣ wāw (يَمْشِوْنَ, يَطْلِوْنَ), and ضحي
  and سني as nāqiṣ yāʾ (يَضْحُيْنَ, يَسْنُيْنَ). Their look-alike tips are wrong only because the words are.
- Imported nāqiṣ wāw verbs with a kasra on the ع have odd spellings: حمو, خنو, نشو, فتو, حظو (حَمِوَ, يَحْمَا), and نحو (يَنْحَا).
