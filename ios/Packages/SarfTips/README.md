# SarfTips

Everything about tips: the sentence a wrong answer gets, which mistake gets which sentence, and the page for reading
and editing them. Nothing outside this folder knows how a tip is chosen.

## The API

```swift
Tip.forEachMissedRow(of: answer)        // one tip for each missed row, in card order
Tip.answering(confusion, in: question)  // the tip for one missed row, or nil
```

A `Tip` has an `id`, its `english` sentence and an `arabicExample`. That is all a screen reads.

## Where things are

| | |
|---|---|
| `Sources/SarfTips/Resources/Book/` | **The tips.** JSON, and the only place a tip's words or its cell are written |
| `Sources/SarfTips/` | The lookup: from a missed row to its cell in the book |
| `Editor/` | The page for seeing and editing the book: `node ios/Packages/SarfTips/Editor/serve.mjs` |
| `Tests/` | The checks: no hole in any matrix, no tip on a word it isn't true of |

## The book

`tips.json` holds every tip once. The other files say where each one is used, by id.

### The five matrices

One for each row of the card: `matrix-pronoun`, `matrix-form`, `matrix-voice`, `matrix-tense`, `matrix-irab`.

- **Outside** is what was mixed up: what it was, against what was picked.
- **Inside a cell** is the kind of word it was. That only picks the right wording.

```json
{ "id": "pronoun",
  "grids": [
    { "tense": "mudari",
      "lines": ["3ms", "3md", "3fs+2ms"],
      "cells": { "3ms": { "3md": "<cell>", "3fs+2ms": "<cell>" } },
      "noSinglePick": { "3ms": "<cell>" } } ] }
```

| Matrix | Lines | Grids | Inside |
|---|---|---|---|
| pronoun | pronoun slots. Those always written the same share a line: `3fs+2ms` | one per tense | ordinary or nāqiṣ, then verb type, form, voice or mood where a letter drops or a shadda separates |
| form | the ten forms | one per tense | verb type by voice |
| voice | maʿrūf, majhūl | past, present | form by verb type |
| tense | past, present, command | one, `"tense": null` | form |
| irab | marfūʿ, manṣūb, majzūm, mabnī | present | pronoun by verb type |

- `cells[was][picked]`. Both directions are written. The diagonal is not: it would be no mistake.
- `noSinglePick[was]` is only in the pronoun matrix, whose row takes several picks. It is the tip when the
  wrong pronouns picked are on more than one line.

### A cell

A cell is one of these:

| | |
|---|---|
| `"form-viii"` | this tip |
| `{ "noTip": "noWords" }` | no word lands here |
| `{ "noTip": "notWritten" }` | words land here and nobody has written a tip. The student sees none |
| `{ "splitBy": "verbType", "boxes": { … } }` | the tip depends on the word, and each box is a cell again |

A cell can be split by `naqis` (`ordinary`, `naqis`), `verbType`, `form`, `voice`, `tense`, `mood` or `pronoun`. The
keys are the Swift raw values (`naqis_waw`, `VIII`, `majhul`, `3ms`).

**A split names every value.** There is no "everything else" box, no order and no wildcard, so two tips can never
compete for one word. Inside the `naqis` or `ordinary` box, a `verbType` split names only the types of that box. The
two lafīf types are in neither box until the engine has words for them.

### The other tables

`other-tables.json` holds the tips that answer no mix-up between two values: a word that is two things at once, the
Gender, Person and Number rows, and the other question types. Each table is one cell with an `id` the Swift code asks
for, the `row` it belongs to, and `when` it is used. `pronounWrittenTheSame` is keyed on the verb type and the pronouns
that share the spelling instead (`bySharedSpelling`).

## How a tip is written

Tips sound like the owner's own study notes: someone who worked the rule out and is telling you how it goes.

- **The sign first, then why.** Say what to look at, then the reason it looks that way. The reason is nearly always
  pronunciation: two sukūns meet, the wāw is stuck between two fatḥas, the ḍamma gives the wāw space for its sound.
