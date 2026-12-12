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
| pronoun | pronoun slots. Those always written the same share a line: `3fs+2ms` | one per tense | ordinary or nāqiṣ |
| form | the ten forms | one per tense | verb type by voice |
| voice | maʿrūf, majhūl | past, present | form by verb type |
| tense | past, present, command | one, `"tense": null` | form |
| irab | marfūʿ, manṣūb, majzūm, mabnī | present | pronoun by verb type |

- `cells[was][picked]`. Both directions are written. The diagonal is not: it would be no mistake.
- `noSinglePick[was]` is only in the pronoun matrix, whose row takes several picks. It is the tip when the
  wrong pronouns picked are on more than one line, and when the verb asked for by its meaning is written the same
  for two pronouns (تَكْتُبُ).

### A cell

A cell is one of three things:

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
