# Max-utilisation plan

> **What this is.** A two-week sprint. Your Max plan runs out in about two weeks. Until then, agents write as
> much of the iOS app as they can, many at once. You stay in charge of how the code is shaped, and you keep up
> with everything that gets built.
>
> **What it is not.** It does not replace the other docs. `product-spec/` still says what the app does.
> `IOS_PORT_PLAN.md` still says what each chunk contains. This plan changes only how fast the work goes and who
> writes it. The other plans and docs are left as they are until the last day of the sprint.
>
> **Status: running.** Approved 2026-11-04 with all three of my picks. Wave 0 merged that night; Wave 1 is next.
> Where everything stands is in `docs/max/TRACKER.md`.
>
> **How to read it.** *The idea* and *How you keep up with the code* take about ten minutes, and they are the
> heart of it. *Decisions for you* needs your answers. *The waves* is the schedule. The appendix is reference.

> **Words used here.**
> - A **unit** is one agent's job: one or more chunks from `IOS_PORT_PLAN.md`, one engine, or one batch of fixes.
> - Unit names keep the old numbers. **S** is an app slice (S3.1), **R** is an engine (R2), **D** is design components (D3a).
> - A **wave** is a set of units that run in the same stretch of days.
> - A unit **merges** when I add it to the `max` branch.
> - The **writer** is the agent that builds a unit. The **checker** is a second agent that reviews it.
> - An agent makes **choices**. You make **decisions**.

---

## The idea

1. **Writing needs agents. Reading does not.** Agents write everything they can while you have Max. Your slow,
   line-by-line read of the engines can carry on afterwards, at your own pace.
2. **You own the shape. Agents fill it in.** The shape is the types, the files, and who calls whom. It is small,
   and you read all of it. The logic inside is checked by machines and summed up for you.
3. **Built at the same time, read in order.** Agents work in parallel. Their commits still land in reading order,
   one idea per commit, as chunks do today.
4. **Every unit looks the same.** Same file layout, same card, same checks. Once you know one engine or one
   screen, the rest are that shape with different data.

One unit, start to finish:

```
 you read the         writer agent       gates, then a       you read         walkthrough
 skeleton       ──▶   builds it     ──▶  checker agent  ──▶  its card    ──▶  with me
 (new shapes only)    (own worktree)     (fresh eyes)        (10–20 min)      (end of wave)
```

---

## How you keep up with the code

| What | When | What it gives you |
|---|---|---|
| **Skeletons** | before a new shape is built on | The types and files agents will build against. You can change anything. |
| **Cards** | when a unit merges | What was built, where it lives, what to look at, what to veto. |
| **Walkthroughs** | end of each wave, with me | How the new pieces work together, traced on one real example. |
| **The ledger** | once a day | Every choice an agent made that the docs had not settled. |
| **The map** | when you need to find something | Every Swift file, one line each, in reading order. |
| **Your changes** | whenever you like | Renames, refactors, "this doesn't make sense" — each batch becomes a fix unit. |

Some kinds of unit also need one check of their own, like an engine's charts or driving a screen. *Each kind of
unit* below says which.

### Skeletons — you shape each new type before anything is built on it

A skeleton starts with **the questions its users will ask it**: "the parse builder asks the pool which axes vary",
"Results asks each answer which rule built it". Each is marked *have* or *new*. Then come the types, the function
signatures and the files, each with its doc comment. Every field names the question it answers. There is no logic
inside. I write it from the JS and the spec, and you change what you want.

A skeleton is needed only where a new shape enters the app. Every other unit copies a shape that already exists,
so it starts without waiting for you. There are seven.

| Skeleton | Why it needs you | Read it by |
|---|---|---|
| **Question and Answer** (S2.2–2.3) | Every question builder, the quiz run, Results and History use these types. Every saved answer stores both, so their shape is hard to change later. | end of Wave 0 |
| **Pool, axes and rules** (S3) | The core of the quiz. It is random, and it runs off the main thread. | during Wave 1 |
| **Saved records** (S7.1) | Stored names cannot change later without a migration. | during Wave 1 |
| **The question-builder shape** (S4.2–4.5) | Four question builders are written at once against it. | during Wave 2 |
| **The quiz run** (S4.6–4.7) | A session from first question to last answer, including endless mode, replay and "drill these again". | during Wave 2 |
| **Live recount** (S5.2) | The live question count, redone off the main thread on every chip tap. It is the app's first cancellable background work. | during Wave 2 |
| **The quiz cover** (S4.13) | The app's first full-screen cover. Practice, Home and Results all open it or add to it. | during Wave 3 |

