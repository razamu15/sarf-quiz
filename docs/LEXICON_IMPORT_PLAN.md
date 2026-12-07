# Lexicon import plan

Import the Hans Wehr data that hanswehr.app serves into our lexicon, clean it, fill what it lacks, and track what
has been verified. **Status: steps 1 and 2 are built; nothing has been merged into the lexicon.** Written 2026-12-06.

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

## Decisions made (2026-12-06)

1. **Everything reaches the app right away**, marked unverified.
2. **I fill four facts from my own knowledge**, each marked unverified: bāb where the site prints none,
   transitivity, the vowelled Form I maṣdar, and the English parts of the first meaning.
3. **A form holds several meanings; the quiz asks the first.** Tables shows all of them.
4. **The site replaces our 166 roots' meanings and form lists, with nothing held back.** Our own wording goes, and
   a form only we have (علم VI) is dropped. The English parts are filled again for the new first meaning. What the
   site has no value for stays ours, marked `hand`: bāb, transitivity, maṣdar, `faaDrops`, `note`, `reverso`. A
   root of ours that the site doesn't have at all is kept, flagged "not in Hans Wehr".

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
- `status` is one of `unverified`, `verified`, `discrepancy`.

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
| **3 · Merge and ledger** | parsed roots land in the lexicon files, with verification rows | lexicon files, `verification/`, export | a second run changes nothing; a verified row survives a re-import |
| **4 · Fill** | bāb gaps, transitivity, maṣdar and English parts | fills only | a pilot of 50 roots is reviewed by you, then the rest runs by verb type |
| **5 · Checklist page** | tick rows off | a small page over `verification/` | later; the ledger is shaped for it now |

Steps 1 and 2 touch different files and can run at the same time. Step 3 waits for both.

## What "everything right away" costs

- **The answer-key corpus can't ship in the app any more.** It would grow from 2 MB to about 35 MB. No verb type
  reads its words from it now, so the app stops loading it and it becomes a test file only.
- **The corpus covers the verified roots only** (recommended), so the repo does not take a new 35 MB file on every
  export. Unverified roots get a lighter check: every form gives a word or a logged gap.
- **The engines have only been proven on 166 roots.** About 2,800 will reach patterns nobody has checked, most of
  all roots that are two things at once (a hamza and a weak letter: رأى, أتى). A wrong word there is an engine
  fault, not a data fault, and the ledger does not track it. The libqutrub cross-check in `verification/` can sweep
  the new roots.
- **Lafīf roots are imported but not playable**; there is no engine.
- **Hand-written test assertions that quote a meaning will change** wherever the site's wording replaces ours.

## Risks

- **Copyright.** Wehr's meanings in a public app is redistribution. Before release: rewrite the meanings, license
  them, or drop the imported text.
- **Homograph roots.** 278 root spellings have more than one entry. The lexicon holds one entry per root, so the
  entries are merged; where two of them have the same form, the first is kept and the other is logged as a
  discrepancy. FUTURE FIX, homograph roots: a root with two different Form I verbs can't be held.
- **OCR noise** the rules don't catch lands as an unverified meaning. That is what the checklist is for.
- **The fill is the slow, costly step:** about 70 agent runs over 7,100 forms, two at a time. The pilot sets the
  real number.
