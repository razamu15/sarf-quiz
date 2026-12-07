# Lexicon import plan

Import the Hans Wehr data that hanswehr.app serves into our lexicon, clean it, fill what it lacks, and track what
has been verified. **Status: steps 1, 2, 3a (the merge preview) and 4 (the fill) are done; nothing has been merged into the lexicon.** Written
2026-12-06.

The app is for personal use for now. Wehr's text is under copyright; the owner has accepted that risk for personal
use. It must be settled before any public release (see Risks).

## What was measured

All numbers come from one download of `https://hanswehr.app/data/hans_wehr_data.json` on 2026-12-06 (manifest
`v1`, sha `10090d1a`, 9.8 MB) and from the repo as it is.

| | |
|---|---|
| Site entries | 6,219 roots, 11,219 verb-form rows |
| Three-letter roots with at least one real verb form | about 2,800 roots, about 7,100 forms |
| By verb type (rough) | sālim 1,727 · ajwaf 356 · muḍāʿaf 270 · nāqiṣ 234 · mithāl 128 · mahmūz 52+ · lafīf 38 |
| Form I rows that print the muḍāriʿ vowel (`kataba u`, `waʿada يعد yaʿidu`) | about 1,940 of 2,000 |
| Verb meanings that start with a stray `)` | 2,664 |
| Meanings holding several senses (a `;`) | 5,732 |
| Root letters that appear in more than one entry (homographs, loanwords) | 278 |
| Entries whose "Form I" is not a verb (a noun, a loanword) | 957 |
| Our lexicon | 166 roots in `web-prototype/js/lexicon/roots/*.js`; `roots.json` is generated from them |
| Our roots found on the site by plain spelling | 148 of 166; none of the 15 mahmūz (hamza is spelled differently there) |
| Site data reviewed by its maintainer | the ا section only, by its own manifest |

The mahmūz count is low because the site writes hamza as ا or on a seat; the parser has to normalise it.

## What step 2 measured (2026-12-06)

`node tools/lexicon-import/parse.mjs` on the same file, then `compare-with-lexicon.mjs` against our 166 roots.

| | |
|---|---|
| Parsed | 2,837 roots, 7,411 verb forms |
| Form I with a bāb read from the site | 2,205 of 2,306; 101 are left for the fill |
| Forms with more than one meaning | 4,065 |
| Forms the site marks as taking a direct object | 3,952 |
| Forms that appear in two entries for the same letters | kept beside the first, for a discrepancy row |
| Skipped | 1,054 rows that are not verbs, 133 spellings that are not roots, quadriliterals, forms above X |
| Our bābs against the site's | 134 the same, 16 different, of 150 that can be compared |
| Our roots the site has no entry for | 7 |
| Our roots that would lose a form to "the site replaces ours" | 35 (for example قول II, IV, VI and نمو II, IV, V, VI, VIII) |
| Direct object: both say yes / the site shows one and we say none / we say yes and the site shows no sign | 307 / 32 / 32 |
| Length of a first meaning | half are under 30 characters; one in ten is over 60 |

The 16 bāb differences are a mix: the site's first entry is a different verb from ours (قدم), the site's OCR is
wrong (بثّ), and ours may be wrong (ظلّ). Each becomes a discrepancy row.

## What the merge preview measured (2026-12-06)

`node tools/lexicon-import/merge.mjs` writes to `tools/lexicon-import/merged/` (not in git) and touches nothing
else. No fills yet.

| | |
|---|---|
| Merged | 2,844 roots, 7,435 forms |
| Forms complete with no fill | 240 |
| Facts missing | `en` 6,180 · `trans` 3,244 · maṣdar 2,156 · bāb 101 |
| Discrepancy rows | bāb 239 · meanings 56 · `trans` 32 · form 24 |
| Our forms dropped by "the site replaces ours" | 53 |
| Our roots the site has no entry for | 1: وصي (the site spells it only وصو) |

Where a site entry names two spellings, the parser takes the one we already use. That brought the roots only we
have from 7 to 1. وصي is not remapped; whether it should be is the owner's call.