Each skeleton is due while the wave before it is still running, so reading one on time costs no waiting.

Agents may not change a skeleton. If one needs to, it stops that part and finishes the rest. I message you the
same day, and the question sits at the top of the tracker under **Waiting on you**.

### Cards — one page per unit, always the same headings

Every unit ends with a card in `docs/max/cards/<unit>.md`. It is the model note you already know, made one per
unit. A unit that holds several chunks gets one section per chunk.

| Heading | What it says |
|---|---|
| **What it is** | Two or three sentences. |
| **Picture** | One diagram: the entities, and who calls whom. |
| **Builds on** | The types it uses from units that already merged, by name. |
| **Files** | Each file, what it owns, and who uses it. |
| **Read these first** | Three to five places, by symbol name (`WordPool.draw(from:)`), and why each one matters. |
| **Choices to veto** | Each choice, what it could have been instead, and whether later units build on it. |
| **Proof** | The commands run and their numbers, the deliberate breaks, screenshots for a screen. Then **Not checked**: what was not run, tapped or compared, said plainly. |
| **Checker found** | Written by the checker, not the writer: what it flagged, what got fixed, what is left. |
| **Wiring** | Each change to a shared file, as an exact diff. |
| **Leaves for later** | What the next unit must decide, and every `FUTURE FIX` added. |

Places are named by symbol, not line number, so they still point at the right code after later merges.

### Walkthroughs — once per wave, with me

At the end of each wave we spend about forty minutes together. I trace one real example through the new code,
with a diagram and a link to each piece. You ask questions. Any answer worth keeping goes into the card it belongs
to. Each example is chosen to pass through every unit that later units build on.

| Wave | The example we trace | It passes through |
|---|---|---|
| 1 | سَأَلَ through hamza seating and mahmūz. مَدَّ through muḍāʿaf. One Question for "write the māḍī of كَتَبَ, *he*", answered, graded, and drawn with the answer components. | R3a, R3, R2, S2.2–2.3, S4.1, D3-0, D3a |
| 2 | A Practice setup → its pool → its parse axes → which questions it can ask, against the JS numbers. Then how one answer is saved. | S3.1–3.3, S5.1, S7.1 |
| 3 | One whole session in the tests: a plan, ten questions from four builders, the answers, the grades, the saved rows. | S4.2–4.7, S4.10, S7.2, S6.1 |
| 4 | On the simulator: Practice → Start → Quiz → Results → the Home stat. | S4.12–S7.5 |
| 5 | The app on your phone. | everything |

Before each walkthrough, the checker reads every new public name from the wave side by side. It looks for two names
for one thing, and names that drifted from the glossary. What it finds opens the walkthrough.

### The ledger — every choice you didn't make

`docs/max/LEDGER.md` is one table. Agents put their choices on their cards, and I copy them in when I merge.

| # | Unit | The choice | Instead it could | Built on? | Where | Veto |
|---|---|---|---|---|---|---|
| 7 | S4.1 | the parse quiz is called "Parse the word" | "Name the grammar", as the JS has it | no | `Glossary.quizTypeName` | |

- **Read the rows where "Built on?" is yes before the next wave starts.** After that, a veto means redoing the units
  built on it.
- **Skim the rest.**
- **To veto,** tell me the row numbers in chat. I undo them in the next merge.

Your own decisions go in the ledger too, marked **Decided**: what you answered in a skeleton, and what you vetoed.
Every new agent brief carries all the Decided rows, so a Wave 3 agent knows what you decided on day 2.

### The map — where everything lives

`docs/max/MAP.md` lists every Swift file, one line each, by layer, in reading order. Every Swift file already starts
with a one-line comment saying what it is. A small script reads those lines, so the map cannot drift from the code.

