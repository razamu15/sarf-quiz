# The iOS port — implementation plan

> **What this is.** The build order for the Swift app: two lanes, with every slice cut into diffs small
> enough to read in order. Re-planned **2026-10-21**; it replaces the plan of 2026-09-21, whose sequencing
> put the whole engine port in front of every other screen (recoverable:
> `git show a8dd206:docs/IOS_PORT_PLAN.md`).
>
> **What it is not.** It doesn't restate the engine decisions (`TECHNICAL_PLAN.md` Part A), the JS→Swift
> discrepancies (`PORT_INVENTORY.md`) or what each screen does (`product-spec/`) — it sequences them.
>
> **Status: building, since 2026-09-22.** Track D (D1 + D2) and Track P have landed; everything else is
> still design. Every number below was measured on 2026-10-21 — regenerate before trusting one. Keep this
> file in sync as chunks land; the **State** line on each slice is the record.

## What this plan is built to give you

1. **Read every line of the conjugation code, at your own pace**, without that holding anything else up.
2. **The rest of the app working early**, so it can be shown and iterated on while the reading goes on.
3. **Understand the non-engine code without combing through it** — the data objects, the models, how
   things are grouped — in diffs small enough to read in order, each one making the next easier.

Every choice below is derived from those three; where one trades against another, it says so.

---

## What has landed

| Slice | State | Commit |
|---|---|---|
| **D1** tokens, type, fonts | ✅ done | `Track D — the design system ports to SwiftUI` |
| **D2** Tables' own components | ✅ done | same, and checked on the real screen in `S1.5` |
| **P1** the four boundary preps | ✅ done | `P1.1` · `P1.2` · `P1.3 + P1.4` |
| **P2** parse card lands in JS | ✅ done | `P2 — the parse card` |
| **S0.1** content export | ✅ done | `S0.1 — the content export` |
| **S0.2** vocabulary | ✅ done | `S0.2 — the vocabulary` |
| **S0.3** lexicon | ✅ done | `S0.3 — the lexicon` |
| **S0.4** ArabicText | ✅ done | `S0.4 — ArabicText` |
| **S0.5** the seam | ✅ done | `S0.5 — the seam` |
| **S0.6** the stand-in | ✅ done | `S0.6 — the stand-in` |
| **S1.1** settings and the content gate | ✅ done | `S1.1 — settings` |
| **S1.2** composition root and tab shell | ✅ done | `S1.2 — the app root` |
| **S1.3** the Tables model | ✅ done | `S1.3 — the Tables model` |
| **S1.4** the Tables sections | ✅ done | `S1.4 — the Tables sections` |
| **S1.5** the Tables screen | ✅ done | `S1.5 — the Tables screen` |
| **S0.7** shared grammar + templates (R0) | ✅ done | `S0.7 — shared grammar and templates` |
| **S0.8** sālim (R1) | ✅ done | `S0.8 — the sālim engine` |
| **S2.1** `WordSpec` + `QuizPlan` | ✅ done | `S2.1 — WordSpec and QuizPlan` |
| **S2.2 – S8, R2 – R7** | not started | — |

**D1 and D2 were "done, pending S1"**: Track D is finished when Tables looks right. Tables exists since S1.5 and was
checked against the design's screenshots in Paper and Night, with one change to a component (`ParadigmList`'s
pronoun is inline, as drawn). Before that, the type scale had been checked at its real row heights on device
with no clipping at the largest Dynamic Type, every token has a Paper and a Night value, and no colour
downstream is hard-coded.

**Track P shrank the layer Swift will port.** Five identify builders became one parse card plus one
declarative axis table (`builders/identify.js`, 234 lines, is gone): a measured −123 lines against the
−200 promised, but the shape matters more than the count — the pool port is one draw with one joint
precondition instead of two builders with private retry loops.

### Decisions taken while building

| | |
|---|---|
| **The app is `Awzan`** (أوزان, "patterns"). | Targets are **`SarfCore` · `SarfQuiz` · `Awzan`**, no name collision. |
| **The Xcode project is hand-written and committed**, using Xcode 16+ synchronized folder groups. | No generator to install, and adding a Swift file never touches the project file. |
| **It lives under `ios/`** — `ios/Awzan.xcodeproj`, `ios/Awzan/`, `ios/Packages/`. | A bare `Packages/` at the repo root would read as the repo's packages rather than the iOS app's. |
| **The token layer is generated** from `design/midad/tokens.json` by `ios/tools/generate-tokens.mjs`, output committed. | `tokens.json` is the only durable link to a design system whose toolchain is not in this repo; one wrong hex digit is invisible in review and wrong on every screen. |
| **Q-15: Newsreader is bundled**, with Scheherazade New, both under the OFL. | Newsreader is a variable font only, so its weight is driven through the `wght` axis. |

### Corrections found by building, still true

- **The design's SwiftUI note for Tables' segmented controls is wrong for this screen.** Its README says
  `Picker(.segmented)`; `product-spec/screens/04-tables.md` needs one segment disabled *with a printed
  reason* (خَرَجَ has no majhūl) and bilingual labels in fixed slots. `SegmentedRow` is custom and says why.
- **`bundle.css` does not use the type scale it ships with** (chip English `14/18` vs `label`'s `13/18`, the
  14-row list `26/48` vs `arabic-title` `28/50`, the word bar `26/44`, the button `17/22` vs `headline`
  `17/24`). Track D followed the named scale and the spec. Worth folding back into the generator.

---

## Ground truth, measured 2026-10-21