The quiz-meaning rule (decision 7) gave 5,457 forms a new first meaning. Its length went from a median of 29
characters to 12, and nine in ten are under 24. In 21 forms the first meaning also appears later in the list. In
10 the first sense has commas only inside brackets and stays whole.

A form whose first meaning is "to be ..." needs no `en` (it is said with was/is/are), so it is complete without
one.

Still open in the merge:

- About 100 hand maṣdars on Forms II to X are carried over with no verification row.
- A hand fact can sit on a different verb from the site's first entry for the same letters (قدم).
- A verified row on a form the site drops stops the run, on purpose.

## What the fill gave (2026-12-07)

The fills are in `tools/lexicon-import/fills/<type>.json`, written by model agents in batches of 50 roots: Sonnet
for transitivity, the Form I maṣdar and the English parts, Opus for the bāb. The merge accepted every fill, and a
second run is byte-identical.

| Verb type | Complete forms |
|---|---|
| sālim | 4,163 of 4,292 |
| mahmūz | 293 of 303 |
| muḍāʿaf | 667 of 693 |
| mithāl | 366 of 371 |
| ajwaf | 913 of 940 |
| nāqiṣ | 671 of 684 |
| lafīf | 129 of 132 |
| **All** | **7,202 of 7,415** |

| Fact | Filled by the model | Still missing |
|---|---|---|
| bāb | 85 | 16 (nouns, passive-only and colloquial verbs) |
| transitivity | 3,194 | 39 |
| Form I maṣdar | 2,081, of which 225 match none the site prints and are flagged | 72 |
| English parts | 6,034 | 106, mostly where the site's meaning is garbled |

A missing fact was left out on purpose where the agent was not sure. Those forms stay held back (decision 6).

Each agent also wrote down the site data that looked wrong (garbled headwords, typos such as "out" for "cut",
senses under the wrong form). The notes are in `fills/batches/reports/`, which is not in git.

- FUTURE FIX, stale English parts: a fill's `en` does not record which meaning it was written for, so a later
  change to the cleaning rules can leave it describing the old meaning.
- FUTURE FIX, site typos in meanings: the agents wrote the English parts from the corrected word in some places
  ("turnaside" as "turned aside") while the meaning keeps the typo.

## What landing touches in the app (measured 2026-12-06)

| Where | What happens at 2,844 roots |
|---|---|
| `RootForm.swift:75`, `EnglishVerb.swift:52` | a form with no `trans` or `en` fails to load; decision 6 keeps such forms out |
| `ParseQuestion.swift:87,96`, `ProduceQuestion.swift:39`, `FromMeaningQuestion.swift:65`, `DerivedQuestionParts.swift:37`, `DerivedPickQuestion.swift:60`, `QuizPeekModel.swift:35-48` | a Form I with no bāb stops the app; decision 6 keeps such forms out |
| `TablesModel+Search.swift:25-31,48`, `VerbResultsSection.swift:23-30` | every root is rendered at once; needs a lazy or capped list |
| `PracticeModel.swift:68` | the first-open count runs on the main thread at launch |
| `ConjugationService+Load.swift:30-36` | the corpus is decoded only for a hash check; the app stops loading it |
| `AppModel.swift:117-118` | the bundled loaders take no parameter; the imported lexicon needs its own file name |
| JS `roots.js:80-96` | the one lexicon source; the frozen test lexicon needs a seam here |

Engine gaps the new roots reach (each a FUTURE FIX, none is a data fault):

- hamza seating, ءسس II: the engine gives ءَسَّسَ where أَسَّسَ is right
- 42 Form VIII forms whose first letter assimilates give no words
- 17 Form IX forms give no words
- 44 lafīf roots have no engine

## Decisions made (2026-12-06)

1. **Everything reaches the app right away**, marked unverified. Narrowed by decision 6: everything that is
   complete.
2. **I fill four facts from my own knowledge**, each marked unverified: bāb where the site prints none,
   transitivity, the vowelled Form I maṣdar, and the English parts of the first meaning.