### Your changes — renames, refactors, questions

- **Send changes in chat** whenever you like, as many at once as you want. Each batch becomes a fix unit. It passes
  the same gates and gets a card. It merges before the next wave builds on the code it touches.
- **Small edits you make yourself:** commit them on `main` as usual. I bring them into `max` at the next merge.
- **A rename, or a change to code built this wave:** tell me instead. That code is not in your folder yet.

### Your reading budget

| When you read it | What | Hours |
|---|---|---|
| **Before the next wave** | the skeletons, the cards of units others build on, the "built on" ledger rows, and one engine calibration read | ~11 |
| **By the walkthrough** | every other card, and the rest of the ledger | ~4½ |
| **In the walkthroughs** | five sessions with me | ~3½ |
| **After the sprint** | the engines, line by line | your pace |

That is about 19 hours over two weeks, or about an hour and a half a day. The heaviest stretch is days 2–6, when
five skeletons come due.

If you fall more than a day behind on the first row, units built on what you haven't read wait. Everything else
waits for the walkthrough, and nothing expires.

### Where things live

| File | What it is | Who writes it |
|---|---|---|
| `docs/max/TRACKER.md` | every unit and its state, with **Waiting on you** at the top | me, at each merge |
| `docs/max/cards/<unit>.md` | one card per unit | the writer; the checker writes its own section |
| `docs/max/LEDGER.md` | agents' choices and your decisions | me, from the cards |
| `docs/max/MAP.md` | every Swift file, one line each | a script, at each merge |
| `docs/max/CHECKLIST.md` | the rules every writer and checker works to: the house rules in `CLAUDE.md`, plus the ones from your reviews that are only in my notes ("mirror the data", the comment rules, never edit authored data) | me, in Wave 0, adding what you say |
| `docs/WORK_LOG.md` | one short entry per day | me |

---

## Each kind of unit

| Kind | Its files | Copies | You check | Time |
|---|---|---|---|---|
| **Engine** | `<Type>Grammar` (one file per group of tables if over 400 lines) · `<Type>Conjugator` · parity, engine and chart-audit tests · `docs/audit/<type>-charts.md` | sālim | the audit's opening section, **where this type differs from sālim**, against your paper chart | ~15 min |
| **Logic, new shape** | one type per file in `SarfQuiz/<Area>/`, tests beside it | its skeleton | the skeleton before; the card after | ~45 + 20 min |
| **Logic** | the same | `QuizPlan` (S2.1) | the card | ~15 min |
| **Wording** (glossary, tips) | the table and its tests | `Terms` | the table itself. Each tip's trigger is one sentence on the card. | ~10 min |
| **Component** | one file in `DesignSystem/Components/`, a `#Preview` per state, a gallery bench file | `WordBar`, `Chip` | the card's table of each component's init and states, then the gallery in Paper and Night | ~10 min |
| **Screen** | `<X>Model` · `<X>Screen` · sections named after the screen · `<X>Wording` · model tests | Tables | the card's "the screen asks / answered by" table, the screenshots, and the main path driven by you | ~20 min |
| **Prep** (mine) | whatever Wave 0 sets up | — | a card, like any unit. The checker reads it too. | ~15 min |
| **Fix** | the files of the unit it fixes | that unit | its card, which names what you asked for | ~10 min |

**Engines get three extra rules.**

- During Wave 1 you do one **calibration read**: R2's grammar file and the start of its conjugator, about 45
  minutes. Your comments go into the checklist before mithāl and nāqiṣ start.
- Engines get **no tidy-up commit** during the sprint. The literal port is what you read later.
- The **line-by-line read** comes after the sprint, grammar first, then the conjugator.

**Port literally first, then tidy in its own commit** (every kind except engines). The first commit reads line by
line against the JS.

---

## The gates — what a unit passes before you see it

No person is involved in these. A unit that fails one does not merge.

1. **It builds, and every test passes.** Both packages and the app.
2. **The tests catch breaks.** The checker makes at least ten deliberate breaks to the code: a wrong row, a swapped
   case, a dropped condition. Each one must fail a test. The card lists every break. A break nothing catches means
   a test is missing.
