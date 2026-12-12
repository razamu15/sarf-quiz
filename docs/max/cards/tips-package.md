# tips-package · the tip book read, checked and looked up from its own package

*Branch `u/tips-package` · base `20f7ecac` · kind: Logic, with the app's imports*

## Needs the owner

Nothing. The three questions here before are settled: the لَنْ and لَمْ tip is fixed, آخَذَ has its Form tip, and the 129
boxes say "no words".

## What was built

| | |
|---|---|
| `ios/Packages/SarfTips/` | The package. The app calls `Tip.forEachMissedRow(of:)` and `Tip.answering(_:in:)`, as before |
| `TipBook`, `TipBook+Check`, `TipBookError` | The JSON decoded once and checked. A bad book stops the app, naming the file, the cell and the problem |
| `Rows/` | One lookup a row, in plain branches. No lookup names a tip: each asks for a matrix cell or a table |
| `SarfQuiz/Tips/` | Gone, with its tables, its reports and `docs/tips/`. `Confusion` is now in `SarfQuiz/Grading/` |
| `IntroductionExample.irabTip(root:)` | Moved to SarfTips. It now needs the root, so the welcome screen's tip is empty if the lexicon has no كتب |
| `ios/tools/map.mjs` | Knows the new package. `MAP.md` was already far behind, so it is not regenerated here |

## Parity, at the first merge

Before the new pronoun and form tips were written, and before the لَنْ and لَمْ fix.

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

- **129 boxes no word lands in** said "not written" and now say "no words", all in `other-tables.json`.

## After the first merge

- **لَنْ and لَمْ**: the particle's tip shows only when the particle is what went wrong. لَنْ يَكْتُبُوا picked for "he will not
  write" now gets the tip for هُوَ and هُمْ.
- **Pick the verb from its meaning reads the pronoun matrix for every pair.** It used `noSinglePick` for تَكْتُبُ, because
  the old tips said both pronouns were right. The new ones do not. A word in another form and written the same for both
  pronouns (تُكَاتِبُ for تَكْتُبُ) now gets the form tip.
- **The walk checks both ways**: no real word lands on "no words", and a real word lands on every "not written" box. I
  checked that it fails on the book as it was.
- **The example-word check now covers the pronoun and form tips too.**
- **Tests name the new tips.** A Pronoun test now says which wrong pronoun it picks, because the tip depends on it. One
  new check covers wrong picks on two lines.

## Tests run, after merging `u/tip-matrices` with the new form tips

- SarfTips: the whole suite, 119 tests, passed. The walk over every real word takes about 100 s.
- The tip editor: 14 tests passed.
- App: builds; the 9 suites that use tips, 103 tests, passed.
- SarfQuiz: builds; the 3 suites touched, 15 tests, passed before the merge. Nothing in it has changed since.

## Not checked

- The whole SarfQuiz and app suites, and the screens in the simulator.
- Parity was not run again: the tips themselves are new.