- **Show the form that doesn't work** when it makes the why obvious: "يَعِدُ, not يَوْعِدُ". It always follows the word *not*,
  and only in the sentence. `arabicExample` holds real words only.
- **Explain by verb type.** Where a muḍāʿaf, mithāl, ajwaf or nāqiṣ verb does something of its own, it gets its own
  box and its own reason. Sālim is the plain case.
- **Compare to what the student knows.** "Form V is just Form II with an extra ت at the front."
- **Talk plainly.** "We drop", "you get", "basically", "that's why". No jokes and no slang.
- **Words for things:** the ف, ع and ل kalima; the weak letter; ṣīghah; the mutaḥarrik pronouns (the māḍī endings that
  start with a ت or ن that has a vowel); the prefix. Terms are spelled as on the app's chips: maʿrūf, majhūl, māḍī, muḍāriʿ.
- **Short.** Two or three sentences, 45 words at most. A card can show five tips at once. If the why doesn't fit, or
  isn't true of every word in the box, leave the why out.
- **English between Arabic.** Start a tip with an English word, and never leave two Arabic words with only a full stop or
  comma between them: they swap places on screen. "That ـتَ puts a sukūn …", not "ـتَ puts …", after a sentence ending in هُوَ.
- **Examples are on ف ع ل** wherever ف ع ل can show the point: every tip about a sālim word, in the example and in
  the sentence. Form I takes فَعَلَ يَفْعُلُ unless the bāb is the point, then that bāb's vowels: فَعِلَ يَفْعَلُ. The nouns
  are فَاعِل, مَفْعُول, the form's maṣdar, مَفْعَل and مِفْعَال. Write each word as the engine makes it for ف ع ل. The
  engine has no rule for the ism āla, so `TipExampleWordTests` names its patterns.
- **A weak, muḍāʿaf or mahmūz word keeps a real verb of its type**, because ف ع ل has no weak letter, shadda or hamza to
  show: مَدَّ, أَحَبَّ, أَخَذَ, وَعَدَ, وَهَبَ, يَمِنَ, قَالَ, سَارَ, خَافَ, دَعَا, قَضَى, سَعَى, رَضِيَ. So does a Form I maṣdar, which has no pattern.

| Mistake | Tip | Example |
|---|---|---|
| Past هُوَ · أَنْتَ, ajwaf | The ending ـتَ is أَنْتَ, and no ending is هُوَ. ـتَ puts a sukūn on the ل kalima, and the weak letter before it has one too. Two sukūns can't meet, so we drop the weak letter. | قَالَ · قُلْتَ |
| Past هُوَ · أَنْتَ, muḍāʿaf | The ending ـتَ is أَنْتَ, and no ending is هُوَ. ـتَ puts a sukūn on the ل kalima, so the shadda has to separate. | مَدَّ · مَدَدْتَ |
| Past هُوَ · هُمْ, nāqiṣ | The ending ـوا is هُمْ, and no ending is هُوَ. For هُمْ we drop the weak letter, because otherwise it would sit right next to the wāw: دَعَوْا, not دَعَوُوا. | دَعَا · دَعَوْا |
| Past Form II · V | Form V is just Form II with an extra ت at the front. | فَعَّلَ · تَفَعَّلَ |
| Voice, ajwaf past | In ajwaf the māḍī majhūl has its own pattern. The ف kalima gets a kasra, and that makes the weak letter a yāʾ. With a fatḥa it's an alif, and that's maʿrūf. | قِيلَ · قَالَ |
| Voice, Forms II to IV present | In Forms II, III and IV even the maʿrūf has a ḍamma on the prefix, so only the ع kalima can tell them apart. A kasra is maʿrūf, a fatḥa is majhūl. | يُفَعِّلُ · يُفَعَّلُ |
| Iʿrāb, nāqiṣ ending in alif | The alif takes no fatḥa in manṣūb. Makes sense, because the fatḥa sound is already there. So marfūʿ and manṣūb look the same, and both are right. | يَرْضَى · لَنْ يَرْضَى |
| Iʿrāb, nāqiṣ majzūm | For majzūm we always drop the weak letter completely. | يَدْعُو · لَمْ يَدْعُ |
