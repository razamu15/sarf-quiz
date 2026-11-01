# Model note 00 — Foundations (`SarfCore`)

*One section per chunk of [IOS_PORT_PLAN](../IOS_PORT_PLAN.md) S0, appended as each lands. Read in order; the code is
there for when a section raises a question. Sections for 0.3 onward are added with their commits.*

---

## 0.1 · The content export

**What it is.** Two generated files in `ios/Packages/SarfCore/Sources/SarfCore/Resources/`, written by
`web-prototype/tools/export-content.mjs`. Never edited by hand; regenerate and review the diff.

```
roots.json          the lexicon: root → type → forms → { bab?, trans, masdar?, faaDrops?, gloss, en }
golden-corpus.json  every answer the JS service gives for those roots (the oracle AND the stand-in)
                      roots{ radicals → form → { citation, derived{3}, charts[9] } }  +  wazn[15]
                      rootsHash = sha256 of roots.json
```

**What to look for.** Absence is explicit: a chart that does not exist is `"words": null`, a slot with no word is
`null`, and a key that is *missing* means the file is stale — never "no such word". The 15 lafīf roots are in
`roots.json` only (no engine, so no corpus entry rather than a corpus of nulls).

---

## 0.2 · The vocabulary

**What it is.** The closed sets everything else is written in — `SarfCore/Models/`, 4 files, no behaviour beyond
computed properties that read only `self`. Port of `web-prototype/js/vocabulary.js`.

```
 what picks a TABLE                          what picks a ROW        what the table is OF
 ┌─────────────────────────────────┐         ┌───────────────┐       ┌────────────────────────────────┐
 │ ChartShape  (nine of them)      │         │ PronounSlot   │       │ VerbType ──group──▶ VerbTypeGroup │
 │   tense  : Tense   madi mudari amr        │   14 cases    │       │   11 cases           7 cases   │
 │   voice  : Voice   malum majhul │         │ Tense.slots   │       │   (engine, STORED)   (UI only, │
 │   mood   : Mood?   raf nasb jazm│         │   14, or 6    │       │                      NOT stored)│
 └─────────────────────────────────┘         │   for amr     │       │ VerbForm    I … X              │
                                             └───────────────┘       │ Bab         au ai aa ia uu ii  │
 what a table YIELDS beyond its rows                                 │   .vowels → (Haraka, Haraka)   │
 ┌─────────────────────────────────┐                                 └────────────────────────────────┘
 │ DerivedNounType  ismFail ismMaful masdar │
 └─────────────────────────────────┘
```

A *word* is `(root, VerbForm, ChartShape, PronounSlot)`; Form I adds a `Bab`. That is the whole identity — S0.5's
`ConjugationSpec` is exactly this.

| file | owns |
|---|---|
| `Vocabulary.swift` | `PronounSlot`, `Tense.slots`, `VerbForm`, `DerivedNounType` — the flat sets |
| `ChartShape.swift` | `Tense`, `Voice`, `Mood`, `ChartShape` and its single judge |
| `Bab.swift` | `Haraka` (3 short vowels) and `Bab` (the six, each declaring its pair) |
| `VerbType.swift` | the two layers: `VerbType` (engine, stored) and `VerbTypeGroup` (user, not stored) |

**What to look for in the diff.**

