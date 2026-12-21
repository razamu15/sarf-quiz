# Practice

> **Job:** describe a **pool of words**, see — before you tap Start — exactly what that pool will ask and how much of it there is, choose a length, go.
> **Tab:** Practice · **Design:** `guide/04-practice.md`, components *PracticeScreen · ChartScope · Chip*. **The design's pinned setup bar is replaced** by a floating Start row (ledger D101). What a setup asks is a pop-up behind an ? at the start of the floating row (D-102, D-125).
> **Rules for what gets asked:** [`reference/questions.md`](../reference/questions.md) § Relevance. **Content available:** [`reference/content.md`](../reference/content.md).
> **For a student who has not covered everything** the cards hold less, by the rules in [§ Only what is covered](#only-what-is-covered). Everything else here describes the whole screen, which is what a student who has covered everything, or was never asked, sees.

<table>
<tr>
<td align="center"><img src="../../design/midad/screenshots/09-practice.png" width="235"><br><sub><b>09</b> · top of the screen</sub></td>
<td align="center"><img src="../../design/midad/screenshots/10-practice-charts.png" width="235"><br><sub><b>10</b> · scrolled to the charts</sub></td>
<td align="center"><img src="../../design/midad/screenshots/18-practice-night.png" width="235"><br><sub><b>18</b> · Night</sub></td>
</tr>
</table>

> 🔒 **D-69 · This is the Practice iOS builds** — **one scrolling screen with Start always in reach** (a pinned setup bar in the design; a floating row since D101). You chose the design's screen over both layouts the prototype has: the frozen one-screen *classic* (seven chip rows, consequences at the bottom) and the five-page *wizard* (type → verbs → charts → length → Ready page with a sample question). iOS ships **no `practiceFlow` setting**.
> **Kept:** the invariant that **the Practice UI never constructs a plan** (D-34), so any layout can be replaced later with no migration.
> **Dropped with the wizard** (♻️ D-42, all decided in Aug 2026): its **sample question** ("the feature", A2·Q2), its footer **delta line** (A2·Q3 — the design removed it on purpose), the Ready page's **Edit** button, and *always opens at step 1*. A sample-question preview could be added to this screen later as an addition, not a layout.

---

## Anatomy, top to bottom

Since 2026-12-02 the controls sit in **three cards, one open at a time**; a closed card shows its answer as pills and a
one-line helper, and **a closed card hides its helper while another card is open** (kept on purpose, D106).

| # | Section | Control | Notes |
|---|---|---|---|
| 1 | **Title** | serif screen title "Practice" | 🔒 **D105** One line under it: *"Build a quiz on exactly the ṣarf you want to practise."* |
| 2 | **What kind of question** *(card)* | four **cards**, two by two, single-select | Arabic term beside the English, one-line explanation each (D-35). Opens with *"Choose one kind of question for the quiz."* |
| 3 | **Verb type** *(in the Which verbs card)* | chips, multi-select | Sound · Doubled · Assimilated · Hollow · Defective, each with its Arabic. 🔒 **D104** No sentence about hamzated and lafīf verbs. |
| 4 | **Form** *(same card)* | chips, multi-select | Numeral + **wazn** (`II فَعَّلَ`). **Same label, control and chips as the Tables screen's, without IX**, which has no charts to drill (owner, 2026-11-10), **and with Form I as `I مُجَرَّد`**, because Practice spans every bāb where Tables shows one root's (owner, 2026-11-11) — the second place a student picks a form. |
| 5 | **Tense** *(in the Which charts card)* | chips, multi-select | māḍī · muḍāriʿ · amr, each with its Arabic. 🔒 **D-100** **With Derived nouns picked the card reads *Which derived nouns*** and holds one chip group instead: ism fāʿil · ism mafʿūl · maṣdar · ism ẓarf · ism āla, all ticked on first open. The choices are kept and are back on any other kind. |
| 6 | **Iʿrāb** *of the muḍāriʿ* | chips, multi-select | Directly under Tense. marfūʿ · manṣūb · majzūm. |
| 7 | **Voice** | chips, multi-select | maʿrūf · majhūl. |
| 8 | **The ? button** *(floating, while its setting is on, the default)* | a round button at the start of the floating row | 🔒 **D-102 · D-125** Opens the *This setup asks* pop-up. The title row has no button. See below. |
| 9 | **Length and Start** *(floating)* | a length capsule and a Start capsule | 🔒 **D101** Above the tab bar; the page scrolls under them. See below. |

🔒 **D103** **Every sub-heading in an open card** (Verb type, Form, Tense, Iʿrāb, Voice) is 17pt semibold ink with one sentence
under it, in these words:

| Sub-heading | Sentence |
|---|---|
| Verb type | Select verb types you want to include. |
| Form | Select which forms you want to include. |
| Tense | Select the tenses you want to practice. |
| Iʿrāb | Select which endings of the muḍāriʿ you want to include. |
| Voice | Select which voices you want. |

**Quiz-type cards** (verbatim; the **ids never change** — they are written into every stored answer):

| id | Name | Arabic | One line |
|---|---|---|---|
| `identify` | **Break down the word** | تَحْلِيل صَرْفِي | You see a word — name its form, tense, iʿrāb, voice and doer. |
| `produce` | **Write the word** | صِيَاغَة | You're given the grammar — type the Arabic. |
| `derived` | **Derived nouns** | المُشْتَقَّات | From a verb, pick a noun it makes, such as its ism fāʿil or ism ẓarf. |
| `fromMeaning` | **Match the meaning** | مِنَ المَعْنَى | You read an English meaning — choose the Arabic word that says it. |

🔒 **D-35** The type names are yours (recorded in `DECISIONS.md`); the design adopts them. صِيَاغَة, not كِتَابَة: writing is the physical act, *ṣiyāgha* is forming — which is what the user is doing.
🔒 **D-13** **One type per session.** Mixing is deliberately deferred so Results never averages two incomparable skills into one number.

---

## Length and Start — floating above the tab bar

🔒 **D101** The opaque setup bar is gone. Two capsules float over the page, above the tab bar, on a short fade of the
ground colour: the **length** (`5 | 15 | ∞`) and a gold **Start**. The page scrolls under them, and its end clears them.

🔒 **D-125** One row, no tray: `(?) ( 5 | 15 | ∞ ) (  Start  )`. The **?** (SF `info.circle`) is a round raised button as
tall as Start (52pt), with a strong hairline, at the row's start; VoiceOver says *What this setup asks*. No *Asks …* line:
what the setup asks shows only once the ? is tapped. The row, ? included, waits for the first count, so the ? never
opens with nothing to list.

- **Start no longer carries the count.** It reads *Start*, nothing else.
- **The length lives here, not in the body.** Everything above decides *what can be asked*; the length decides *how many
  of those you want* and changes nothing about the pool. **∞** is endless.
- **A setup that cannot start** says why on a line just above the row. 🔒 **D-129** It names the **first empty row in card
  order** to tick (*Select a verb type · a form · a tense · a voice · an iʿrāb · a derived noun*); with every row ticked
  but no word fitting them all, *"Nothing — widen the selection"*; after a Start that drew nothing, *"No question could be
  drawn — widen the selection"*. Start is **disabled but keeps its shape**, and **the ? turns gold** (Start's gold).

## This setup asks — a pop-up behind the ? button

🔒 **D-135** The button's icon is a **question mark in a circle** (SF `questionmark.circle`), not an ⓘ; it is the same button in the same place.

🔒 **D-102 · D-125** With More's **Show what a setup asks** on (the default), an **?** starts the floating row
and opens a short bottom sheet. With it off there is no ?, and the length and Start take the row. **No count shows anywhere on Practice.**

```
This setup asks                                  Done
ASKED       ✓ Form   ✓ Tense   ✓ Pronoun
NOT ASKED   Iʿrāb · muḍāriʿ always marfūʿ   Voice · always maʿrūf
```

- **Asked:** every **live** kind, ticked, by the glossary's label.
- **Not asked:** every **retired** kind with **the value it always takes** in this pool, read off the pool itself
  (`CountedSetup.notAskedKinds` in SarfQuiz). A kind with no value at all (the iʿrāb of a māḍī-only pool) shows its
  rule's reason instead. No Not asked row when every kind is asked.
- It shows the draft as it is when opened. The button is off until the first count lands.
- **A setup that gives no question** (🔒 **D-129**): no Asked or Not asked rows, since they are read off the words and there
  are none. Instead a sentence says why and where to fix it — *You can't start this quiz yet: no tense is selected. Open
  Which charts and tick at least one.* — then each card's picks as its answer reads, under **Question**, **Verbs** and
  **Charts** (or **Nouns**), the empty row showing as *No tense ticked*.
- **No delta line** ("↓ from 10,192 — no longer asking Voice"), as before (D-38).

**For `identify` the count is `≈ real cells in the pool`** — one parse card per cell (D-16, D-72). It is no longer multiplied by
the live kinds, because the kinds are no longer separate questions; they are rows of the one card, and the ticked list beside the
count is what says how many. The other three types still count `cells × live kinds`.
"Real" matters either way: cells the engine answers `null` for (the majhūl of an intransitive verb, the amr outside 2nd person)
are not counted — multiplying dimensions instead once claimed 798 questions where 266 meant anything.

⚠️ **The number on this screen drops by 4–5×** against the old spec, and that is arithmetic, not a loss: 4,200 was 1,400 cells ×
3 kinds. The same 1,400 words are still asked about in the same five ways. **Say *words*, not *questions*, so the drop reads as a
change of unit.**

<details><summary><b>Measured 2026-09-21</b> — sound verbs, forms I · II · X, identify (the design's numbers, re-run against today's lexicon)</summary>

| Setup | ≈ words | *was, × kinds* | Live axes | Retired |
|---|---:|---:|---|---|
| **default:** māḍī + muḍāriʿ · maʿrūf · marfūʿ | **1,400** | *4,200* | Form, Tense, Pronoun | Iʿrāb, Voice |
| + majhūl | **2,548** | *10,192* | Form, Tense, **Voice**, Pronoun | Iʿrāb |
| drop māḍī | **700** | *1,400* | Form, Pronoun | Tense, Iʿrāb, Voice |
| muḍāriʿ only + all three moods | **2,100** | *6,300* | Form, **Iʿrāb**, Pronoun | Tense, Voice |
| amr only | **300** | *600* | Form, Pronoun | Tense, Iʿrāb, Voice |
| every tense, both voices, all moods | **5,396** | *26,980* | all five | — |

**Note what the Form axis does to D-17.** Form is live in *every* row above, because the mock's selection is forms I · II · X.
So a narrowed setup no longer collapses to a single hard question — the card keeps at least Form and Doer. Narrowing still makes
the quiz **harder, not shorter** (D-17), but the floor is higher than it was.

The corpus grows; regenerate rather than trust these — the recipe is the script in `web-prototype/`, run 2026-09-21.
</details>

---

## The axes — one control per axis, and a count that ties them together

🎨 **D-39** Tense, voice and iʿrāb are the axes of **the nine charts that exist** (`CHART_SHAPES`). An earlier draft was a two-axis grid; it was the wrong trade — *a grid has to be read as a grid before you can change one thing, and changing one thing is what people come to this screen to do.* So: **three labelled groups of chips and one line counting the charts they add up to.**

- **A single chart is not selectable.** A plan is tense × voice × iʿrāb; "māḍī majhūl plus muḍāriʿ maʿrūf" cannot be expressed and nothing here suggests it can. If per-chart selection is ever wanted, that is a plan-model change (a set of shapes instead of three arrays) — its own decision.
- **Iʿrāb belongs to the muḍāriʿ** (D-32). Its group sits under Tense, is labelled *"of the muḍāriʿ"*, and **without the muḍāriʿ its chips are off in place (D-101)**. The mood selection is **kept**, so putting the muḍāriʿ back restores it.
  > 🔒 **D-101** closes Q-06: **disabled in place**. The row's sentence becomes *Tick muḍāriʿ to choose iʿrāb.*, in the same slot, so nothing below it moves. Voice does the same for the amr alone.
- **The amr's exception is stated** (D-39). The amr is one chart whatever the voice says. With **only the amr in scope the voice chips disable** and a hint says *"The amr has neither voice nor iʿrāb — it is one chart on its own."*
- **The count** — `N of 9 charts in scope` — is the read-out the grid's cells were.
- 🔒 **D-31** Practice describes a **pool of words, not a set of questions**: the same axes serve all four quiz types, choosing *which chart a word is drawn from* whether you will be asked to read it or write it.

## Verb type and Form — two questions, not one

🎨 **D-41** They were one "Verbs" section, a compound of two independent axes: *which kinds of verb* and *which forms of them*. Each gets a label.

- **Verb types use the terms a student is taught:** Sound سَالِم · Doubled مُضَاعَف · Assimilated مِثَال · Hollow أَجْوَف · Defective نَاقِص.
  **Two layers, deliberately:** the UI offers the group ("Hollow"); the plan stores the **engine types** (`ajwaf_waw` + `ajwaf_ya`). Expand **once, at the UI boundary** (D-33) — carrying a group name into plan data silently killed a Home drill.
- **Form chips lead with the numeral and follow with the wazn**, not the bāb's maṣdar name (shorter, and the wazn is how a form is recognised on sight): `I مُجَرَّد` · `II فَعَّلَ` · `III فَاعَلَ` · `IV أَفْعَلَ` · … · `X اِسْتَفْعَلَ`. Keep the maṣdar names (`بَابُ التَّفْعِيل`) for the Tables header, where there is room.
- **Do not advertise what v1 cannot play.** No mahmūz or lafīf chips, and since **D104** no sentence about them either. Never a disabled chip for a choice that does not exist in this version (a disabled chip means "exists but cannot apply").
- **Bāb is not a control** (D-18) — and since **D-76** it is not a question either. A root's Form I bāb is a lexical fact, so filtering by bāb would really be filtering the roots; and it cannot be read off a single conjugated word. It survives in the answer sheet's explanation.
- **What a quiz asks is not a control either** (D-15). The app decides from the pool; the user only shapes the pool.

> ❓ **Q-13 · Three small Practice gaps.** (a) **Empty selection.** The prototype's pool treats an empty **Form** or **Verb type** row as *"all"* but an empty **Tense** or **Voice** row as *"none"* — an unstated default masking absence, which your rules forbid.
> (b) **Which forms are offered** — the mock shows I–IV and X. (c) **Derived nouns** have no chart, so tense/voice/iʿrāb mean nothing for them.
> **Spec assumes:** (a) **an empty axis admits nothing** — count 0, *"Nothing — widen the selection"*, Start disabled, consistently for every axis; (b) the row offers **every form the engine conjugates: I–VIII and X** (IX is recognition-only, no charts); no per-verb-type disabling — the live count is what tells you a combination is thin;
> (c) choosing *Derived nouns* turns the third card into *Which derived nouns* (D-100); the chart choices are kept for the other kinds.

## Only what is covered

🔒 **D-151** A student part way through sees only the choices they have covered. Each card with something left ends in **one closed line** that names or counts it and opens the [Not covered yet](09-not-covered-yet.md) sheet. With everything covered, or for a student never asked, there is no line and the screen is unchanged.

<table>
<tr>
<td align="center"><img src="../../docs/max/cards/nsf-practice-shots/beginner-light.png" width="200"><br><sub>beginner</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-practice-shots/intermediate-verbs-light.png" width="200"><br><sub>intermediate, verbs open</sub></td>
<td align="center"><img src="../../docs/max/cards/nsf-practice-shots/intermediate-charts-light.png" width="200"><br><sub>intermediate, charts open</sub></td>
</tr>
</table>

The intermediate pictures were taken before the first-open rule below, so fewer chips are ticked in them than the app ticks.

| Card | Shows | Closed line, for example |
|---|---|---|
| **What kind of question** | the kinds that have words. *Derived nouns* only once derived nouns are covered, and the other three only once another table is | none |
| **Which verbs** | on the common verbs, one pill, **Common verbs** كَتَبَ نَصَرَ خَرَجَ, and no chips. Otherwise a chip for each kind and each form covered | *Not covered yet · more verbs, 8 forms* · *3 kinds of verb, 8 forms* · *hollow verbs, Form X* |
| **Which charts** | the Tense, Iʿrāb and Voice chips covered | *Not covered yet · 6 tables* · *the command, the passive, derived nouns* |

- **A row with one covered value is not drawn.** There is nothing to choose. The quiz still uses that value, and the closed card does not name it.
- **One table covered:** *Which charts* shows that table as a card, with its name and first three words, in place of the three rows.
- **A card with nothing to choose does not open.** It has no chevron: its title, what it holds, and the closed line.
- **The closed line names things** when three names or fewer say it, and counts them otherwise. Both passives missing read *the passive*. The kinds of verb are the five on this screen, never *Weak*.
- **The line under a closed card's title** names only the rows it has: *Tick one or more verb types.*, *Tick one or more forms.*, *Choose which tenses and iʿrāb to include.*
- **The Voice row, while off,** names only a tense that is covered: *Tick māḍī to choose a voice.* or *Tick muḍāriʿ to choose a voice.*
- **The *This setup asks* pop-up** leaves out Iʿrāb or Voice when no value of it is covered.

**What is ticked** (Q-34):

| When | Ticked |
|---|---|
| Practice opens and the student has not covered everything | everything covered |
| Practice opens and everything is covered, or the student was never asked | the [defaults on first open](#defaults-on-first-open) |
| A topic is added while the app is open | that topic too, whole: its tense, voice and iʿrāb, even where one had been unticked |
| A topic is taken out | it is dropped. A row this empties is filled with what is still covered. A row the student emptied stays empty |

A plan is tense × voice × iʿrāb (D-39), so it can't hold a loose set of tables. A student who has covered the past passive and the present, but not the present passive, can be asked the present passive (Q-33).

## The tour — on the first visit

🔒 **D-127** The first time Practice opens (after the welcome screen), a tour explains that the three cards are settings of
one quiz. Each step dims and blurs everything but one part, and puts a box beside it: a bold line, a sentence, `n of 7`,
**Skip** and **Next** (**Done** on the last).

| # | Lights | Title | Line |
|---|---|---|---|
| 1 | nothing: the box sits in the middle | Build your own quiz | Each section allows you to change what you are tested on. |
| 2 | What kind of question | What kind of question | Select between multiple choice, writing out a word and others. |
| 3 | Which verbs | Which verbs | Then narrow down which type of verbs the quiz should include. |
| 4 | Which charts | Which charts | Now select which parts of a verb you want to test yourself on. |
| 5 | Which charts, **opened by the tour** | Tick more for a wider mix | Each row narrows the quiz. The more you tick, the more kinds of words you'll be asked about. |
| 6 | the ? | What this setup asks | Tap ? to see which parts of the word you'll be asked, and which stay fixed. |
| 7 | the length and Start | Then press start | Pick the quiz length and tap Start. |

- **Derived nouns:** step 4 reads *Which derived nouns* / *Now select which derived nouns of a verb you want to test yourself on.*, and there is no step 5 (six steps).
- **? off** (*Show what a setup asks*): no step 6.
- **A card with nothing to choose:** step 3 reads *These are the verbs you've covered. When you've been taught more, add them here.* Step 4 reads *This is the table you've covered. When you've been taught the next one, add it here.*, and there is no step 5.
- The tour waits until the welcome, the level question and the list are down.
- The steps are fixed when the tour starts: the tour **takes every tap on the page but its box's**, so the quiz type and the setting can't change under it.
- **The tab bar stays clear, sharp and in reach.** On another tab the tour waits, and picks up at the same step back on Practice.
- Step 5 opens the card and scrolls it above the row; leaving the step (Next or Skip) closes it again and goes back to the top.
- **Blur:** the page's parts that aren't lit, by the pop-ups' blur (`popUpBlur`).
- Ends for good at Done or Skip, kept under `guides.practice`; *Show the guides again* on More's debug page brings it back. A screenshot launch holds it back, as it does the other guides.

## Defaults on first open

For a student who has covered everything, or was never asked. Anyone else opens with everything they have covered ticked ([§ Only what is covered](#only-what-is-covered)).

*identify · sound · forms I, II, X · māḍī + muḍāriʿ · marfūʿ · maʿrūf · length = the "default quiz length" setting (10)* — matching the design's mock. The draft **persists for the app session** and is **not** persisted across launches (prototype behaviour; nothing in the design says otherwise).

## Starting

1. If the type is **Write the word**, run the **Arabic keyboard check** first (`02-quiz.md`).
2. **`draft.plan()` — the single call that builds a plan** (D-34). Neither the chips nor any future wizard may construct one. That is what makes any layout deletable with no migration.
3. Build the session and present the quiz cover. Mode = **`custom`**, or **`endless`** when the length is ∞. The plan is stored **verbatim** with the session — it is what *Same setup again* replays.
4. A stored plan is **validated on the way back in** (`planFrom`): a verb type or form that no longer exists is **dropped, and the user is told** ("3 verb types from this session are no longer available") rather than quietly running a smaller quiz.

The old `alert("No questions possible")` is **unreachable by design**: Start is disabled whenever the pool is empty.

---

## What is deliberately not on this screen

| Not here | Because |
|---|---|
| **Recent setups** | 🎨 D-40 The screen is for building a setup; a shelf of old ones competes with it. *Cost, said aloud:* with no "resume", changing one chip on session five means re-walking the screen — recents were the cheap answer. **Home** is where "what do I do now" lives, and a session's stored plan makes it a small addition later. |
| **Presets** | 🔒 D-37 The chips express any preset in two taps; Home carries the three presets. |
| **A chart picker** | D-39 — axes, not charts. |
| **A question-kind picker** | D-15 — relevance decides. |
| **A bāb picker** | D-18. |

## Mock-up caveats

- **Screenshots 09, 10 and 18 show the design's pinned setup bar**, which iOS replaced (D101, D102). They show no tab bar; the tab bar is the platform's and must stay, with the floating row above it.
- The chip counts are real engine output for **Sound verbs, forms I, II, X**; the Verb-type and Form sections are fixed in the mock and only the three chart axes move the number. The Form row shows only I–IV and X (Q-13).

## Acceptance

- [ ] The length and Start float above the tab bar at every scroll position, and the page's end scrolls clear of them; Start is the only primary button and carries no count.
- [ ] Tapping any chip updates what the pop-up will list **without blocking scrolling** (the pool walk conjugates every candidate cell — run it off the main actor).
- [ ] No count shows anywhere on Practice; with the setting off there is no ?; the title row never has a button.
- [ ] Each kind not asked shows the value it always takes (`Voice · always maʿrūf`), or its rule's reason when it has none.
- [ ] Dropping the muḍāriʿ leaves the iʿrāb selection intact; adding it back restores it.
- [ ] amr-only disables both voice chips and states why; the chart count reads `1 of 9`.
- [ ] An empty pool → the first empty row named above the row ("Select a tense"), Start disabled at unchanged size, the ? gold.
- [ ] The `identify` count reads **words**, and equals the pool's real cells — not cells × axes.
- [ ] **Form** appears in the ticked list whenever more than one form is selected, and retires with *only one form selected*.
- [ ] No **Bāb** row appears in the pop-up, asked or not.
- [ ] Choosing *Derived nouns* turns the third card into the five kinds; choosing another type brings the charts back with their selection.
- [ ] Ticking or unticking the muḍāriʿ moves nothing on the page.
- [ ] The stored plan holds engine types (`ajwaf_waw`), never group names.
- [ ] No mahmūz / lafīf chip and no sentence about them.
- [ ] Beginner: two short cards that do not open, each ending in its closed line, and the last line is readable above the floating row.
- [ ] Intermediate: Sound and Doubled, māḍī and muḍāriʿ, and all three iʿrāb states are offered and ticked; there is no Form row and no Voice row.
- [ ] Adding a table from the closed line shows it ticked on return.
- [ ] Everything covered and never asked look the same, with no closed line.
- [ ] Grep proves `draft.plan()` is the only call site that builds a plan on the start path.