3. **It matches its twin.**
   - **Engines:** zero diff against the corpus for that verb type, with the count. The `smoke.mjs` assertions for
     it are ported. The chart audit is written.
   - **Logic with a JS twin:** it matches a JS dump. That is the pool for the six standard plans, and every
     English meaning.
   - **Question builders:** the property tests in `IOS_PORT_PLAN` (*Mitigating the gruesome layer*).
4. **JS touched?** Then all 502 smoke tests pass, `export-content.mjs --check` says "up to date", and the parity
   snapshot diffs to zero.
5. **Screens:** every control tapped, screenshots in Paper and Night, and each line of the spec's acceptance
   checklist matched to a screenshot or marked "not yet".
6. **The checker reads the diff.** It checks the unit against `CHECKLIST.md` item by item, against the spec, and
   against the JS for a literal port. It checks that the card matches the diff. A script lists every file the unit
   changed, and the checker compares that list with the brief's.

---

## How agents stay out of each other's way

- **One unit, one agent, one branch.** Each works in its own git worktree, branched from the tip of `max`.
- **A unit creates files in its own folder.** It edits an existing file only if its brief names it. Two units in
  one wave never name the same file. I check each wave's briefs against each other before it starts.
- **Shared files are mine.** The list is in *Appendix A*. An agent that needs one changed makes the change in a
  separate commit called `wiring: <unit>`, so its own tests can run. I resolve those commits when I merge.
- **Engines are tested before the app uses them.** Until an engine is switched on, the app reads that verb type's
  words from the corpus (`golden-corpus.json`). The tests build the service with the new engine and compare every
  word. Switching an engine on is mine, at merge.
- **Generated files are never merged by hand.** After a merge I regenerate the corpus. Engine units still open
  then catch up to `max` and run their zero diff again.
- **Tests don't fight.** Package tests run on the Mac with `swift test` and need no simulator. App tests run one
  at a time on one simulator kept for agents. A screen agent gets its own simulator to drive. Your booted iPhone 17
  Pro simulator is never touched.
- **Every file name under `ios/Awzan` is unique**, because the whole app is one module. A section's name starts
  with its screen's name.
- **At most eight agents run at once.** The cold app build I time in Wave 0 may lower that.

---

## The waves

```
 Wave 0       Wave 1            Wave 2             Wave 3                Wave 4            Wave 5
 set up  ──▶  the leaves   ──▶  the quiz core ──▶  builders and the ──▶  the screens  ──▶  play it,
 day 1        days 1–3          days 3–6           run · days 6–9        days 9–12         fix it · 12–14
```

A wave starts when the wave before it has merged. Some units also wait for another unit in the same wave. The
**Waits for** column says which. The days are a guess. The order is the plan.

### Wave 0 · Set up — day 1

**First,** S2.1 is committed on its own branch, with its doc edits. **Then** I cut `max` from it. No agent starts
before both. (`main` stays put until you say go: ledger row 7.)

**You:**

- Commit S2.1, or tell me to.
- Answer the three decisions below.
- Read the Question and Answer skeleton.
- Hold lexicon edits during a wave, or tell me before you make one. Every engine's word counts depend on it.

**Me**, all on one prep card:

- **The sprint files:** the `max` folder, the tracker, the ledger, the map and its script, the card template, and
  the checklist.
- **Engine prep,** so no two engine agents edit the same file:
  - a shared test helper that compares an engine with the corpus;
  - `SEEGAH_TYPES` (the verb-ending classes) and `MOOD_DISTINCT_SLOTS`, added to `SarfCore`;
  - a way for tests to run an engine the app does not use yet.
- **Design prep:** the token generator writes the shadow tokens. The gallery is split into one bench file per family
  of components.
- **App prep:** the app's tests can import `SarfQuiz`. `SarfQuiz`'s tests get a fixtures folder.
- **Machine prep:** one simulator for agents' app tests. One timed cold app build. `.claude/worktrees/` goes in
  `.gitignore`. Each agent keeps its parity files in its own scratch folder.