| | |
|---|---|
| Smoke suite | `node test/smoke.mjs` → **502 passed, 0 failed** (112 of them engine parity) |
| Engines shipped (JS) | **6 / 7** — sālim, muḍāʿaf, mithāl, ajwaf, nāqiṣ, mahmūz (flagged off). Lafīf: 15 roots authored, no engine |
| Lexicon | **166 roots** in the enumerated corpus |
| The corpus, exported (S0.1) | **151 engine roots** × forms × 9 chart shapes × slots = **68,204 cells: 54,566 words + 13,638 explicit `null`s**, plus the wazn root's 1,770 cells (1,596 words) = **69,974 cells, 2.1 MB**. 578 root-forms, each with a citation and three derived nouns. The 15 lafīf roots have no engine and are in `roots.json` only (the first measurement, 74,104 cells, wrongly counted their 5,900 cells as nulls) |
| …by verb group (words) | sālim 11,150 · muḍāʿaf 9,622 · mithāl 9,864 · ajwaf 8,368 · nāqiṣ 11,974 · mahmūz 3,588 |
| Engine-side JS to be read | **≈ 3,550 lines** — grammar + conjugators + `templates` + `shared-grammar` + `hamza-seating` + the service router |
| The conjugation seam | **8 files** outside `conjugation/` import the service, and between them they call **5 functions**: `conjugate`, `fullTable`, `derivedNoun`, `citation`, `conjugates` (plus `hasEngine`, `hasPassive`, `waznOf*` inside the lexicon and Tables). Everything the rest of the app knows about morphology comes through this door |
| Swift written | **1,904 lines**, all in `ios/Awzan/` (design system, app shell) plus placeholder package targets |

---

## The organizing decision: the engines sit behind a seam, and the seam has a stand-in

The seam above is narrow and already shaped like a protocol: one service, one engine per verb group,
routed by a dictionary. So the app does not wait for the engines. A **`CorpusConjugator`** answers the same
protocol by looking the word up in `golden-corpus.json` — the file `TECHNICAL_PLAN.md` A.5 already requires
as the acceptance gate. Each real engine then replaces its corpus entry, one at a time, when it is proven
identical.

```
   Tables · Quiz · Practice · Results · Home          ← Lane A builds all of this, from S0.6 on
                     │  conjugate · fullTable · derivedNoun · citation · conjugates · hasPassive · waznRoot
             ConjugationService                       ← the one public door; owns every precondition
                     │  routes by verb group through ENGINE_BACKING
       ┌─────────────┴──────────────┐
  .corpus                        .engine
  CorpusConjugator(group)        SalimConjugator · MudaafConjugator · …   ← Lane R builds and you read these
  a lookup in the corpus         grammar tables + templates + hamza seating
```

`ENGINE_BACKING` is a declarative table, one row per verb group, in the same shape as `QUESTION_RULES`:

| group | backing | read by you |
|---|---|---|
| sālim | `.engine` (S0.8, done) | R1 |
| muḍāʿaf · mahmūz · mithāl · ajwaf · nāqiṣ | `.corpus` until their R-unit passes | — |
| lafīf | no engine anywhere yet (R7) | — |

**What keeps the stand-in honest** — each of these is a rule, not a hope:

1. **A corpus miss traps; an explicit `null` is a value.** The corpus stores the 13,812 answers that are
   deliberately "this word does not exist". A key that is simply absent is a stale or wrong corpus and must
   fail loudly, never read as "no such word" (absence is a value; a guess must never pass for an answer).
2. **`roots.json` and the corpus are emitted together**, stamped with one content hash; the app refuses to
   start if they disagree. The lexicon changes often, so regeneration is one command and its diff is
   reviewed, never a silent update.
3. **A flip from `.corpus` to `.engine` needs zero diff** against that group's words and a human-readable
   snapshot of every chart. The corpus then *stays* as the test oracle — it is not scaffolding.
4. **JS stays the reference until the last engine is read.** A correction found while reading goes JS →
   regenerate the corpus (a reviewed diff) → Swift, in that order.
5. **Review never gates a build.** Each group's backing and read state is visible in a debug section of
   More, so a demo build says honestly what it is running.
6. **The accepted trade-off is written into the code**, as a named comment on `ENGINE_BACKING`: until an
   engine is flipped, its words are looked up rather than generated; and segmented output (prefix / stem /
   suffix, product-spec D-61, unbuilt) cannot come from a string corpus, so anything needing it waits for
   the engines.

**Alternatives rejected.** *Engines first* (the 2026-09-21 plan): the slowest, most careful work blocks the
work you want to show. *JavaScriptCore running the real JS engine in the app*: ships the code being
replaced, needs a bundling step this repo doesn't have, and crosses the boundary untyped.

---

## Decisions (settled)

**1 · Sequencing — two lanes, one seam.** Above. Replaces "engine-gated, paired with the real Tables
screen". The engine API still freezes once, at S0.5, before any engine is ported — so "one port, one gate"
(`TECHNICAL_PLAN.md` Part C) survives: the gate is the corpus, and it no longer has to be passed in one
sitting.

**2 · Package boundary — three targets.** `SarfCore` (morphology, frozen at the end of Lane R, no display
strings) · `SarfQuiz` (quiz rules and their copy, churns) · `Awzan` (views, storage, platform). The
benefit is that "no UI in quiz rules" and "no Settings in the engine" are compile errors, not review
reminders; `SarfCore` stays `nonisolated`/`Sendable` so the pool recount can leave the main actor. Collapsing
three targets into two later is boilerplate; splitting quiz rules back out of an app target after months of
growth is an audit. Widen `public`; don't move files.

**3 · JS-first prerequisites — done.** Only the parse card needed a JS pass (P2, landed). Practice builds
directly in Swift (product-spec D-69); the classic and wizard layouts and `settings.practiceFlow` are
retired, unported.

**4 · Corpus scope — six engines now.** Freeze over sālim, muḍāʿaf, mithāl, ajwaf, nāqiṣ and mahmūz;
regenerate as a reviewed diff when lafīf lands. (Was five before mahmūz shipped.)

**5 · Polish scope — Night ships with the UI from slice 1.** Deferred: haptics and motion (D-65), the full
accessibility pass.

**6 · The review lane.** The unit of reading is a **verb type**: its grammar file and its conjugator,
together. `hamza-seating` is read with mahmūz, because that is where it is introduced — mithāl and nāqiṣ
reuse it later. Sālim ships with the foundations because it is the simplest engine and proves the swap path.

**Defaults assumed, not yet confirmed** — change them by editing this paragraph: lafīf is the last unit
(R7), because it composes the mithāl and nāqiṣ rules and should validate that they compose; a build with
unread engines may be shown to other people.

---

## Lane A — the app

