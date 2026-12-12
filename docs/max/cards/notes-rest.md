# notes-rest: every other tip, explained the owner's way

The tips on doer, gender, person, number, voice, tense, iʿrāb, derived nouns, typed words and from-meaning cards are
rewritten. See them with `node ios/Packages/SarfTips/Editor/serve.mjs`.

| | Tips before | Tips now |
|---|---|---|
| Doer, gender, person, number | 78 | 78 |
| Voice | 7 | 22 |
| Iʿrāb | 15 | 17 |
| Tense | 12 | 13 |
| Typed words | 39 | 50 |
| Derived nouns, from meaning | 28 | 28 |
| **Total** | **179** | **208** |

All are drafts for the owner. No tip went away. The average is 22 words, where it was 15, and the longest is 44.

## The 29 new boxes, and why

| Kind of verb | Where | What it does there | Example |
|---|---|---|---|
| Nāqiṣ | Voice, past | The kasra makes the weak letter a yāʾ, so it's the رَضِيَ chart with a ḍamma at the start | دُعِيَ · دَعَا |
| Nāqiṣ | Voice, present | The majhūl ends in an alif, and so does يَرْضَى | يُدْعَى · يَدْعُو |
| Ajwaf | Voice: Forms IV, VII, VIII and X past, Forms I and X present, Form IV present | The weak letter matches the kasra or fatḥa before it | أُخِيفَ · أَخَافَ |
| Muḍāʿaf | Voice: Forms IV and X past, Forms III and IV present | The ع is stuck in the shadda, so its ḥaraka moves back a letter | أُحِبَّ · أَحَبَّ |
| Muḍāʿaf | Voice, when both voices are spelled the same | The ḥaraka that would tell them apart is lost in the shadda | يُرَادُّ |
| Mithāl | Voice: Form I present, Forms IV and X past | The ḍamma keeps the wāw, and turns a yāʾ into a wāw | يُوعَدُ · يَعِدُ, أُوقِنَ · أَيْقَنَ |
| Forms III and VI | Voice, past | The ḍamma turns the extra alif into a wāw | قُوطِعَ · قَاطَعَ |
| Ajwaf | Iʿrāb, majzūm | Two sukūns meet, so the weak letter drops | يَقُولُ · لَمْ يَقُلْ |
| Form IV | Tense, past and command | Both start with the form's own hamza | أَقْطَعَ · أَقْطِعْ |
| Nāqiṣ | Typed past, هُمْ and هِيَ | The weak letter drops before the ending | دَعَوْا, دَعَتْ |
| Muḍāʿaf | Typed vowels, Forms IV and X | The kasra moves back when the ع is in the shadda | يُحِبُّ |
| Ajwaf | Typed letters, Forms II to VI and X | II, III, V and VI show the real wāw or yāʾ. IV and X act like Form I | خَوَّفَ, أَخَافَ |
| Mithāl yāʾ | Typed letters, Form IV | The yāʾ turns into a wāw after the ḍamma | أَيْقَنَ · يُوقِنُ |

`tense-prefix-kept-in-jazm` now says the prefix makes it a muḍāriʿ however the word ends, so it is true of يُخَلِّطَانِ too.

## How it was checked

On every word of both lexicons (709,250 chart words, 19,378 maṣdars and participles):

- **Signs and reasons:** 131 tips have a test of their own, run on every word that can land on them. The rest name a
  pronoun's ending or prefix, and those were tested on every chart word.
- **What failed:** 16 words, all from seven imported verbs the engine looks wrong on, such as نَشِوَ and تَضْحُيْنَ.
- **Words:** every Arabic word a tip quotes is the engine's, and every form after *not* is one the engine never writes.
- **On screen:** no sentence starts with an Arabic word, and no two Arabic words sit side by side with only a mark
  between them. The one run of letters is أ ن ي ت, in the owner's own sentence.

The example-word test now covers the whole book, derived nouns too.

## Please look at these

- **`tense-prefix-in-front` is untouched,** because the sentence is the owner's.
- **The Welcome screen shows the iʿrāb tip about the nūn,** and it got a sentence longer.
- **Reasons that aren't in the notes:** an alif can't stay before the sukūn of دَعَتْ; the ending ـتَ sounds like the end
  of أَنْتَ; a ḍamma on a wāw or yāʾ is hard to say, so marfūʿ leaves it bare.
- **Six doer tips are never shown** today (the command's أَنْتُمَا and the present's هِيَ or أَنْتَ, with their nāqiṣ twins). That
  was so before. Their boxes are in the pronoun matrix.
- **A typed دَعَوُوا gets no tip.** The app only calls a miss "at the end" when letters were added or left off there, so this
  one counts as wrong letters. FUTURE FIX: send it to the هُمْ ending's tip.