- **The Question and Answer skeleton.** It holds the stored ids for the six question kinds and the five parse axes,
  and the `RandomSource` protocol every shuffle takes. It also holds three things the spec needs and the JS lacks:
  typed option keys, every reading of an ambiguous word, and لَمْ / لَنْ kept apart from the verb.

### Wave 1 · The leaves — days 1–3

Eleven units. They need only what exists today, plus D3-0 and R3a, which go first.

| Unit | What gets built | Kind | Waits for |
|---|---|---|---|
| **D3-0** | shared component pieces: answer states, Pill, Meter, SignText, the hint line, and small variants of SectionLabel, MidadButton and SegmentedRow | Component | — |
| **D3a** | answer components: Chip's answer mode, AnswerOption, the axis rows, ParseAxes (ungraded), the typed-answer field | Component | D3-0 |
| **D3b** | quiz components: PromptCard, QuizBar, AnswerSheet, the typed-answer diff, ParadigmGrid, the table peek | Component | D3-0 |
| **D3c** | Practice and Home components: ChartScope, SetupBar, StatStrip, DrillCard, Quote, ListRow, ScreenTitle | Component | D3-0, D3a |
| **R3a** | hamza seating: a pass over the finished word | Engine | — |
| **R3** | mahmūz, 3,588 words to match | Engine | R3a |
| **R2** | muḍāʿaf, 9,622 words | Engine | — |
| **R5** | ajwaf, 8,368 words | Engine | — |
| **S2.2–2.3** | Question, Answer and grading, filling your skeleton | Logic, new shape | — |
| **S4.1** | the glossary, and the English meanings | Wording + logic | — |
| **S8a** | the More tab: its settings rows and About (8.1's Study rows, 8.2) | Screen | — |

**You, while it runs:** the pool, axes and rules skeleton. The saved records skeleton. The R2 calibration read.

### Wave 2 · The quiz core — days 3–6

| Unit | What gets built | Kind | Waits for |
|---|---|---|---|
| **S3.1** | the random source, the word pool, and the pool-parity fixture, with a new JS dump script | Logic, new shape | — |
| **S3.2** | the parse axes | Logic, new shape | S3.1 |
| **S3.3** | relevance: which questions a pool can ask | Logic, new shape | S3.2 |
| **S4.8** | the tips table. Its "every wrong answer gets a tip" test lands with S4.6–4.7. | Wording | — |
| **S5.1** | the Practice draft | Logic | — |
| **S7.1 + 7.3** | the saved records, and the stats queries | Logic, new shape | — |
| **S4.11** | the Quiz screen's prompt-card sections, with previews | Screen | — |
| **R4** | mithāl, 9,864 words | Engine | your R2 read |
| **R6** | nāqiṣ, 11,974 words — the biggest | Engine | your R2 read |

**You, while it runs:** the question-builder shape, the quiz run, and the live recount skeletons.

### Wave 3 · Builders and the run — days 6–9

| Unit | What gets built | Kind | Waits for |
|---|---|---|---|
| **S4.2** | the produce builder | Logic | — |
| **S4.3** | the from-meaning builder | Logic | — |
| **S4.4** | the derived builder. It is the only unit that edits `WordPool.swift`. | Logic | — |
| **S4.5** | the parse builder | Logic | — |
| **S5.2–5.3** | the live recount (in its own file; it only calls the pool), and the Practice model | Logic, new shape | — |
| **S5.4–5.5** | the Practice sections, including the quiz-type cards, and the setup bar | Screen | S5.3 |
| **S4.6–4.7** | dispatch (picking the builder for each question), and the quiz run | Logic, new shape | S4.2–4.5 |
| **S4.9** | the drills behind Home | Logic | S4.6 |
| **S4.10** | the Quiz model | Screen | S4.7 |
| **S7.2** | the history service: saves each answer as it is given | Logic | S4.7 |
| **S6.1** | the Results model | Screen | S7.2 |

The four builders are written at once. They merge in reading order: produce, from meaning, derived, parse.

**You, while it runs:** the quiz cover skeleton.

### Wave 4 · The screens — days 9–12

| Unit | What gets built | Kind | Waits for |
|---|---|---|---|
| **S4.12–4.13** | the answer sheets (one card section each), and the Quiz screen as a full-screen cover | Screen | — |
| **S6.2–6.3** | Results, as the last page inside that cover, with its score line and miss cards | Screen | S4.13, for 6.3 |
| **S5.6** | the Practice screen, and the Arabic keyboard check before a typed quiz | Screen | S4.13 |
| **S7.4–7.5** | the Home screen | Screen | S4.13, for 7.5 |
| **S8b** | the More tab: delete my history (8.1's Your data), and each verb type's engine with whether you have read it (8.3) | Screen | — |

At the end of this wave the app plays from start to finish.

### Wave 5 · Play it, fix it — days 12–14

- **You play the app on your phone.** Each batch of what you find becomes a fix unit.
- **I check every screen against its acceptance checklist,** line by line.
- **A TestFlight build,** if your developer account is ready. The signing is yours.
- **Stretch: R7, lafīf.** No corpus can check it, so it goes in two units.
  - **R7-JS:** the JS first moves to one lafīf group, as you decided on 2026-10-29. Then the JS engine, with smoke
    tests typed from your handout's Form I charts for وقي and طوي. Then the corpus is regenerated, adding lafīf only.
    You read the JS engine before the Swift port starts.
  - **R7-Swift:** zero diff against the new corpus, then switched on.
- **The doc pass.** Your Decided ledger rows go into `product-spec/DECISIONS.md`. The cards are folded into
  `docs/notes/`, one file per slice. `IOS_PORT_PLAN.md` and `PORT_INVENTORY.md` are brought up to date.

---

## If usage runs short

I stop starting units from the bottom of this list first, even mid-wave.

1. The quiz loop: Practice → Quiz → Results.
2. The five engines.
3. Home and History.
4. The More tab, and polish.
5. Lafīf.

The app runs on the corpus the whole time. So an engine that is not ported yet changes nothing you can see.

---

## Decisions for you

Three decisions shape how the sprint runs. Each has my pick first.

### 1 · Where finished work lands

**A — a `max` branch in its own folder. It merges twice a day. `main` moves after each walkthrough.** *(my pick)*
I merge into `max` twice a day, at times you pick (say noon and 6 pm). Between merges, the `max` folder stands still.
You read cards there, as a second VS Code window. After each walkthrough you say go, and `main` jumps forward to
`max` in one step.
*For:* `main` never changes under you, and `max` changes only at known times. *Against:* a unit that waits for
another can lose up to half a day.

**B — straight onto `main`, as each unit passes.**
You open `WordPool.swift` at ten. By eleven, two merges have changed the files around it.
*For:* always current, and no second folder. *Against:* code moves under you, which is why you use worktrees today.

### 2 · Does a skeleton make agents wait?

**A — yes, but only for the seven new shapes.** *(my pick)*
Wave 2's pool agents start only after you have read the pool's types. Mithāl and nāqiṣ start at once, because they
copy sālim.
*For:* a wrong shape is caught before three units build on it. *Against:* a unit waits if its skeleton is not read
when its wave starts.

**B — never. You read skeletons afterwards.**
On day 6 you decide one parse-axis rule should be data, not a function. The pool, relevance and the parse builder
are all built on the function. Three units get redone.
*For:* no unit ever waits. *Against:* the day-6 case.

### 3 · How the agents run

**A — one workflow per wave.** *(my pick)*
Wave 1 is one run of eleven units. Each goes writer → gates → checker → fix, and then I merge it.
*For:* hands-off, the checker can't be skipped, and it uses the least of your quota. *Against:* you can't talk to an
agent while it works. You talk to me, and I pass it on.

**B — one app session per unit, in the sidebar.**
Eleven sessions. You open "R2 muḍāʿaf" and ask it to rename something halfway through.
*For:* you can steer any unit yourself. *Against:* more of your attention, and more quota, since each session
carries its own long history.

With A, any unit you want to steer yourself, most likely a screen, can still run as its own session. Just ask.

### What approving this plan allows

Your standing rule is no commits unless you ask. Approving this plan allows two kinds of commit, and no others.
Agents commit to their own unit branches. I merge those into `max`, and bring your `main` commits into it. `main`
moves only when you say go. Nothing is pushed to GitHub.

---

## What only you can do

- Commit S2.1, or tell me to.
- Read the seven skeletons, and do the R2 calibration read.
- Read the "built on" ledger rows before each wave, and veto in chat.
- Send me your changes.
- Play the app on a real device.
- Sign a TestFlight build.
- Type the lafīf charts from your handout, if R7 happens.
- Hold lexicon edits during a wave, or tell me first.

---

## Risks

| Risk | What we do |
|---|---|
| **Usage runs out mid-wave** | Each unit is on its own branch, so nothing is half-merged. The run resumes, or we cut from the bottom of *If usage runs short*. |
| **A skeleton changes late** | Skeletons are read before anything builds on them. A late change goes in the ledger and becomes a fix unit. |
| **You fall behind** | The first row of the reading budget holds up only the units built on it. The rest waits for the walkthrough. |
| **Tests pass but catch nothing** | The checker's deliberate breaks (gate 2). |
| **Agents drift in style** | The checklist in every brief, fixed layouts, the checker, and your R2 calibration read. |
| **Too many builds at once** | At most eight agents. Package tests need no simulator. The cap is set by a measured cold build. |

---

## Appendix — for reference, not for reading front to back

### A · Shared files

Only I edit these, at merge. An agent's `wiring:` commit proposes the change.

| Area | Files |
|---|---|
| Engines | `EngineBacking.swift` · `ConjugationService.swift` · `ConjugationService+Load.swift` · `SharedGrammar.swift` · `GrammarTypes.swift` · `Templates.swift` · `SalimGrammar.swift` |
| Engine tests | `AvailabilityTests` · `CorpusLoaderTests` · `ConjugationServiceTests` · `StandInTests` · `ChartAuditTests` · `SalimParityTests` |
| Generated | `roots.json` · `golden-corpus.json` · the token files, colour assets and `generate-tokens.mjs` · the test fixtures `web-prototype/tools/dump-*.mjs` writes (`meanings.json`, `plan-pools.json`, `tips.json`, `draft-plans.json`, `derived-nouns-as-if-in-form.json`, `produce-questions.json`, `from-meaning-questions.json`, `derived-questions.json`, `parse-questions.json`, `drill-plans.json`); each script's `--check` runs at every merge |
| App wiring | `AppModel.swift` · `RootView.swift` · `AwzanApp.swift` · `AppRoot.swift` · the settings files · `DesignSystemGallery.swift` |
| Build | `project.pbxproj` · both `Package.swift` files |
| Sprint tools | everything in `ios/tools/` · `docs/max/MAP.md`, `TRACKER.md`, `LEDGER.md` |
| Docs | everything under `docs/` and `product-spec/`, except `docs/max/cards/` and `docs/audit/` |

Two engine switches also break tests, and I fix those at merge. Muḍāʿaf's switch breaks `CorpusLoaderTests`, and
ajwaf's breaks the wiring tests. After the last switch, no verb type is left on the corpus. The stand-in tests then
need another way in, and that is mine too.

### B · Decisions you will meet in the skeletons

You don't need to answer these now. Each comes up where the table says, with a default ready.

| Where | What to decide | Default |
|---|---|---|
| Question and Answer | Is an answer option's key a typed value, or a string like the JS's? | typed |
| Question and Answer | Does the answer sheet list every valid reading of an ambiguous word (the spec), or one (the JS)? | every reading |
| Question and Answer | In a meaning option, is لَمْ / لَنْ kept apart from the verb so it can be coloured (the spec), or joined to it (the JS)? | apart |
| Saved records | What kinds of session are there? Nothing owns this today. | preset · custom · endless · replay · drill-the-misses, in `SarfQuiz` so the run can set it |
| Question-builder shape | For wrong options on a derived-noun question, the JS builds a fake root with every form. Swift can't, because `Root`'s init is internal. | one new `SarfCore` function, "this root's noun as if it had form F", written by me with the skeleton |
| Quiz run | When no word fits every parse axis, one axis is dropped for the rest of the session, and the quiz bar says so. Who owns that? | the quiz run |
| D3a | A graded parse card: one line per right row (the spec), or one shared Arabic line (the design)? | D3a builds the ungraded states. The graded one waits for you. |
| D3b | The prompt card's size after grading has no type style. | reuse `arabicDisplay` |
| D3c | List rows: SwiftUI's own `List`, or a custom group? | a custom group, like Tables' results |
| Engines | The 0.8 note says shared stem types move to `GrammarTypes` once two engines share a shape. R2 and R5 run at the same time. | not during the sprint. Each engine keeps its own until you read them. |
| S8a | Which options does the Arabic text size setting offer (Q-15)? | the setting is left out until you choose |
| Last engine switch | Once every verb type has its own engine, does the shipped app still carry the corpus? | yes, until R7 is done or dropped. The tests keep it as their answer key either way. |

### C · Carried in from the notes

Open items from the notes you have read, now placed in a unit's brief.

| Item | From | Settled by |
|---|---|---|
| Where Form IX's stems live once mahmūz exists | 00-foundations 0.8 | R3 |
| A missing bāb means "no decoy from this form", never `au` (`DEFAULT_BAB`) | IOS_PORT_PLAN follow-ups | S4.4 |
| `ChosenVerb`, or a public init on `RootInForm`, once the quiz needs a root-and-form pair | 01-tables 1.3 | the pool skeleton |
| The hand-drawn shadows in `RootTiles` and `WordBar` | measurement | D3-0, after the shadow tokens |
| `engineBacking(for:)` becomes public | IOS_PORT_PLAN follow-ups | S8b |
| The lafīf tests to change when lafīf gets an engine | 01-tables 1.2 | R7-Swift |
| Tables' `chart` runs 14 conjugations per read once real engines answer | 01-tables 1.3 | measured in Wave 5; a fix unit if slow |
| The wrong JS comment above `mudari_nasb`, and the hamza-seating header that says only mahmūz calls it | 0.8, measurement | the doc pass |
| `PORT_INVENTORY` puts the conjugators in `Conjugation/`, not `Conjugation/Engines/` | measurement | the doc pass |

### D · What measuring found

Four agents measured the remaining work on 2026-11-04 and edited nothing. Three reviewers then read this plan.

- **Baselines.** SarfCore: 234 tests pass. SarfQuiz: 8 pass on `main`, 45 with S2.1. JS smoke: 502 of 502. A cold
  package build in a new worktree takes about 15 s for SarfCore and 8 s for SarfQuiz. A cold app build and test,
  measured in Wave 0: 78 s.
- **Adding a Swift file never edits the project file**, because the project uses synchronized folders. That is what
  makes parallel agents safe.
- **About a dozen "Builds on" entries in `IOS_PORT_PLAN.md` are wrong.** These change the order:
  - the glossary (S4.1) needs only S2.1, so it moves up to Wave 1;
  - the parse axes (S3.2) need the pool and the glossary;
  - the drills (S4.9) need dispatch;
  - Results (S6.1) needs the history service;
  - More's "delete my history" needs the history service, so More is split in two.
- **Five pieces had no owner:**
  - the kind of session — the saved records skeleton (S7.1);
  - building a run (fixed, endless, replay) — the quiz run (S4.6–4.7);
  - "drill these again" over saved answers — the quiz run (S4.6–4.7);
  - the Arabic keyboard check — the Practice screen (S5.6);
  - dropping an axis for a session — the quiz run (S4.6–4.7).
- **About twenty design components don't exist yet.** Track D covered Tables only. They are D3-0 to D3c.
- **Each engine can be checked before it is switched on.** Only the switch touches shared files.
- **Hamza seating comes first.** Mahmūz is built on it. Mithāl needs it for one root (يءس), and nāqiṣ for one (أدي).
- **Lafīf has no JS engine,** no smoke assertions and no corpus. That is why it is a stretch goal.
- **The nāqiṣ grammar will be about 780 lines in Swift,** and muḍāʿaf and ajwaf about 420 each. Each is split by
  group of tables.