**How the chunks are cut.** One chunk = one commit = one section of the slice's model note. Five rules:

1. **Types before logic, logic before views.** A chunk may use only ideas an earlier chunk introduced.
2. **Leaf first.** Whatever nothing else in the slice depends on comes first.
3. **Simplest variant first.** When several things share a shape (four builders, three response modes), the
   simplest goes first and each later one adds exactly one idea.
4. **Port literally, then refactor in its own commit.** Easy to eyeball against the JS line by line.
5. **Each chunk ends with its tests**, headless where the code allows it.

Each slice ends with **one model note** — `docs/notes/NN-<slice>.md`, one page: the entity diagram, a file
list saying what each file owns, who consumes it, and "what to look for in the diff". You read the notes
in slice order; the code is there for when a note raises a question.

### S0 · Foundations (`SarfCore`) — the seam, the stand-in, and the first real engine

*State: 0.1 – 0.8 done; S0 is complete.*

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 0.1 | **Content export** ✅ — un-park `tools/export-content.mjs` | `roots.json` + `golden-corpus.json` + one content hash; explicit nulls; derived nouns, citations, the فعل root | — |
| 0.2 | **Vocabulary** ✅ | `Models/`: `PronounSlot` · `VerbForm` · `DerivedNounType` (`Vocabulary.swift`), `Tense` · `Voice` · `Mood` · `ChartShape` (`ChartShape.swift` — the failable init is the single judge of the nine), `Haraka` · `Bab` (`Bab.swift`), `VerbType` · `VerbTypeGroup` (`VerbType.swift`). Their `rawValue`s are the storage contract, pinned by tests and checked against both exported files | 0.1 (the JSON's keys are these values) |
| 0.3 | **Lexicon** ✅ | `Models/`: `Radicals` (fāʾ / ʿayn / lām, one scalar each) · `Root` · `RootInForm` · `RootForm` · `EnglishForms`. `Lexicon/`: `LexiconService.load()` (enum-keyed decode, declared-type-vs-radicals check, duplicates and a bāb on a mazīd form refused — fails loudly), `root(forKey:)`, `candidates`, `stockedTypes`, and `classify` in its own file. `availableTypes` moved to 0.5, which owns `hasEngine` | 0.2 |
| 0.4 | **ArabicText** ✅ | `Text/ArabicText.swift`: `clusters` (a word as letters-with-marks, `[Character]`) and `firstDifferingCluster` (`Int?`, nil when the words match). Same split as the JS segmenter on all 36,807 distinct corpus words | — |
| 0.5 | **The seam** ✅ | `Models/ConjugationSpec` (root + form + `ChartShape`). `Conjugation/`: `VerbTypeConjugator` (internal protocol; `conjugateTable` and `recognitionCitation` have defaults), `ConjugationService` (the router and every precondition: `conjugate`, `fullTable`, `derivedNoun`, `conjugates`, `hasPassive`, plus `hasEngine` internal), `+Citation` (`citation`), `+Wazn` (`waznRoot`, `waznOf`, `waznOfDerived`, `waznCitation`), `EngineBacking` (`engineBacking(for:)`, one row per group). `Lexicon/ContentGate` (`ContentGate`, `availableTypes(gate:conjugation:)`). `Grammar/SharedGrammar` begins with the two facts the service reads: `VerbForm.facts` and `iftiaalAssimilatingFaa`. The service is built from stand-ins in tests, and its precondition set is checked against all 578 root-forms × 9 charts in the corpus. **The API freezes here** | 0.2, 0.3 |
| 0.6 | **The stand-in** ✅ | `Conjugation/Corpus/`: `GoldenCorpus` (decodes `golden-corpus.json` and is its one validator: the nine charts, every slot, every noun type, the pattern bāb rule), `CorpusConjugator` (the lookup; until 0.8 the reference root was found by its letters), `ContentHash`. `ConjugationService+Load`: `load()`, the first public way to make a service — it checks the corpus was exported from the bundled `roots.json`, then fills the registry from `engineBacking`. The exporter now writes `null` for "no citation" (it wrote `""`). Exit met: all 69,974 cells, 593 citations and every derived noun come back through the public service exactly as the corpus holds them | 0.1, 0.5 |
| 0.7 | **Shared grammar + templates** ✅ — *you read this (R0)* | `GrammarTypes`, the rest of `SharedGrammar` (`PREFIX_LETTERS`, `MUDARI_PREFIX_HARAKA`, the ending notation — `FormFacts` and `iftiaalAssimilatingFaa` already exist from 0.5), scalar-level `Templates` (Traps 1–3 fixed here once) — built as `Conjugation/Engines/Templates.swift` (`fill`, `joinEnding`, `amrOpening`, `unmarkMaddLetters`, `norm`), `Models/GrammarTypes.swift` (`Vocalization`, `Affix`, `MudariPrefixHaraka`), `Models/Marks.swift`, and the prefix letter and ḥaraka in `Grammar/SharedGrammar.swift`; checked scalar by scalar against the JS and over every corpus word | 0.5 |
| 0.8 | **Sālim** ✅ — *you read this (R1)* | `Grammar/SalimGrammar.swift` (stems, the four ending sets, noun stems), `Conjugation/Engines/SalimConjugator.swift` (`conjugate`, `derivedNoun`, `recognitionCitation`); `StemChart`, `EndingSet` and `ChartShape.stemChart` / `.endingSet` in `SharedGrammar`; `engineBacking(.salim) = .engine` and the registry entry. Exit met: zero diff over sālim's 11,150 words (116 root-forms), 304 nouns, 115 citations and all 15 patterns; the stem and word assertions ported from `smoke.mjs`; the chart audit `docs/audit/salim-charts.md`, rendered by the engine and checked by a test. The corpus's pattern lookup went: the reference root is sālim, so the engine builds every pattern | 0.7 |

**Exit:** the public service answers everything the JS did; sālim is generated, the rest looked up; only
`ConjugationService` is `public` among the engine types.

### S1 · Tables — the first real screen

*State: S1 done (1.1 – 1.5).* Unblocked by 0.6.

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 1.1 | **Settings and the content gate** ✅ | `Awzan/Services/Settings/`: `Setting<Value>` (a typed key: saved name, audience, initial value, label), `SettingID` (the saved names, pinned), `SettingsTable` (the rows), `Settings` (`@Observable`; `settings[.compareCharts]` reads a `Bool`, `settings[.appearance] = .night` is saved as a difference in `UserDefaults`), `ContentGate(from:)` (the one place a setting's name meets a gate's). The six dev flags, `appearance`, `defaultQuizLength`. `AwzanTests`: the app target's first test target. `playableTypes` is *not* here: it needs the lexicon and the service, so 1.2 composes it from `ContentGate(from:)` and `availableTypes` | 0.2, 0.5 |
| 1.2 | **Composition root + tab shell** ✅ | `Awzan/App/`: `AppModel` (`@Observable`: the one `LexiconService`, `ConjugationService` and `Settings`, `selectedTab`, and `playableTypes` = `lexicon.availableTypes(gate: ContentGate(from: settings), conjugation:)` — the *result* the quiz layer takes and never learns gating exists), `AppTab` (the four tabs, pinned), `RootView` (the `TabView`, four empty tabs, applies `appearance`), `AppRoot` (the tabs, or the load error on screen), `Appearance+ColorScheme`. `load()` runs synchronously in `AwzanApp.init`, 0.15 s in a debug build. The classic docked tab bar is kept with `UIDesignRequiresCompatibility` (D-81) | 0.3, 0.5, 1.1 |
| 1.3 | **`TablesModel`** ✅ | `Features/Tables/`: `TablesModel` (`@Observable`, held by `AppModel.tables`): `stage` (searching, or reading a `ChosenVerb`), the three remembered pickers, `isTableOpen`; `results` (playable verbs, alphabet order, each row a verb), `verbName`, `forms` (a chip with its pattern for every form), `majhulGap` (why majhūl is off, as data), `chart` (`.missing` / `.waiting(line)` / `.open(line, rows)`). Any change to the verb or a picker puts the table away. `SarfCore`: `ConjugationService.waznName` (a chip's pattern). Headless tests on the real lexicon and corpus | 1.2 |
| 1.4 | **Tables sections** ✅ | `Features/Tables/`: `WordBarSection`, `VerbResultsSection`, `FormChipsSection`, `ChartPickersSection`, `ChartLineSection`, each a thin view over `TablesModel` with a preview; `TablesWording` and `TablesSegments` (what they write and offer, tested); a debug page of ten states (`AWZAN_GALLERY=tables`, removed in 1.5). `SarfQuiz/Glossary`: `Term` and `.term` on `Tense`, `Voice`, `Mood`, `VerbTypeGroup` (pulled forward from 4.1). `SectionLabel` joins the design system | 1.3, D2 |
| 1.5 | **`TablesScreen`** ✅ | `Features/Tables/`: `TablesScreen` (the order of the sections, one scroll view, the table scrolled into view when it opens) and `ChartTableSection` (`ParadigmList` over the model's rows). `SarfQuiz/Glossary`: the 14 pronouns. `RootView` mounts it on the Tables tab. Checked with taps on the simulator, every stocked verb type, Paper and Night. Found and fixed by doing so: `ParadigmList`'s pronoun inline, the first-open ✕ clears text, the search field focuses when opened from a verb. The 1.4 debug page is removed | 1.4 |

### S2 · Quiz vocabulary (`SarfQuiz/Models`) — the nouns, no behaviour

*State: 2.1 done.* The object chain is **QuizPlan → WordPool → QuizRun → Question → Answer**; S2 builds
the three nouns that have no logic of their own.

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 2.1 | **`WordSpec` + `QuizPlan`** ✅ | `SarfQuiz/Models/`: `QuizType` (the four saved ids); `WordSpec` (`rootKey`, `form`, `verbType`, `bab`, and a `position` that is `.chartCell(shape, slot)` or `.derivedNoun(type)`, with `tense`, `voice`, `mood`, `slot`, `derivedNounType` read off it); `QuizPlan` (axes are `Set`s, no defaults, an empty axis admits nothing; `Length { fixed(Int), endless }`; `charts`, which replaces `planCharts`; saved as lists in case order; `Encodable` only); `restore(from:playableTypes:)` replaces `planFrom` — the only way a saved plan comes back — and returns the plan with a typed list of what was dropped, refusing an unknown quiz type or length instead of defaulting them. `charts` equals the JS `planCharts` on all 256 axis combinations; the saved shapes are pinned | 0.2 |
| 2.2 | **Question types** | `Prompt` and `Response` as tagged unions, `AnswerOption`, `Feedback`, `Question` — the exhaustive `switch` replaces the `CARDS` table | 2.1 |
| 2.3 | **`Answer` + `Grading`** | an answer *embeds* the question that produced it (`TECHNICAL_PLAN` B.3); `grade()` is the only judge of correctness. Property tests | 2.2, 0.4 |

### S3 · Pool and rules — the gruesome core

*State: not started.* Mitigation in full below. Ends with a **synchronous walkthrough**, signed off — a merged
PR does not count.

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 3.1 | **`RandomSource` + `WordPool`** | an injectable RNG (tests become deterministic); the joint-axis draw; runs off the main actor. **Pool-parity fixture** over the 6 canonical plans | 2.1, 0.6 |
| 3.2 | **`ParseAxes`** | the declarative axis registry — each axis's `select` mode and its live/dead rule | 2.2 |
| 3.3 | **`Relevance`** | `QUESTION_RULES`, `relevance(pool)`, `possibleQuestions`. Only *decides*; it builds nothing | 3.1, 3.2 |

### S4 · Builders and the Quiz screen

*State: not started.* Builders go in the order that makes each diff teach the next: every one adds exactly one
idea to the one before.

| # | Chunk | Adds | Builds on |
|---|---|---|---|
| 4.1 | **Copy** — `Glossary`, `MeaningService` | labels, English readings, the governing-particle registry. Data only. (`Term` and the tense, voice, mood and verb-type names are already in from 1.4) | 2.2 |
| 4.2 | **`produce`** | the first builder: a spec prompt, an *input* response | 4.1 |
| 4.3 | **`fromMeaning`** | a *choice* response with one correct answer | 4.2 |
| 4.4 | **`derived`** (three kinds) | one draw shared by three questions | 4.3 |
| 4.5 | **`parse`** | the composite: several axes at once, over `ParseAxes` | 4.4, 3.2 |
| 4.6 | **Dispatch** — `buildFor(pool)` | joins the rules (3.3) to the builders. The first moment a pool becomes a question | 3.3, 4.2–4.5 |
| 4.7 | **`QuizRun`** | the question stream and answer recording; `@Observable @MainActor` | 4.6, 2.3 |
| 4.8 | **Tips** | a declarative table keyed on the *confusion* in an `Answer` | 2.3 |
| 4.9 | **Drills** | presets → plans; Home's source | 3.1 |
| 4.10 | **`QuizModel`** | what the screen shows, *derived* from `QuizRun` (option states are computed, never applied) | 4.7 |
| 4.11 | **Prompt cards** | one view per prompt kind, an exhaustive `switch` | 2.2, D2 |
| 4.12 | **Answer sheets** | choice · input · parse axes — one view per response mode | 4.11 |
| 4.13 | **`QuizScreen`** | composition, feedback, the full-table peek; driven by a hardcoded debug plan | 4.8–4.12 |

### S5 · Practice

*State: not started.* Built directly from `product-spec/screens/03-practice.md`; the screen mutates a draft and
makes the one `draftPlan()` call — no screen builds a plan.

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 5.1 | **`PlanDraft`** | a value type; `draftPlan()`; verb types stored granular, expanded at the UI boundary | 2.1 |
| 5.2 | **Live recount** | the off-main-actor, cancellable pool count behind every chip tap | 3.1, 5.1 |
| 5.3 | **`PracticeModel`** | draft + recount result | 5.1, 5.2 |
| 5.4 | **Setup sections** | chart scope · verb-type chips · form chips | 5.3, D2 |
| 5.5 | **`SetupBar`** | the pinned "this setup asks" panel | 3.3, 5.3 |
| 5.6 | **`PracticeScreen`** | composition; Start → the quiz | 5.4, 5.5, 4.13 |

### S6 · Results

*State: not started.*

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 6.1 | **`ResultsModel`** | misses, score, by-question, vocabulary — all read off the finished run's `Answer`s | 4.7 |
| 6.2 | **Results sections** | one per region of the spec | 6.1 |
| 6.3 | **`ResultsScreen`** | composition | 6.2 |

### S7 · History and Home

*State: not started.*

| # | Chunk | Owns | Builds on |
|---|---|---|---|
| 7.1 | **Persisted entities** | SwiftData records; flat stored columns beside the embedded answer blob | 2.3 |
| 7.2 | **`HistoryService`** | a finished run → records | 7.1, 4.7 |
| 7.3 | **`StatsService`** | queries; the streak on the **local** calendar day (the JS used UTC) | 7.1 |
| 7.4 | **Home sections** | `StatStrip`, `DrillCard`, the quote | 7.3, 4.9 |
| 7.5 | **`HomeScreen`** | composition | 7.4 |

### S8 · More

*State: not started.* No design yet (Q-09), no dependencies — filler whenever another slice stalls.
8.1 settings form, 8.2 about, 8.3 the debug section showing each group's backing and read state.

**Exit per screen:** matches its `product-spec/screens/*.md` acceptance checklist; correct in Paper and
Night with no hardcoded colour.

---

## Lane R — the engines, and your reading

Lane R touches only `SarfCore/Grammar/`, `SarfCore/Conjugation/Engines/` and their tests, and depends on
Lane A only through S0's protocol — so the two lanes can run as separate sessions without colliding.

**The gate on every unit** — all four, in this order:

1. **Zero diff** against that group's words in the corpus, with the count stated.
2. The **parity assertions** covering the group, ported verbatim from `smoke.mjs` (hand-typed independently of
   the templates, so agreement means both are almost certainly right).
3. A **chart-audit snapshot** — every form × chart rendered as a table, so you can read output against the
   madrasa handout as well as reading code.
4. The **flip**: `ENGINE_BACKING[group] = .engine`. Then it is yours to read.

Read each unit grammar-first, against the paper chart; the conjugator second.

| Unit | Backing flips | What you read | JS lines |
|---|---|---|---|
| **R0** | — | `templates`, `shared-grammar`, the service router (`conjugation-service.js`) | 692 |
| **R1** | sālim | `salim-grammar` + `salim-conjugator` | 292 |
| **R2** | muḍāʿaf | `mudaaf-grammar` + `mudaaf-conjugator` | 410 |
| **R3** | mahmūz | `mahmuz-grammar` + `mahmuz-conjugator` + **`hamza-seating`** | 238 + 165 |
| **R4** | mithāl | `mithal-grammar` + `mithal-conjugator` (runs the seating pass) | 447 |
| **R5** | ajwaf | `ajwaf-grammar` + `ajwaf-conjugator` | 419 |
| **R6** | nāqiṣ | `naqis-grammar` + `naqis-conjugator` (Trap 4; seating pass) | 883 |
| **R7** | lafīf | JS engine first, then Swift; corpus regenerated as a reviewed diff | — |

The order runs easiest to hardest and each unit is one sitting. R0 and R1 land with S0; the rest run beside
Lane A. **Review state** is tracked in the debug section of More (S8.3) and nowhere else in the app.

---

## How the SwiftUI code is cut

SwiftUI is declarative in the way React is: a view is a function from state to a description of the screen,
re-run by the framework when the state it *read* changes (`PORT_INVENTORY.md` §2.1). The boundaries follow
that. Four layers; every file is in exactly one.

| Layer | Is | React analogue | Rule |
|---|---|---|---|
| **DesignSystem/** (exists) | stateless components — `WordBar`, `Chip`, `SegmentedRow`… | a component library | takes plain values and closures; knows no domain type |
| **Sections/** | one visually distinct region of one screen | a presentational component | takes the narrowest thing it needs; calls no service, runs no conjugation |
| **`XScreen`** | the screen's composition | a container component | lays sections out and wires intents; no logic beyond that |
| **`XModel`** | `@Observable @MainActor` class, one per screen | a store / custom hook | the **only** layer that calls `SarfCore`, `SarfQuiz` or a service; holds state, intents and derived display state; testable with no UI |

```
Features/Tables/
  TablesModel.swift        state + what can happen to it            ← read first
  TablesScreen.swift       what is on the screen                    ← read second
  Sections/                RootSearch · FormChips · ChartControls   ← read third, with their previews
```

- **Split a section** when a region is named in the spec's screen description, is repeated, has its own
  state to preview, or a view file passes ~150 lines. A screen that needs more is missing a section.
- **State is derived, never applied.** After an answer, an option is *computed* idle / selected / correct /
  wrong / dimmed from the run (`PORT_INVENTORY.md` §2.4); a view never reaches into one that was rendered.
- **Every section has `#Preview`s** for its interesting states (idle, selected, answered-wrong, Night, the
  largest Dynamic Type). They are the Storybook: reviewing a section is looking at its previews plus ~40
  lines, without driving the app to that state.
- **Reading order for any screen:** model → screen → sections → design system only if unfamiliar. The model
  note for the slice lists them in that order.
- **Where it differs from React:** views are cheap value types the framework re-evaluates for you, and
  observation tracks what a `body` *read*, so there are no selectors, memoisation or dependency arrays;
  async work is `.task`, not an effect. Navigation is a `NavigationStack` path, not a boolean.

---

## Review tiers

| Module | Tier | Why |
|---|---|---|
| Engines — grammar, conjugators, `Templates`, `ConjugationService` | **your full read** (Lane R) | the correctness of the product; gated four ways before it reaches you |
| `Vocabulary`, `Root`, `LexiconService`, `ArabicText` | model note + skim | mechanical, but every later diff leans on them |
| `WordPool`, `Relevance`, `QuizRun` | **gruesome** — synchronous walkthrough | the pool walk is off-main-actor and the builders sample randomly, so the corpus technique doesn't diff them |
| `QuizPlan`, `Question`, `Grading`, builders, `Drills`, tips | model note + skim | mostly tagged unions and string tables once the parse card landed |
| `Settings`, history, stats | model note + skim | storage backend swap, shape preserved |
| Screens | visual, against `product-spec/screens/` | rewritten, not ported — checked on a device, not diffed |

### Mitigating the gruesome layer (S3 + 4.6)

1. **Already shrunk in JS** (Track P). 2. **Its own package, no UI imports** — `SarfQuiz` cannot import SwiftUI.
3. **A pool-parity fixture**: for the 6 canonical plans measured in `03-practice.md` (1,400 / 2,548 / 700 /
   2,100 / 300 / 5,396 cells), dump JS's `{cells, varies.*, live/dead axes}` and assert Swift matches.
4. **Property tests for the builders** — the doer's correct set is exactly the slots with identical text;
   every axis's correct set is non-empty; a card never ships missing a live axis. 5. **Port literally first**,
   refactor in its own commit. 6. **One synchronous walkthrough** of `relevance` + `word-pool` + the dispatch
   beside their Swift, as S3's exit criterion.

---

## Risks

| Risk | Why | Mitigation |
|---|---|---|
| **Lane R is the step with no visible payoff** | Nothing in the running app changes when an engine flips; it is the one that drifts | Four-part gate per unit; the debug section makes unread engines visible rather than forgotten |
| **A stale corpus is quietly believed** | The lexicon is edited often | One command emits both files; a content hash fails the launch; the diff is reviewed |
| **A demo build runs words nobody generated** | That is what the stand-in is | Rule 5: the backing is shown in More, and the trade-off is a named comment on `ENGINE_BACKING` |
| **S3 has no payoff until Results and Home read history** | Easy to under-scope | Fixture + property tests + signed-off walkthrough are its exit, not "PR merged" |
| **The joint-axis draw over-constrains a narrow pool** | 69.8% success on the *widest* pool (measured 2026-09-21, not re-measured) | Specified in `PARSE_CARD_PLAN_v1.md`: retire the axis for the session and say so; never silently drop a row |
| **Practice has no JS rehearsal** | The live recount-per-chip UX is felt out in Swift first | 5.2 builds the off-main-actor recount from the start (`product-spec/reference/platform.md`) |

## Follow-ups this plan names but does not do

- **Segmented output** (prefix / stem / suffix, D-61). Decide before R7 whether it is wanted; the corpus cannot
  serve it, so features needing it (colouring affixes down a chart, marking the sign after an answer) wait. The
  seam does not block it: it is one more `VerbTypeConjugator` requirement with a default of `nil`, which breaks no
  conjugator — so the freeze at 0.5 did not need to build it.
- **`relevance.js` does two jobs** — deciding which questions are possible, and building one. Swift splits them
  (3.3 and 4.6) along the seam the file's own exports already show; if the walkthrough finds that wrong, say so
  there.
- **`bundle.css`'s off-scale text sizes** — fold back into the generator (see Corrections).
- **Q-09** — More has no design yet.
- **S0.2 left these out on purpose**, each for the slice that first needs it: `MOOD_DISTINCT_SLOTS` (read by the
  nāqiṣ engine and the parse card — lands with whichever is first, R6 or S3); `SEEGAH_TYPES` (grammar content —
  0.7); `MAZEED_IDS` (drills only — S3); `QUIZ_TYPE_IDS` (SarfQuiz — S2); `HARAKA_NAMES` (display strings —
  Glossary); the sukūn / shadda scalars (0.7, with the first template that writes one); `PronounSlot`
  person / gender / number accessors (no JS code parses a slot, so none until a consumer does).
- **`arabic-text.js` documents `firstDifferingCluster` wrongly.** Its comment says -1 means "one word is a prefix of
  the other"; the code returns the shorter length for a prefix and -1 only for identical words. Swift returns `nil`
  for identical words (no `-1` sentinel) and follows the code. The JS comment should be fixed when the JS is next
  touched.
- **99 mazīd forms record a `masdar` nothing reads.** `conjugation-service.js:288` uses `usage.masdar` for Form I
  only, and `roots.js`'s header says mazīd maṣādir come from templates — yet the lexicon carries one on 99 mazīd
  forms (II 29, V 21, IV 16, X 10, VIII 8, III 7, VI 7, VII 1; mostly nāqiṣ). `RootForm` carries them
  unchanged. Decide: delete them from the lexicon, or use them as a cross-check against the template's output
  (which would make them worth keeping).
- **`Radicals` names its letters `fa` / `ayn` / `lam`** where the JS has an array indexed 0–2 and the plan's
  earlier sketch had `[Character]`. The weak-type names are positions (mithāl = weak fāʾ), so an engine reading
  `radicals.ayn` is reading the grammar, and "exactly three" is enforced once at decode. If it reads as too
  clever in the engines, `[Unicode.Scalar]` is a one-file revert.
- **`DEFAULT_BAB` is not ported.** `quiz/builders/derived.js:105` fills a missing bāb with `au` when it builds a
  decoy. Swift needs no bāb for it: the noun a root would have in a form it isn't used in is made with no bāb,
  because no derived noun's pattern reads one (`ConjugationService+AsIfInForm.swift`). So Form I is offered as a
  wrong form for a root with no Form I, as the JS does (ledger D8), and nothing guesses `au`.
- **The stored field `derivedKind`** (product-spec, ARCHITECTURE) names a value of type `DerivedNounType`. Settled
  in 2.1: the Swift field is `derivedNounType`, and `TECHNICAL_PLAN` says so. `product-spec/reference/history-and-stats.md`
  and `ARCHITECTURE.md` still say `derivedKind`; they describe the prototype and the spec, and are left as they are.
- **The JS still has two lafīf groups.** `VerbTypeGroup` in Swift has one (`.lafif`, covering `lafifMafruq` and
  `lafifMaqrun`) — the owner's call, 2026-10-29, and it matches `product-spec/reference/content.md` (one
  `lafifVerbs` flag, "two names to a student"). `vocabulary.js` (`VERB_TYPE_GROUP`, `VERB_TYPE_GROUP_IDS`, and the
  comment that calls lafīf "the exception") plus `glossary.js`, `quiz/drills.js`, `lexicon-service.js`,
  `roots/lafif.js` and `smoke.mjs` still treat them as two. Nothing is user-visible while lafīf is flagged off, so
  this waits for R7 unless you want the prototype aligned sooner.
- **`VerbTypeGroup` is not `Codable`**, on purpose: carrying a group into plan data killed a Home drill in the
  prototype. If a persisted draft ever needs a chip selection, add the conformance as a visible diff and store
  `verbTypes`.
- **S0.5 changed these against the JS and the earlier sketches** (all in `docs/notes/00-foundations.md` 0.5):
  `citation` returns `String?` where the JS and `PORT_INVENTORY` §3.4 said `''` / `String`; the "māḍī only"
  half-citation is not ported (the corpus has none — a test pins it, and the fixtures it served are gone);
  `citation` of a form the root does not use is `nil` (the JS built a Form IX citation for any sālim root);
  `waznOf` takes `(form, shape, slot, bab)` instead of a spec whose root it threw away, and now goes through the
  same preconditions as every other word (the JS skipped them — it only matters for a chart that cannot exist);
  `availableTypes(gate:conjugation:)` takes a `ContentGate` struct, not a `Set<VerbTypeGroup>`.
- **`hasEngine` is internal.** Only `availableTypes` calls it. `product-spec` wants each group's backing visible in
  More's debug section; that is the moment to make `engineBacking(for:)` public, not before.
- **The reference root has no meanings.** `waznRoot` has to be a `Root` (the engines' argument type), so the one
  root with no meaning carries `meanings: []`, as does the made-up form of `root(_:asIfInForm:)`. `quizMeaning`
  stops the app on such a form rather than show a blank; a form decoded from `roots.json` always has at least one
  meaning (2026-12-06, when `gloss` became `meanings`).
- **Two guards say the same thing.** The service declines Form VIII for the seven taa-swallowing first letters;
  the mahmūz grammar's `UNWRITTEN_FORMS` declines ءخذ in Form VIII (the same rule, one letter further). When the
  substitution is written, both come out together — the test list of engine refusals in
  `ConjugationServiceTests` is the third place to update.
- **S0.6 changed these** (all in `docs/notes/00-foundations.md` 0.6): the exporter writes `null` for "no citation"
  where it wrote `""` (three corpus lines, the hash unchanged), and the loader refuses `""`;
  `ConjugationError` stays internal, so `load()` throws errors the app can print but not `catch` by case;
  SHA-256 comes from CommonCrypto, because CryptoKit needs a macOS platform and the packages declare only iOS
  (declaring `.macOS(.v15)` in both is the alternative, and a one-line swap); `ConjugationService.engines` is
  empty, and a group flipped to `.engine` needs its entry there as well as its line in `engineBacking` — `load`
  fails until both are done; `load()` is synchronous, 0.09 s in release and 0.16 s in debug for the 2 MB corpus,
  so which thread runs it is 1.2's call.
- **The hash covers the lexicon, not the engines.** An engine edit with an unchanged `roots.json` leaves the corpus
  stale and the hash satisfied. `node tools/export-content.mjs --check` before a port commit is the only guard; the
  exporter's header says so.
- **S1.1 changed these** (all in `docs/notes/01-tables.md` 1.1): `playableTypes` moved to 1.2 (0.5 had already put
  `availableTypes` in `SarfCore`, so 1.1 is left with the gate and nothing to compose it with); the app target gained
  a test target, `AwzanTests`, hosted in the app, with `SarfCore` linked into it; `QuizLengthChoice` is its own type
  and not S2.1's `QuizPlan.Length` (Settings offers 5 / 10 / 20 / endless, a plan can hold any count; Practice maps
  one to the other); a setting is a typed key, so reading it needs no cast and the wrong type is a compile error.
- **`arabicTextSize` is not a setting yet.** Q-15 settles that Arabic follows Dynamic Type and that there is one
  in-app size setting, but not what its options are, and a guessed list would be saved on devices. It joins
  `SettingsTable` when Q-15 is answered (a `SettingID` case, a row, a line in `Settings.entries`, and the type scale
  reading it). `practiceFlow` is gone for good (product-spec D-69).
- **A new setting is three edits** — a `SettingID` case, a row in `SettingsTable`, a line in `Settings.entries` —
  and only the third can be forgotten without the compiler noticing; `everySettingIsListedOnce` catches it.
- **`availableCharts` and `enginedGroups` are not ported.** The JS marks both `PROTOTYPE ONLY`; only the smoke
  test called them.
- **S1.2 changed these** (all in `docs/notes/01-tables.md` 1.2): `AppModel` is built only by `load()` and has no
  loading state, so a screen never holds an optional lexicon: a failed load is the `Result` in `AwzanApp`, shown as
  an error screen (`AppRoot`); `load()` is synchronous on the main thread (the plan left the thread to this chunk);
  the tab bar is the classic docked one, kept by the Info.plist key `UIDesignRequiresCompatibility`, because iOS 26
  otherwise draws the floating pill that D-08 forbids (D-81, kept on your answer; the key is documented as temporary); the playable
  roots are **136**, not the 135 the spec had counted on 2026-09-21 (the lexicon grew by one root; the spec's four
  mentions are corrected); in a debug build `AWZAN_GALLERY` still shows the design-system gallery, which is no
  longer the app's root.
- **S1.3 changed these** (all in `docs/notes/01-tables.md` 1.3): `playableTypes` reaches `TablesModel` as a function
  (a content switch can change it while the app is open), and `AppModel` holds the model so the choice lasts the
  session; Tables keeps its own `ChosenVerb` because `RootInForm` has no public init (if the quiz wants one shared
  pair, give `RootInForm` a public failable init and drop `ChosenVerb`); the search sorts by Unicode order, checked
  against the alphabet typed out by hand; `ConjugationService.waznName` is new in `SarfCore`; a picker is inert while
  searching; the only reason majhūl can be off is `intransitive`, and a test pins that every form without a passive
  in the lexicon is.
- **Named for later, from 1.3:** (1) when mahmūz is released its roots begin with ء and sort before أدي, where a
  dictionary compares the second letter; (2) a shown verb stays shown if a content switch holds its type back
  (`FUTURE FIX` in `TablesModel`); (3) `LexiconService` does not refuse a root with no forms, and Tables assumes
  every root has one (a test pins it for the real lexicon).
- **S1.4 changed these** (all in `docs/notes/01-tables.md` 1.4): the glossary's first part is in `SarfQuiz` now (`Term`,
  and `.term` on tense, voice, mood and verb-type group), pulled forward from 4.1, which adds the rest; the 14
  pronouns wait for 1.5, which draws the table; the sentences a section writes are functions of the model's values in
  `TablesWording`, the pickers' options are in `TablesSegments`, and the bar's two-way mapping is a static function on
  its section, so all three are tested headless; a form with no chart names itself in the passive reason from its stems;
  a verb with no citation shows its letters in the bar and its row; `ChartPickersSection`, `FormChipsSection` and the
  rows are checked by eye (Paper and Night, ten states) and not by tests.
- **S1.5 changed these** (all in `docs/notes/01-tables.md` 1.5): the 14 pronouns are in the glossary now (4.1 no longer
  owes them); `ParadigmList` draws the pronoun inline (`he هُوَ`), and a row is about 58pt where the design's screenshot
  shows about 49pt (the spec's `arabic-title` word is taller; the design's rows fit `arabic-cell`, your call); the search's
  ✕ clears typed text when there is no verb to return to; `WordBar` focuses its field when the search is opened from a
  chosen verb; the debug page is gone. Not driven by taps: the form chips, the voice and iʿrāb segments, and tapping the
  verb in the bar.
- **Test hygiene, from 1.5:** `AppModelTests` and `SettingsTests` leave an empty saved-settings file per test in the app's
  container. To reset the simulator's saved settings, uninstall the app; `simctl spawn booted defaults` does not reach them.
- **S0.7 changed these** (all in `docs/notes/00-foundations.md` 0.7): the ending notation is typed, `Affix(Vocalization, suffix)`,
  where the JS has `A(h, s)` with a string (`Vocalization` is `.vowel(Haraka)`, `.sukun` or `.unmarked`, the last for the naqis tables' `''`); the prefix
  letter and ḥaraka tables are exhaustive `switch`es on `PronounSlot` and `VerbForm`; `Templates` is an enum of functions;
  `norm` does not take nil; `FORM_META.meanings` is left for 4.1. Traps 1–3 are fixed here once. R1 builds on these shapes,
  so a change to `Vocalization` or `Affix` is cheapest now.
- **S0.8 changed these** (all in `docs/notes/00-foundations.md` 0.8): which stem table and which ending set a chart reads are
  `ChartShape.stemChart` and `.endingSet`, shared, because four JS engines repeat the same `switch`; a stem says whether it
  depends on the bāb (`.template`, `.perBab`, `.noChart`) instead of the reader looking at the table's shape, and each verb
  type defines its own stem type until two share a shape; Form IX's name is built by the sālim engine
  (`recognitionCitation`), not assembled by the service; `CorpusConjugator` lost its pattern lookup and the "no lexicon root
  has ف ع ل" test went with it. Every R-unit now has a chart audit in `docs/audit/<type>-charts.md`, written by
  `ChartAudit` in the tests. Open: where Form IX's stems live once mahmūz is read (R3), and the JS comment above
  `mudari_nasb` that says four rows differ where five do.
- **S2.1 changed these** (all in `docs/notes/02-quiz-vocabulary.md` 2.1): a word's place is an enum, `WordPosition`, where
  the JS has nine nullable fields, and the saved index's columns are computed from it; the plan's axes are `Set`s and the
  plan has no defaults; **an empty axis admits nothing, `forms` and `verbTypes` included, so 3.1's pool does not port the JS
  fallback that reads an empty `types` as "every playable type"**; `restore` refuses an unknown quiz type and a missing or
  bad length where `planFrom` defaulted them to `identify` and 10; `QuizPlan` is not `Decodable`, so a saved plan can only
  come back through `restore`; `Length` is saved as `10` or `"endless"`. Open: whether `product-spec` and `ARCHITECTURE`
  should say `derivedNounType` too.