3. **A form holds several meanings; the quiz asks the first.** Tables shows all of them.
4. **The site replaces our 166 roots' meanings and form lists, with nothing held back.** Our own wording goes, and
   a form only we have (علم VI) is dropped. The English parts are filled again for the new first meaning. What the
   site has no value for stays ours, marked `hand`: bāb, transitivity, maṣdar, `faaDrops`, `note`, `reverso`. A
   root of ours that the site doesn't have at all is kept, flagged "not in Hans Wehr".
5. **Today's 166 roots stay frozen as the engines' reference set.** Today's `roots.json` and the 2 MB answer-key
   corpus are not regenerated from the imported lexicon; every engine test keeps reading them. The app loads the
   imported lexicon from a separate file.
6. **An incomplete form is held back until it is complete.** Every form lives in the lexicon files and on the
   checklist, but the export carries only complete forms to the app, so the app's strict loader stays as it is.
   The fill runs before anything lands, so nearly everything arrives together. A form is complete when it has
   meanings, `trans` and `en`, and, for Form I, a bāb and a maṣdar.
7. **The quiz meaning is made by rule:** the text before the first comma of the first sense goes first, and the
   full list follows. كتب I: `'to write'`, then `'to write, pen, write down, ...'`.

## The one organising idea

**Three kinds of file, each with one writer.**

| File | Written by | Holds |
|---|---|---|
| `web-prototype/tools/lexicon-import/source/` (not in git) | the fetch script | the site's file, untouched, named by its sha |
| `web-prototype/js/lexicon/roots/<type>.js` | the import script, and you by hand | the lexicon: what the app reads |
| `web-prototype/js/lexicon/verification/<type>.json` | the import script, and your checklist page | where each fact came from, and whether you have checked it |

The lexicon files stay split by verb type. A re-import never overwrites a fact you verified or wrote by hand.

```
site file ──fetch──▶ source/ ──parse + clean──▶ parsed roots ──┐
                                                               ├──merge──▶ roots/<type>.js ──export──▶ roots.json ──▶ app
                          my fills (bāb, trans, maṣdar, en) ───┘              │
                                                                              └──▶ verification/<type>.json ──▶ checklist page
```

## Who reads the fields that change

`gloss` becomes `meanings`. Every reader today takes one string:

| Reader | What it does with the meaning | After |
|---|---|---|
| JS `meaning-service.js`, Swift `EnglishVerb` | builds "he wrote" from the gloss and `en` | reads the first meaning |
| JS `builders/parse.js`, `produce.js`, `derived.js`; Swift `ParseQuestion`, `ProduceQuestion`, `DerivedQuestionParts` | shows it under the word on the prompt card | reads the first meaning |
| Tables search and the word bar | shows and searches it | shows every meaning |
| `export-content.mjs`, Swift `RootForm` decoder | carries it to the app | carries the list |

The checklist page (built later) will ask the verification files:

| Question | Needs |
|---|---|
| Every unverified row, by verb type | status per row, type in the file name |
| Every row where the site and we disagree | a `discrepancy` status and both values |
| What exactly am I ticking? | one row per fact, not per verb |
| Where did this value come from? | a source per row |

## Data model

A form in the lexicon, after the change:

```js
VIII: {
  trans: true,
  meanings: ['to copy', 'to enter one\'s name', 'to subscribe'],   // ordered; the quiz asks the first
  en: { past: 'copied', pp: 'copied', pres3: 'copies', ing: 'copying' },   // of the first meaning
}
```

`bab`, `masdar`, `faaDrops`, `note`, `reverso` stay as they are. A missing fact stays missing: no default.

One row of a verification file, one per fact:

```json
{ "root": "كتب", "form": "VIII", "fact": "meanings", "source": "hans-wehr", "status": "unverified" }
{ "root": "نظر", "form": "I",    "fact": "bab",      "source": "hans-wehr-rule", "status": "unverified" }
{ "root": "نصر", "form": "II",   "fact": "en",       "source": "llm", "status": "unverified" }
{ "root": "علم", "form": "VI",   "fact": "form",     "source": "hand", "status": "discrepancy",
  "detail": "not in Hans Wehr" }
```

- `fact` is one of `form` (this root has this form), `bab`, `trans`, `masdar`, `meanings`, `en`.
- `source` is one of `hans-wehr` (copied), `hans-wehr-rule` (worked out from what the site prints), `llm`, `hand`.
- `status` is one of `unverified`, `verified`, `discrepancy`, `missing` (no value yet; `source` is null).