- **Every `rawValue` is a storage contract** — they are the JSON's keys and will be inside every stored history
  record. `VocabularyPinTests` pins each one *and its order* as a literal; `ExportedVocabularyTests` pushes both
  exported files through the enums (every type, form, bāb, slot and derived-noun key must decode; every
  `VerbType` and every `Bab` must be used by the data; every chart has exactly its tense's slots). No test pins an
  absolute count — the lexicon is edited often, and a pinned number fails on every addition without catching anything.
- **`ChartShape.init?` is the single judge.** There is no `isValidShape` predicate to forget to call: a
  `ChartShape` in hand *is* one of the nine, and decoding goes through the same init. `mood` is `nil` for māḍī and
  amr and that nil is the domain — never defaulted. `ChartShape.all` is written out by hand and a test proves it
  equals the init's accepted set over all 24 combinations.
- **`VerbForm`, not `Form`** — the app imports SwiftUI, which has `Form`. **`DerivedNounType`, not `…Kind`** —
  matches `nounType` in the JS and avoids the vague suffix. Both differ from the earlier plan's wording.
- **`VerbTypeGroup` has no `Codable`** on purpose (see the type's note). The compiler, not a review comment, now
  stops a group name reaching plan data.
- **`Bab` declares its vowels** per case; the raw value's two letters are *checked against* them by a test rather
  than parsed to produce them. There is no `DEFAULT_BAB`.
- **Nothing here parses a slot string.** The prototype never does either, so `PronounSlot` has no person / gender /
  number accessors yet.

What was left out and why is in the plan's *Follow-ups*.

---

## 0.3 · The lexicon

**What it is.** The roots, as typed values, and the one place they are loaded and checked.
`LexiconService.load()` reads the bundled `roots.json`; nothing else in the app touches the file.

```
 LexiconService ──roots──▶ [ Root ]                          file order = Tables browser order
                              │ radicals : Radicals          fa · ayn · lam   (one scalar each)
                              │ verbType : VerbType          the ENGINE type, checked at load
                              │ forms    : [VerbForm: RootForm]
                              │               bab?  isTransitive  masdar?  faaDrops?  gloss  english?
                              │                                                          └─ EnglishForms
                              │                                    past · pastParticiple? · thirdPersonPresent · gerund
                              ├─ key            "كتب"            the lookup key AND the stored rootKey
                              ├─ recordedForms  [VerbForm]       Form I … X — "the first form" is a stated fact
                              └─ bab(for:)      Bab?             replaces the JS babOf()

 RootInForm = (root, form)      what candidates() returns and the quiz draws words from
```

| file | owns |
|---|---|
| `Models/Root.swift` | `Radicals` (+ its decode check), `Root`, `RootInForm` |
| `Models/RootForm.swift` | `RootForm`, `EnglishForms` — every field says why it may be absent |
| `Lexicon/LexiconService.swift` | `load()`, `LexiconError`, `root(forKey:)`, `candidates`, `stockedTypes` |
| `Lexicon/Classification.swift` | `classify(radicals)` — the radicals-to-verb-type rule, in the JS's own precedence order |

**What to look for in the diff.**

- **One validation boundary.** `load(from:)` is where the lexicon is judged: three single-letter radicals and known
  type / forms (the decoders), declared type == `classify` (the JS's check, now a thrown `LexiconError` that names
  both types), no duplicate root, no bāb off Form I. Nothing downstream rechecks. Each refusal has a test.
- **What is deliberately *not* checked:** that a Form I has a bāb (a gap the engine answers as "no word", but a
  test over the real lexicon notices it), and `faaDrops` placement (the JS left it as content, by decision).
- **Absence stays absent.** `bab`, `masdar`, `faaDrops`, `english` are optional because the domain says so, each
  documented; none is defaulted. `english == nil` is allowed only for a "to be …" gloss, and a test holds that.
- **`root(forKey:)` returns `nil`, and that is the point:** a stored rootKey outlives the lexicon that wrote it.
- **`classify` precedence is the grammar** — two weak letters → lafīf; weak ʿayn / lām / fāʾ; *then* muḍāʿaf, which
  beats a hamza (أمم); a weak-and-hamzated root (يئس) is classed by its weakness. Tests pin each.
- **`availableTypes` is not here** — it needs the engine router (`hasEngine`), so it lands in 0.5.
- The model is smaller than the JS record on purpose: `note`, `reverso`, `manualTables` never reach Swift.

---

## 0.4 · ArabicText

**What it is.** Two small functions for treating a word as the letters a reader sees, not as raw characters.
`Text/ArabicText.swift`, no dependencies.

```
ArabicText.clusters("تُنْصَرَانِ")                      →  تُ  نْ  صَ  رَ  ا  نِ        [Character]
ArabicText.firstDifferingCluster("تُنْصَرَانَ", "تُنْصَرَانِ")  →  5                      Int?  (nil = same)
```

**What to look for in the diff.**

- **`clusters` is `Array(word)`** — Swift's `Character` is already a letter plus its marks. The function exists to
  name the idea and to be the one place it is defined. On all 36,807 distinct words in the golden corpus it splits
  exactly as the JavaScript segmenter does (checked once; a few named examples are pinned in the tests).
- **Why clusters and not scalars:** comparing scalars on the example above points at index 10, a bare fatha with no
  letter; comparing clusters points at index 5, the letter that should carry a kasra. A test shows both.
- **No `-1`:** the JS returns -1 for "no difference"; Swift returns `nil`.
- **One deliberate difference from the JS:** Swift compares marks by meaning, so a shadda typed before or after a
  vowel counts as the same letter. The JS needed both words normalised first.


---

## 0.5 · The seam

**What it is.** The one door to conjugation, and the join between the app and the engines. Everything above it
(Tables, the quiz) calls `ConjugationService`; everything below it is a `VerbTypeConjugator`, one per verb group,
which today is a corpus lookup and later a real engine. **This is where the engine API freezes.**

```
 app / quiz ──▶ ConjugationService ──▶ conjugators[group]        built from engineBacking(for:)
                  │                      .engine   the group's own engine          (none yet)
                  │ every precondition   .corpus   a lookup in golden-corpus.json   (six groups, until their engines land)
                  │ lives here           .unbuilt  nothing at all                   (lafīf)
                  ▼
        ConjugationSpec = root + form + ChartShape          a word = spec + PronounSlot
```

| file | owns |
|---|---|
| `Models/ConjugationSpec.swift` | root + form + `ChartShape` (+ `tense` / `voice` / `mood` read through) |
| `Conjugation/VerbTypeConjugator.swift` | the internal protocol; `conjugateTable` and `recognitionCitation` have defaults |
| `Conjugation/ConjugationService.swift` | the router, `chartExists` (every precondition), `conjugate`, `fullTable`, `derivedNoun`, `conjugates`, `hasPassive` |
| `Conjugation/ConjugationService+Citation.swift` | `citation` |
| `Conjugation/ConjugationService+Wazn.swift` | `waznRoot`, `waznOf`, `waznOfDerived`, `waznCitation` |
| `Conjugation/EngineBacking.swift` | `EngineBacking` and `engineBacking(for:)`, one row per group, with the accepted trade-off written on it |
| `Lexicon/ContentGate.swift` | `ContentGate`, and `LexiconService.availableTypes(gate:conjugation:)` |
| `Grammar/SharedGrammar.swift` | `VerbForm.facts` (conjugable? has a passive?) and `iftiaalAssimilatingFaa` — the start of R0 |

**What to look for in the diff.**

- **The checks are in one function, `chartExists`.** The root uses the form · the form conjugates (not IX) · a passive
  needs a form with one *and* a verb with an object · Form VIII with a taa-swallowing first letter. The JS's fifth
  check, "is this a real combination of tense, voice and mood", is gone: `ChartShape` cannot hold an unreal one.
  A conjugator is never asked about a word the service has ruled out; the tests prove that with a stand-in that
  records its calls.
- **nil has two meanings, and the service doesn't hide it.** "No such word" and "no engine for this group" both come
  back `nil`. `hasEngine` / `availableTypes` is how a caller tells them apart, and `derivedNoun` asks the engine
  question first so a type with no engine yields no nouns, not even a recorded masdar.
- **Wiring is checked once, at `init`.** The registry must hold a conjugator for exactly the groups
  `engineBacking` says are built. A missing one would otherwise read as "no such word" forever. Switches with no
  `default` (`engineBacking`, `ContentGate.isOpen`, `VerbForm.facts`) mean a new group or form can't be forgotten.
- **No public initializer.** `ConjugationService` could only be made inside the package until 0.6 added `load`.
- **The corpus check is the strongest test.** For all 578 root-forms × 9 charts, "service says the chart can exist"
  equals "the corpus has words for it". It found one mismatch, which is not the service's: the mahmūz engine
  refuses ءخذ in Form VIII (اِتَّخَذَ). It is named in the test as an engine refusal, so a *new* mismatch still fails.
- **Citations are whole or absent.** The JS returned the māḍī alone when it had no muḍāriʿ (for fixture tables that
  no longer exist). The corpus has no such citation in 578, a test holds that, and Swift doesn't port the branch.
- **Mutation-checked:** 16 deliberate breaks (each check removed, the passive ignoring transitivity, a gate
  ignored, the citation reversed, lafīf declared built, …) each fail at least two tests.

**Decisions to veto** (also in the plan's follow-ups): `citation` is `String?`; `waznOf` takes
`(form, shape, slot, bab)`; `waznRoot` carries an empty `gloss`; `hasEngine` stays internal; `ContentGate` is a
struct with one field per gate, not a set of groups.


---

## 0.6 · The stand-in

**What it is.** The first public way to make a `ConjugationService`, and the lookup that answers for the six groups
with no engine yet. `load()` decodes `golden-corpus.json`, refuses it unless it was exported from the bundled
`roots.json`, then gives each group the conjugator that `engineBacking` names. After this the app can run.

```
 roots.json ───── sha256 ─────▶ must equal ┐
                                            ▼
 golden-corpus.json ─▶ GoldenCorpus ──▶ CorpusConjugator ──▶ registry[salim … naqis]       ConjugationService.load()
   rootsHash            roots[letters][form] ─▶ CorpusBlock { citation, derived, charts[shape][slot] }
                        wazn[(form, bab?)]   ─▶ CorpusBlock                the reference root ف-ع-ل
```

| file | owns |
|---|---|
| `Conjugation/Corpus/GoldenCorpus.swift` | `GoldenCorpus`, `CorpusBlock`, `WaznKey`: decoding, and every check on the file |
| `Conjugation/Corpus/CorpusConjugator.swift` | the lookup (until 0.8 it also told the reference root from a lexicon root) |
| `Conjugation/Corpus/ContentHash.swift` | `contentHash(of:)`, in the exporter's `sha256:<hex>` form |
| `Conjugation/ConjugationService+Load.swift` | `load()`, the hash check, and the `engines` table |

**What to look for in the diff.**

- **`GoldenCorpus` is the one validator of the file.** Nine charts per form, each once; every slot of the tense and
  no other; every noun type written; a Form I pattern always has a bāb and no other pattern does; no `""` citation.
  A key that is missing means a stale export, so it fails the load rather than reading as "no word". Problems come
  out as `DecodingError`s whose path names the root and form.
- **The stand-in stores only what exists.** No chart entry means the chart doesn't exist, no slot entry means no
  word, no noun entry means no noun. The service has already ruled out every impossible word, so a `nil` from here
  means the JS engine had none either (ءخذ in Form VIII).
- **A citation is still built by the service** from the past and present words. The corpus's own `citation` is read
  only for Form IX, and the test compares it with the service's for all 593 blocks, which checks the join as well.
- **The reference root was found by its letters** (`waznRadicals`), so a lexicon root with ف-ع-ل would have been shadowed
  and a test said there wasn't one. Only Form I read a bāb. *Removed in 0.8: the reference root is sālim, so the engine
  builds the patterns and the corpus never answers for them.*
- **The hash covers the lexicon, not the engines.** A hand edit to `roots.json`, even a byte, fails the load. An
  engine edit with the lexicon unchanged does not: `node tools/export-content.mjs --check` is the guard for that.
- **One change outside Swift.** The exporter wrote `""` for "no citation" (ضرب, ءخذ, دعو in Form VIII) where
  everything else absent is `null`. It now writes `null`; the regenerated corpus differs in those three lines and
  the hash is unchanged.
- **The exit test reads the corpus on its own** (`JSONSerialization`, not the loader) and compares every cell
  through the public service: 593 blocks, 69,974 cells, plus every table, derived noun and citation. The 15 lafīf
  roots answer nothing, because there is no engine, not because there is no word.
- **Mutation-checked:** 18 deliberate breaks (shape or form ignored, the bāb handling, the reference root, the hash
  check, a group left unwired, and each of the loader's checks) each fail at least one test.
- **Cost:** `load()` takes 0.09 s in release and 0.16 s in debug. It is synchronous; 1.2 decides where it runs.

**Decisions to veto** (also in the plan's follow-ups): the exporter change above; `ConjugationError` stays
internal, so `load()` throws errors the app can print but not match on; SHA-256 through CommonCrypto, so the
packages need no macOS platform (CryptoKit is a one-line swap if you would rather declare one in both); the `engines`
table is empty today and a group flipped to `.engine` needs an entry there as well as its `engineBacking` line;
one `CorpusConjugator` serves all six groups, because it looks up by root and the service already routes by group;
`load()` hashes the bundled `roots.json` itself, so it cannot tell if the app built its lexicon from other data
(the alternative is the lexicon carrying its own hash, which keeps corpus-only code in a permanent type).

---

## 0.7 · Shared grammar and templates (R0)

**What it is.** The first engine code, and the part every engine uses: the five steps that turn a stem into a word, and
the facts about the muḍāriʿ prefix. Nothing calls it yet. It is a port of `templates.js` and the rest of `shared-grammar.js`,
function for function, in the same order, with the three string traps fixed by working on Unicode scalars. This is what you
read for R0.

```
 stem template  ──fill──▶  filled stem  ──joinEnding(+ Affix)──▶  word  ──(engine adds prefix / amrOpening)──▶  ──norm──▶  final
   "1َ2َ3"                    نَصَر           stem + mark + suffix      unmarkMaddLetters (mithāl only)

 Affix = (Vocalization, suffix)   Vocalization = vowel(Haraka) · sukun · unmarked
 PronounSlot.mudariPrefixLetter   VerbForm.mudariPrefixHaraka[voice]       Mark = the five scalars
```

| JS | Swift | what changed |
|---|---|---|
| `fill(template, radicals)` | `Templates.fill(_:_:)` | takes `Radicals`; one pass over the scalars, no `replaceAll` |
| `joinEnding(stem, affix)` | `Templates.joinEnding(_:_:)` | **Trap 1**: compares the stem's last scalar with the ending's first scalar |
| `amrOpening(formId, stem, bab)` | `Templates.amrOpening(form:stem:bab:)` | **Trap 2**: the second *scalar*; **Trap 3**: `bab?.mudariVowel == .damma` |
| `unmarkMaddLetters(word)` | `Templates.unmarkMaddLetters(_:)` | the regex became a pass over scalars, three pairs in a list |
| `norm(s)` | `Templates.norm(_:)` | `precomposedStringWithCanonicalMapping`; takes a `String`, not nil |
| `A(h, s)` | `Affix(mark, suffix)` | `h` is a `Vocalization`, not a string |
| `FATHA`, `DAMMA`, … | `Mark.fatha`, … | scalars |
| `PREFIX_LETTERS[slot]` | `slot.mudariPrefixLetter` | an exhaustive `switch`, one line per slot |
| `MUDARI_PREFIX_HARAKA[form][voice]` | `form.mudariPrefixHaraka[voice]` | an exhaustive `switch`, one line per form |

| file (`SarfCore/`) | owns |
|---|---|
| `Conjugation/Engines/Templates.swift` | the five steps |
| `Models/GrammarTypes.swift` | `Vocalization`, `Affix`, `MudariPrefixHaraka` |
| `Models/Marks.swift` | `Mark` |
| `Grammar/SharedGrammar.swift` | now also the prefix letter and the prefix ḥaraka |

**Read in this order** (R0): `Marks.swift`, `GrammarTypes.swift`, `Templates.swift` against `templates.js`, the two prefix
tables against `shared-grammar.js`, then the service router you already have (`ConjugationService.swift`).

**The three traps, and what each canary test does.**

- **Trap 1, the merge never firing.** In Swift `suffix.first` is a letter *with* its mark (`نَ`), so it never equals the stem's
  last letter (`ن`). `joinEnding` compares scalars; the test `theMergeLooksAtLettersNotAtLettersWithTheirMarks` shows the
  two `Character`s differ and the merge still happens, and `aSakinLastLetterMerges…` checks مُتُّ and يَقِنَّ scalar by scalar.
- **Trap 2, the wrong index.** `"1ْ2ُ3"[1]` as a `Character` is `2ُ`. `amrOpening` indexes the scalars, and
  `theSukunIsFoundAmongTheScalarsNotTheCharacters` shows the `Character` at 1 is not the sukūn.
- **Trap 3, `bab?.[1]`.** `Bab` already has `mudariVowel` (from 0.2); `everyBabHasTheVowelItsMudariHas` runs all six.

**What to look for in the diff.**

- **Everything compares scalars, and the tests compare scalars.** `String ==` in Swift ignores the order of a letter's marks,
  so every expected word in `TemplatesTests` is a list of scalar values, hand-typed. That is also why `norm` has its own test
  on a word typed in the wrong order.
- **"Nothing written" is a state.** The naqis tables write `A('', …)` for an ending that puts nothing on the last
  radical. `Vocalization.unmarked` says so, and `.scalar` is `nil` for it (nothing to write), not a placeholder.
- **The merge leaves the shadda before the damma** (مُتُّ is `م ُ ت ّ ُ` as joined). That is what the JS joins, and `norm`
  puts them in order; a test pins both, so a port of the merge that normalises early would differ here.
- **`unmarkMaddLetters` looks at the input.** Like the regex, it asks whether the two scalars before a sukūn were a pair in
  the word it was given, not in what it has kept. So `فَاْْ` loses one sukūn and keeps the other, as the JS does.
- **Checked against the JS, and against the corpus.** The 24 inputs in the tests were run through the JS functions and the
  Swift tests agree scalar for scalar. And over all 58,279 words and citations in the corpus (36,806 distinct): `norm` and
  `unmarkMaddLetters` change none of them (they are finished words, so both must leave them alone), and marking every long
  vowel with a sukūn then calling `unmarkMaddLetters` returns each word exactly.
- **No words of its own yet.** The R0 gate is these tests. The first zero-diff over generated words is sālim, in 0.8.
- **Mutation-checked:** 22 deliberate breaks (the radicals swapped, the merge never firing or firing on a vowelled letter,
  the Trap 1 comparison put back, the shadda or the doubled letter wrong, Form IV losing its hamza, the wrong index, the
  vowel inverted or the bāb ignored, an alif, a yāʾ pair or the whole rule wrong, `norm` doing nothing, three wrong
  prefix letters and ḥarakāt, and four wrong marks) each fail at least one test.

**Decisions to veto** (also in the plan's follow-ups):

- **`Vocalization` is an enum, where the JS has a string.** The alternative is a literal port (`h` a string, the marks as
  string constants, compared with `!==`). The enum cannot hold a value that is not a mark; the cost is one more type for
  you to read, and that the naqis conjugator will say `affix.mark != .unmarked` where the JS says `h !== ''`. A row reads
  `Affix(.vowel(.fatha), "ا")` where the JS has `A(F, 'ا')`, wordier but with nothing declared twice.
- **`Vocalization` wraps `Haraka`; it does not widen it.** `Haraka` is the three vowels, and a bāb's vowel, a prefix's vowel
  and `LENGTHENS_TO` are each one of three, so a `.sukun` there could never happen. The same four-and-nothing set is what
  `hamza-seating.js` reads off any letter (`SEAT`, `STRENGTH`), so the type is named for what a letter carries, not for a
  final one. Its first version, `FinalMark`, repeated the three vowels; reusing `Haraka` removed that.
- **The prefix tables are `switch`es, not dictionaries.** A dictionary read at the call site is an optional there, and a
  `?? ` would hide a missing entry. A `switch` has no default, so a new slot or form will not build until it is answered.
  Each row is still its own line, in the JS's order, so they read against `shared-grammar.js`.
- **`Templates` is an `enum` of functions**, so a call reads `Templates.fill(...)` and the module does not gain a global
  called `fill`.
- **`norm` does not take nil.** In the JS it passes `null` through, and one caller (the Form I maṣdar in the service) used
  that. In Swift that caller says `.map(Templates.norm)`.
- **The sukūn and shadda scalars are in `Marks.swift`**, beside the three vowels, so all five are named in one place. The
  vowels are `Haraka`'s own scalars, not repeated.
- **`FORM_META.meanings` is not ported.** Only the two facts the service reads exist (`FormFacts`, from 0.5). The meanings
  list is the meaning builder's, in 4.1.

---

## 0.8 · Sālim (R1)

**What it is.** The first real engine. The sālim group is now generated: a stem from the form and the chart, an ending
from the pronoun, and for the present and the command a prefix in front. `engineBacking(for: .salim)` is `.engine` and the
service's `engines` table holds `SalimConjugator`. It is a port of `salim-grammar.js` and `salim-conjugator.js`, row for row.
This is what you read for R1.

```
 ChartShape ─┬─ .stemChart ──▶ SalimGrammar.stems(for: form)[chart] ──.resolve(bab:)──▶ stem template   "1َ2َ3"
  (shared)   └─ .endingSet ──▶ SalimGrammar.ending(set, slot) ─────────────────────────▶ Affix(mark, suffix)
                                                                                                  │
 Templates.fill(stem, radicals) ──▶ Templates.joinEnding(_, affix) ──▶ [prefix | amrOpening] + ──▶ norm ──▶ word
```

| file (`SarfCore/`) | owns |
|---|---|
| `Grammar/SalimGrammar.swift` | the stems (`Stem`, `FormStems`), the four ending sets, the derived-noun stems, `NounStems` |
| `Conjugation/Engines/SalimConjugator.swift` | `conjugate`, `derivedNoun`, `recognitionCitation` (Form IX's name) |
| `Grammar/SharedGrammar.swift` | now also `StemChart`, `EndingSet`, and `ChartShape.stemChart` / `.endingSet` |
| `Conjugation/EngineBacking.swift`, `ConjugationService+Load.swift` | the flip: one line in each |

**Read in this order** (R1): `SalimGrammar.swift` against `salim-grammar.js` (stems, then endings, then noun stems), then
`SalimConjugator.swift` against `salim-conjugator.js`, then the two chart-selection properties in `SharedGrammar.swift`.
Then `docs/audit/salim-charts.md` against a madrasa chart.

**What to look for in the diff.**

- **Same rows, same order, one per line.** The marks are named as in the JS (`F D K S SH`, private to the file), so a row
  reads against it: `'ت' + D + 'م'` is `"ت\(D)م"`. Every row of the JS is a row here; nothing was regrouped.
- **The JS's `getConjugationData` is gone, and split three ways.** Which stem table a chart reads and which endings it
  takes are `ChartShape.stemChart` and `.endingSet`: sālim, muḍāʿaf, ajwaf and mithāl each repeat the same `switch` in the JS,
  so it is written once. Which template the stem table gives is `Stem.resolve(bab:)`. What is left in the conjugator is
  what is sālim's.
- **The bāb is said, not read off a shape.** The JS finds out whether a table is per-bāb by looking at whether it is an
  object keyed by bāb. Here a stem is `.template(String)`, `.perBab([Bab: String])` or `.noChart`, written where the stem is.
  `null` for "this form has no passive" (VII) and "recognition only" (IX) is `.noChart`. A per-bāb stem asked without a bāb
  is nil: the bāb is never guessed.
- **A `[Bab: String]` can leave a bāb out and the compiler cannot tell.** The six-bāb check is a test (`everyBabHasBothFormIStems`),
  as it was in the JS.
- **Endings are four `switch`es over `PronounSlot`, no default.** A new slot will not build until each set answers it.
- **Form IX's name changed hands.** In the JS the service assembles it (`citationFromStems`, guarded by `root.type !== 'salim'`).
  Here the service asks the engine (`recognitionCitation`), and the engine builds the 3ms past and present by its own
  `conjugate`, which is what the JS comment says it does by hand. The guard is gone because only sālim roots reach this
  engine. Same words: the corpus has the same 115 citations.
- **A finding in the JS, not changed.** The comment above `mudari_nasb` says the manṣūb and majzūm differ in "the 4 forms
  (he, she, I, we)". The table has five rows that differ: you (m) as well. The Swift comment says five and a test pins them.
  The JS comment is wrong and the JS is untouched (comment only; no corpus effect).
- **One dead branch removed.** The reference root ف-ع-ل is sālim, so the engine now builds every pattern, and
  `CorpusConjugator` can no longer be asked for one. Its pattern lookup went, with the suite that tested it and the test that
  said no lexicon root has the letters ف ع ل (that guarded the shadowing, which is gone, so a lexicon root فعل is now
  possible). `GoldenCorpus.wazn` stays, read only by the tests: it is what the engine's patterns must equal.
- **The exit, stated.** Zero difference over 116 root-forms of the 25 sālim roots: **11,150 words**, 304 derived nouns, 115
  citations, and all 15 patterns, compared scalar by scalar. The older whole-corpus test (69,974 cells over all groups)
  passes unchanged. It is the same oracle as before: the corpus is the JS engine's output.
- **The parity assertions, ported.** The eight stem checks from `smoke.mjs` ("two seams every future conjugator will lean
  on") and the 66 hand-typed sālim words from its `cases` list, unchanged. "An unknown form yields null" is not ported: a
  `VerbForm` cannot be unknown. The 'meaning' cases are the meaning builder's (4.1).
- **A chart audit, rendered by the engine.** `docs/audit/salim-charts.md`: ف-ع-ل in every form, Form I in each bāb, nine
  charts by 14 pronouns. A test fails when the file and the engine disagree, and says how to rewrite it. The other units
  reuse `ChartAudit`.
- **Mutation-checked:** 31 deliberate breaks (a stem vowel, shadda or hamza wrong in Forms I–X, an ending row wrong in each
  of the four sets, a noun template wrong or a noun a form shouldn't have, the prefix letter or ḥaraka, the command losing its
  opening, `norm` skipped, the bāb ignored, the wrong stem table or ending set, the command reading the wrong ones, the engine
  not registered) each fail at least one test.
- **Counts:** SarfCore 234 tests (203 before), the app's 102 and SarfQuiz's 8 pass, Release builds. Not driven on the
  simulator: nothing visible changed, and the words are identical.

**Decisions to veto** (also in the plan's follow-ups):

- **`Stem` is sālim's own type, not a shared one.** The other verb types' tables are shaped differently (muḍāʿaf nests by
  bāb then by ṣīgha type, ajwaf by bāb then variant), so a shared type now would be a guess. If two engines turn out to
  have the same shape, it moves to `GrammarTypes.swift`.
- **`stems(for:)` rebuilds its value on each call.** About 11,000 words take 0.7 s in a debug build, and a Tables screen
  builds 14. If a profile ever asks, the fix is one cached table.
- **FUTURE FIX, mahmūz and Form IX:** `mahmuz-grammar.js` reuses `SALIM_VERB_STEMS.IX` ("recognition-only for every verb type").
  That is one grammar file importing a sibling's data. Decide where Form IX's stems live when R3 is read.
- **FUTURE FIX, the JS comment** above `mudari_nasb` (four forms; it is five).
