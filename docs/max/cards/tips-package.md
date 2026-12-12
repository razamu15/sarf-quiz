# tips-package · the tip book read, checked and looked up from its own package

*Branch `u/tips-package` · base `20f7ecac` · kind: Logic, with the app's imports*

## Needs the owner

1. **A wrong لَنْ or لَمْ word gets the particle's tip even when the particle was right.** For "he will not write",
   picking لَنْ يَكْتُبُوا (they) shows the tip on what لَنْ means. The old code did this too, so it is kept, with a
   `FUTURE FIX` in `Rows/TipBook+FromMeaning.swift`. The fix is small: check that the two moods differ first. The
   mistake then goes to the pronoun matrix. Fix it?
2. **آخَذَ has no tip on its Form row.** It is Form III and Form IV alike, in the past and the command of a verb that
   starts with a hamza. The book only had "Form I and Form IV are written alike", which is not true of it. It now has
   its own table, `formIIIAndIVWrittenTheSame`, marked not written. It had no tip before either.
3. **129 boxes say "not written" where no real word lands.** They look like missing tips in the editor and are not. I
   left them, because the brief covers only the other direction. Change them to "no words"?

   | Table | Boxes |
   |---|---|
   | `genderItWas.feminine` · `genderItWas.masculine` · `genderBothRight` | 24 · 23 · 16 |
   | `irabSeveralRight` | 30 |
   | `formOfIsmMaful` · `formOfIsmFail` · `formOfMasdar` | 13 · 3 · 3 |
   | `tenseMadiAndMudariAlike` | 8 |
   | `participlesMixedUp` · `masdarAndParticipleMixedUp` | 4 · 3 |
   | `personItWas.first` · `personItWas.third` | 1 · 1 |

## What was built

| | |
|---|---|
| `ios/Packages/SarfTips/` | The package. The app calls `Tip.forEachMissedRow(of:)` and `Tip.answering(_:in:)`, as before |
| `TipBook`, `TipBook+Check`, `TipBookError` | The JSON decoded once and checked. A bad book stops the app, naming the file, the cell and the problem |
| `Rows/` | One lookup a row, in plain branches. No lookup names a tip: each asks for a matrix cell or a table |
| `SarfQuiz/Tips/` | Gone, with its tables, its reports and `docs/tips/`. `Confusion` is now in `SarfQuiz/Grading/` |
| `IntroductionExample.irabTip(root:)` | Moved to SarfTips. It now needs the root, so the welcome screen's tip is empty if the lexicon has no كتب |
| `ios/tools/map.mjs` | Knows the new package. `MAP.md` was already far behind, so it is not regenerated here |

## Parity

Every mistake on every word of both lexicons, in every quiz that can ask it, through the old code and the new:
4,939,607 distinct mistakes.

- **25,760 differ, all of them the new Pronoun rule**: several pronouns were right and a wrong one was picked, on one
  line. The tip is now the one for that mix-up, not "written the same".
- **Nothing else differs.**

Example: تَرْمِينَ is أَنْتِ and أَنْتُنَّ. Picking هُوَ used to say the two are written alike. It now gives the sign of the one
the card drew.

## Changes to the book

- **Nine boxes real words land in** said "no words" and now say "not written": كفء in Form VII and hollow wāw verbs in
  Form VIII, in four tables of *Write the word*, and one past هُمْ box of the voice matrix (Form VI, nāqiṣ wāw). None had
  a tip before.
- **Removed two tables nothing can reach**: `voiceNothingPicked` (a blank row can't be sent) and
  `fromMeaningOtherDifference` (two offered words always differ in something).
- **Added four**: `personTwoTenses`, `numberTwoTenses`, `numberSingularAndPluralAlike` (which uses
  `number-anti-antunna-both`, so that tip stays) and `formIIIAndIVWrittenTheSame`.

## Choices to veto

- **Pick the verb from its meaning, when the verb wanted is written the same for two pronouns** (تَكْتُبُ, "she writes"),
  reads `noSinglePick`, not the matrix cell. The cell's tip may say both pronouns are right, and here only one is.
- **The example-word check covers the doer, gender, person and number tips only**, as the old tests did. The `pronoun-`
  tips written since on `u/tip-matrices` are not in it.

## Tests run

- SarfTips: 117 tests passed, then one more added and passed (118). The walk over every real word takes about 75 to
  100 s.
- SarfQuiz: builds; the 3 suites touched, 15 tests, passed.
- App: builds; the 9 suites that use tips, 103 tests, passed. `ResultsMissTests` ran again after a line was re-wrapped.
- The branch merges with `u/tip-matrices` (at `796d1669`) without a conflict.

## Not checked

- The whole SarfQuiz and app suites, and the screens in the simulator.
- The tests against the pronoun matrix on `u/tip-matrices`. Tests here that expect a `doer-` tip on the Pronoun row will
  need its new ids after the merge.