The verification files are the only owner of source and status. The export stamps a per-form summary into
`roots.json` (`verified: true` only when every fact of the form is verified, and the form's sources), so the app can
tell them apart without reading the ledger.

## Cleaning rules (plain code, no LLM)

- Strip the stray leading `)`, the HTML tags, and Wehr's object markers such as `(ه s.o.)`. The markers are read
  first: they say whether the verb takes an object.
- Split a meaning into senses on `;` outside brackets. Idiom examples that follow (Arabic phrase, then English) are
  cut off the sense list.
- Read the maṣdars from the bracket that opens a Form I meaning: `(katb, كتابة kitāba)`.
- Read the muḍāriʿ vowel from the transliteration, and the past vowel from the vowelled headword, to get the bāb.
  Our files store the surface vowels (نَامَ يَنَامُ is `aa`); the rule must give the same.
- Normalise hamza and doubled roots to our spelling (أخذ → ءخذ, مد → مدد).
- Skip, with the reason logged: roots that are not three letters, loanwords, a "Form I" that is not a verb, forms
  XI and above.

Every rule gets a test. The bāb rule is measured against our 166 known bābs before it is trusted.

## Steps

| Step | Goal | Touches | Done when |
|---|---|---|---|
| **1 · Model** | `gloss` becomes `meanings`, one entry each, nothing else changes | lexicon files, the readers above, export, Swift `RootForm` | the parity dump shows zero differences; every gate passes |
| **2 · Fetch and parse** | the site file becomes clean parsed roots | `tools/lexicon-import/` only | cleaning tests pass; the bāb rule's agreement with our 166 is reported; a skip report lists every skipped entry with its reason |
| **3a · Merge preview** | parsed roots and our lexicon become merged roots and verification rows, in a scratch folder | `tools/lexicon-import/` only | a second run changes nothing; a verified row survives a re-run |
| **4 · Fill** | bāb gaps, transitivity, maṣdar and English parts, kept in `tools/lexicon-import/fills/<type>.json` | fills only | a pilot of 50 roots is reviewed by you, then the rest runs by verb type |
| **3b · Landing** | the merged roots become the lexicon files; the app loads the complete forms from its own file | lexicon files, `verification/`, export, the app's loaders, Tables list, Practice count | the frozen 166 still pass every gate unchanged; the app opens and searches at full size |
| **5 · Checklist page** | tick rows off | a small page over `verification/` | later; the ledger is shaped for it now |

The order is 1, 2, 3a, 4, 3b, 5. Steps 1, 2, 3a and 4 are done.

## What "everything right away" costs

- **The answer-key corpus stays as it is** (decision 5): today's 166 roots, 2 MB, a test file. Regenerated from
  the imported lexicon it would be 26 to 70 MB. The app stops loading it.
- **Imported roots get a lighter check** than the 166: every form gives a word or a logged gap.
- **The engines have only been proven on 166 roots.** About 2,800 will reach patterns nobody has checked, most of
  all roots that are two things at once (a hamza and a weak letter: رأى, أتى). A wrong word there is an engine
  fault, not a data fault, and the ledger does not track it. The libqutrub cross-check in `verification/` can sweep
  the new roots.
- **Lafīf roots are imported but not playable**; there is no engine.
- **Tests that quote a meaning do not change**, because they read the frozen 166.
- FUTURE FIX, loud failure for a missing meaning: three JS question builders still fall back to `''`.

## Risks

- **Copyright.** Wehr's meanings in a public app is redistribution. Before release: rewrite the meanings, license
  them, or drop the imported text.
- **Homograph roots.** 278 root spellings have more than one entry. The lexicon holds one entry per root, so the
  entries are merged; where two of them have the same form, the first is kept and the other is logged as a
  discrepancy. FUTURE FIX, homograph roots: a root with two different Form I verbs can't be held.
- **OCR noise** the rules don't catch lands as an unverified meaning. That is what the checklist is for.
- **The fill is the slow, costly step:** about 70 agent runs over 7,100 forms, two at a time. The pilot sets the
  real number.
