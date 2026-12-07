# Work log

One entry per working session, newest first. High level only: what was done, and where it is. The detail lives in
the commits, the cards and the plans.

Before 2026-11-04 there is no log. `git log --oneline` is the record up to S0.8 (`7736838`).

---

## 2026-12-06 — the Hans Wehr import, planned

- **Looked at hanswehr.app:** it serves its whole dictionary as one file, so no search job is needed. Measured it
  against our 166 roots.
- **You decided** to import it all for personal use: everything reaches the app at once, marked unverified; I fill
  bāb, transitivity, maṣdar and English parts; a form holds several meanings and the quiz asks the first; the site
  replaces our meanings and form lists.
- **Wrote [LEXICON_IMPORT_PLAN.md](LEXICON_IMPORT_PLAN.md).** You answered its open question: the site replaces
  our meanings and form lists with nothing held back.
- **Step 1 built:** a form's `gloss` is now a `meanings` list, in the JS, the export and the Swift, and the quiz
  asks the first. No word or meaning changed (parity dump: zero differences; smoke 548).
- **Step 2 built:** `web-prototype/tools/lexicon-import/` fetches the site's file and parses it into 2,837 clean
  roots and 7,411 verb forms, with its own 33 checks. It reads the bāb for 2,205 of 2,306 Form I verbs.
- **Not done:** merging into the lexicon (step 3), the fill (step 4), the checklist page. Nothing is committed.
- **Earlier (2026-11-28):** an overview page of the iOS code and an engine reading order, at
  `.lavish/ios-overview.html`. On 2026-11-11 all worktrees were removed; the branches are kept.

## 2026-12-05 — the Stats page, rebuilt around mistakes

- **Mocked up in Lavish first** (`.lavish/stats-revamp/stats-revamp.html`), two rounds; decisions D108–D110 in the
  ledger.
- **The page now:** three tiles, the common mistakes as cards (example word and tip on each), a map of each kind of
  question by form, and a pronoun chart for the doer. The trend, week bars, breakdown bars and best streak are gone,
  with the queries and tests that fed only them.
- **Back chevron beside "Stats"**, returning to Home or More; the edge swipe back kept with the bar hidden.
- **Show history** setting in More → Study, on by default; off, the page is Stats alone.
- **Found on the phone-sized simulator, fixed:** the map pushed the whole page past the screen's edges once a student
  had answered in many forms. A width test now holds every section to a phone at the default and largest text.
- Built in `.claude/worktrees/u-stats`, not committed. Its D108–D110 sit after the Practice merge's D101–D107.

## 2026-12-05 — the question screen, the answer card and the Full table

- **Reviewed in Lavish first** (`.lavish/quiz-feedback/quiz-feedback.html`): today's screens beside mockups, your
  picks, then follow-ups. Decisions D94–D100 in the ledger.
- **Instructions:** a heading above the card and a hint under it, with your wording, for every question type.
- **Quit at the bottom:** an outlined Quit left of Check, and left of Continue on the answer card.
- **The answer card's facts:** the one-sentence explanation is now structured data in SarfQuiz, laid out as one
  Arabic line with English under each fact, for all six types. Older saved answers show as unreadable in History.
- **Full table row labels:** person labels and gender marks, every variant built, chosen in a new More → Full table
  section; four new gender colour tokens.
- **Built by four Sonnet agents** in worktrees, merged in `.claude/worktrees/u-qf-merge` (uncommitted). SarfQuiz 893
  and app 1,271 tests pass. **Night not seen:** the agents' simulator renders light whatever the appearance.
- **Worktrees:** the 32 sprint worktrees were removed on 2026-11-11 at your word; every branch was kept.

## 2026-12-05 — Compare two charts

- **Compare is on Tables,** as a user feature (the `compareCharts` setting turns it off). A Compare button beside
  View the table puts a "Compared with" bar and a three-column table where the table was: five one-tap presets
  (Voice, Iʿrāb, Tense, Next form, Wazn), an editor for every axis and another verb, the differing letters marked.
- **Built in Swift only;** the prototype has no Compare.
- **An engine audit came with it:** over 17,948 preset pairs, 192 charts spell exactly like their neighbour, all in
  two expected classes (a doubled verb's manṣūb and majzūm; Form I beside Form IV in the majhūl muḍāriʿ).
- Not committed. Full app suite 1,377 and SarfCore 478, run by the builder; I built it for iPhone.

## 2026-12-02 — from your second phone test

- **The Full table opens and closes more slowly:** one shared spring whose length grows with the distance moved
  (about 0.36 s to leave, from 0.11); the answer card's own timing is unchanged.
- **Swipe between the four tabs.** They page sideways under the same system tab bar; a half-seen tab is a still that
  loads when the swipe lands; paging is off while a page is pushed, and under VoiceOver.
- **Practice redesign, mock-ups only** (`.lavish/practice-ideas.html`): today beside seven ideas in two rounds,
  the prototype's wizard among them. Waiting on your pick.
- **Practice rebuilt as three cards**, one open at a time, each with a line about the app and its answer as pills
  (your pick, 5A, with more space in and between the cards). "This setup asks" is a setting on More, off by default;
  lengths are 5 · 15 · ∞ with 15 the default (my call); Iʿrāb and Voice chips carry their Arabic. The nine-chart
  map is gone.
- Not committed. The tab work ran the full app suite (1,153); the Full table change ran its four suites.

## 2026-12-01 — stats, history and weak-spot drills

- **Planned on a review page** (`.lavish/stats-history-plan.html`): what existed, the 24 queries against the Swift code,
  mock-ups, the build steps. You answered eight decisions there and here (ledger D86–D90).
- **Built behind `detailedStats`:** the read queries over saved history; a Stats page (tiles, 30-day trend, weak spots
  with Drill these now and Reset, breakdown bars by quiz type, most common mistakes); a History page (sessions by
  day, a session with every question as it was asked, Same setup again); the two ways in, from Home and More.
- **A debug lever, Seed history,** writes 40 varied sessions through the real quiz, so the pages can be seen with data.
- **Speed:** the Stats page reads its rows once, off the main thread: about 0.7 s on 20,000 rows, the main thread held
  2 ms. A 30-session History page takes 9 ms.
- **An old crash fixed:** quitting a Write the word quiz with the field in focus stopped the app (since 2026-11-10).
- **Nothing in the saved records changed shape.** One date, for Reset weak spots, is kept outside the history store.
- **All gates pass** (SarfCore 468, SarfQuiz 888, app 1,094, JS 583) and a Release build compiles. Nothing is committed.
- **Counts shown are questions now** (the Stats tile, Home's this week, More's delete count); percentages still count
  each row of a card (D92).
- **The answer card's drag, again, from your recording:** the whole card now drags for every question kind, docked
  to the bottom with Continue fixed; the Full table no longer flashes a dark bar as it closes; two outlined cells
  that touch share one line (D93). App tests 1,117.
- **Left:** Home still makes four reads on the main thread; the three split-doer rows have no tips; choices built
  on but not yet confirmed are ledger D91.

## 2026-11-30 — the fixes from your first phone test

- **The two quiz panels follow the finger.** The Full table peek drags down to close; the answer sheet tracks the drag
  both ways, its explanation and tips sliding out of sight above Continue (D79).
- **Practice's bar is two rows** (112pt, from about 250): one line that opens the full panel on a tap, then the length
  and Start side by side (D80).
- **A gold accent** on primary buttons and chosen chips, `#be9d60` in both themes with dark labels; a new `select-line`
  token outlines chosen things (`#74571d` on Paper). `select-soft` is a faint gold, no longer `wrong-soft`'s hex (D81).
- **"Ask the doer by"**, a setting on More: Pronoun, or Gender · Person · Number as three rows (D82–D83).
- **Left as they are, at your word:** the Iʿrāb row mirrors the moods ticked in Practice (D84); the draw stays weighted
  by the lexicon, which has few Form III verbs (D85).
- **Stale now:** `design/midad/screenshots`, its README and `product-spec/reference/design-system.md` still show ink
  buttons; `ARCHITECTURE.md` still says five parse axes.
- **The bar's closed line uses short names** ("Doer"), and follows the doer setting (Gender · Person · Number).
- Nothing is committed. All gates pass (SarfCore 468, SarfQuiz 869, app 859, JS 583), and each change was checked in
  the simulator.

## 2026-11-29 — bāb ii in sālim

- **Looked for more sound bāb ii roots** (a research workflow, each candidate checked against the classical
  dictionaries). None is standard: نعم and قنط are anomalous or blended readings, نتن and عقم are not ii at all.
- **Added none, at your word.** `salim.js` now says why حسب is the only one, and lists the four near-misses.

## 2026-11-11 — the fixes from your Wave 4 answers

- **Merged:** Voice and Iʿrāb name both readings of a two-tense word (D56); the answer sheet opens short and is dragged
  or tapped open, with the note and readings in the design's column and the axis names bold (D64–D66); the parse
  gallery pieces retired (D60); the Delete row in red (D67); two build warnings gone. All gates pass (SarfCore 463,
  SarfQuiz 787, app 804, JS 566).
- **A short simulator check** found the sheet working in Paper and Night. It also found five transitive forms whose
  passive reads wrong in English ("he was appeared"), which is lexicon content.
- **You answered four more** here (ledger D68–D71): the five forms stay as they are; a two-tense row gets a tip of its
  own; the prefix tip is limited to Forms I and V–X, with a new tip for II–IV; the short sheet stays as built.
- **Merged `tips-2`:** those two tips, in Swift and the JS (38 tips now; JS 573, SarfQuiz 798). Its writer found a
  third false tip (a Form VII–X past opens on a kasra, not a fatḥa). You answered its three questions here (D72–D74),
  and the follow-up is merged too (39 tips; JS 576, SarfQuiz 803).
- **Two more voice tips** were false on hollow, doubled and defective words (26 of 114 in the dump). You answered
  here (D75–D76): they step aside there, and a hollow tip and a doubled tip show instead. Merged too (41 tips; JS 583, SarfQuiz
  810). Two wrong Voice answers stay without a tip, at your word (D77).
- **The app compiles for a real iPhone** (an unsigned device build).
- **`main` moved to `max`**, at your word (D78), so the Desktop folder has the full app to put on your phone.
- **Nothing is running now.** Wave 5 starts with you playing the app.
- **Doc edits:** the design-system spec's `ParseAxes` row, the smoke count (566).

## 2026-11-10 (night) — Wave 4: every screen built, then one thorough pass

- **Lighter testing from now on, at your word (D55):** each unit ran only its own tests; the checking came once, at
  the end.
- **Built and merged:** the Quiz screen with its answer sheets and the cover; More's Delete my history and engine
  page; the Tense row taking either tense; Results; Practice with the Arabic keyboard check; Home; and a tidy-up. Every
  tab now has its screen.
- **The end-of-wave pass** drove every screen on the simulator and reviewed the whole wave: 22 findings. One fix round
  fixed fifteen of them, among them the answer sheet covering the card, a crash on a second tap, and a failed delete
  reading as no history. All gates pass (SarfCore 463, SarfQuiz 779, app 802, JS 558).
- **You answered twelve questions** here (ledger D56–D67). Four need code: Voice and Iʿrāb naming both tenses'
  readings, an answer sheet with two heights and the design's column, bold axis names, the parse gallery pieces retired,
  and the Delete row in red. Those are running as three small fix units. Not yet seen by anyone: a typed answer, the
  smallest phone, large text, VoiceOver.
- **Doc edits:** the spec's two-tense examples, the sheet's two heights, Practice's Form I chip, More's Delete row, the
  smoke count (558).

## 2026-11-10 (evening) — Wave 3 complete; the three fixes in; eight more answers

- **Merged:** the Quiz model, the history service and the Results model, so all fifteen Wave 3 units are on `max`.
  Also the three fix units from your answers: the mabnī sheet and either form right (D30, D32), either participle
  right and the derived twin replaying the JS (D33, D39), and the part-right iʿrāb tips (D34).
- **At the merge**, the two fixes that changed grading were joined into one rule for a single pick: any right option
  is right. All gates pass (SarfCore 463, SarfQuiz 756, app 708, JS 544).
- **You answered eight questions** here (ledger D47–D54): a peek model for *Full table*, vocabulary keyed on the word
  as shown, Results reading the streak itself, the no-bāb stop kept, the Mac's `default.store` not yours, the two tip
  wordings kept, a bad history store stopping the startup, and the skeleton lines fixed in the tidy-up.
- **Doc edits:** the spec's parse-row and vocabulary lines, the smoke count (544), the tip count (34).

## 2026-11-10 (later) — two more Wave 3 units; four more answers

- **Merged:** the drills behind Home and the Practice sections, plus extra check rounds on the builders and the run.
- **The usage limit stopped the work a third time**: two rechecks (the Quiz model, history) and all three fix units'
  writers. Resuming re-ran finished agents, so what was left now runs in a small workflow of its own.
- **You answered four more questions** here (ledger D43–D46): either tense right where two spell a word alike;
  Voice's note with no tense; Practice's Form row stays without IX, and the spec says so; the *applies* rules move
  to SarfQuiz.

## 2026-11-10 — ten Wave 3 units into `max`; their questions answered

- **Ten units merged**: the four question builders, dispatch and the quiz run, the quiz-cover skeleton, the live
  recount and Practice model, the yāʾ-seat hamza fix, grading's stops, and a tidy-up. All gates pass.
- **The usage limit stopped the wave a second time.** The drills, the Quiz model and the history service hadn't
  started; the Practice sections were mid-recheck. One leftover break was undone, and those four resumed.
- **You answered the cards' questions** here (ledger D28–D42). Five need small fixes: the mabnī sheet, either form
  right where two spell a word alike, either participle right in which-derivative, a tip for a part-right iʿrāb row,
  and the derived twin replaying the JS.
- **Doc edits:** the spec's parse explanation example, a stale `DEFAULT_BAB` note in the port plan, the smoke count
  (511), and the four builders' fixtures in the plan's *Generated* row.

## 2026-11-09 (night) — the quiz cover answered; Wave 3 resumed

- **You answered the quiz-cover skeleton's seven questions** here (ledger D21–D27). All stand as built but one: the
  cover's three types move into SarfQuiz, so their stops can be tested.
- **Wave 3 hit the usage limit** partway through the first checks, and resumed. Two leftovers were undone first: a
  test break in the Practice model, and a half-written recheck.

## 2026-11-09 — Wave 2 questions answered

- **You answered every open question** here, instead of reading the pages (ledger D8–D20). Three change what was
  built: a repeat is now keyed on the word shown, `grade()` stops on an answer the screen can't make, and the يءس
  hamza gets fixed in both engines. Those go into Wave 3.
- **Doc edits:** the spec's chip-order line; the Form V count in `KNOWN_CONJUGATION_ERRORS.md` (42, not 28);
  muḍāʿaf's noun copies are now an accepted trade-off.
- **`main` moved to `max`**, at your word. The walkthroughs come later.
- **Wave 3 started:** fifteen units. The four builders, then dispatch and the run, then drills, the Quiz model,
  history and Results; the live recount, the Practice model and its sections; the hamza fix, grading's stops, a
  tidy-up, and the quiz-cover skeleton for you to read.

## 2026-11-07 (evening) — Wave 2 into `max`

- **Thirteen units merged**, each written, checked with deliberate breaks, and fixed until its checker passed it. Two
  needed all three fix rounds: the quiz-run skeleton and nāqiṣ.
- **Engines:** mithāl and nāqiṣ now come from their own engines, so every verb type but lafīf does. Muḍāʿaf names
  sālim's stems (D5).
- **Quiz core:** grading; the random sources, word pool, parse axes and relevance; tips; the prompt-card sections; the
  Practice draft; saved records and stats.
- **Two skeletons to read:** question builders and quiz run. The tracker lists the decisions to read first, and the
  questions the cards leave for you.
- **Walkthrough 1 can start**, now that grading is in.
- **The live-recount skeleton** passed its last fix round after the others, and was merged later the same evening.

## 2026-11-07 (noon) — Wave 2 paused by the usage limit, then resumed

- **Wave 2 ran until the five-hour usage limit stopped it**, partway through the first fix rounds. Every unit was
  written. Most were checked as well; S7.1 + 7.3 and S4.11 weren't.
- **Two skeleton pages are ready to read:** question builders and quiz run. The tracker lists the decisions to read
  first.
- **The names check is on `max`**, at `docs/max/walkthroughs/wave-1-names.md`. It opens Walkthrough 1.
- **One leftover break was put back:** S4.11's checker stopped with the root letters still reversed.
- **Wave 2 resumed** from where each unit stopped.

## 2026-11-07 — Wave 1 into `max`; Wave 2 set up

- **You read** the three skeletons, the R2 files and the ledger, and decided: engines keep naming sālim's tables (D5);
  the skeletons stand as written, every default included (D6); no veto on rows 1–46 (D7). Fix rounds stop at three
  (D4). Checklist rule 32 carries D5 to every engine.
- **`max` now holds all of Wave 1.** Mahmūz's last fix round had been left off at the first merge; it is in now.
- **The merge windows run again**, at about 12:30 and 6:30.
- **Wave 2 is set up and paused**: fifteen units, every brief written. Twelve worktrees are made from `max`; the
  other three are made by the unit each waits for. No agent runs until you say go.

## 2026-11-05 — Wave 1

- **Ten units and two skeletons built in parallel**, each written, checked with deliberate breaks, fixed and
  rechecked. Units that failed a recheck got another fix round.
- **Engines:** hamza seating, then mahmūz, muḍāʿaf and ajwaf. All four now answer from their own engines, with zero
  difference from the corpus. Mithāl and nāqiṣ still come from the corpus.
- **App:** the shared design pieces; the answer, quiz, Practice and Home components; the glossary and English
  meanings; and the More tab.
- **Two more skeletons** for you to read: the pool, axes and rules, and saved records.
- **On the staging branch `merge-1`:** all ten units and both skeletons. The quiz components (d3b) and the Practice and
  Home components (d3c) needed a third fix round; the few breaks still uncaught are named on their cards. All gates pass
  (SarfCore 361, SarfQuiz 176, app 437, JS 502).
- **The merge windows are stopped**, at your word, until you have read. `max` is still at Wave 0.

## 2026-11-04 (evening) — Wave 0

- **You approved the plan** with all three picks. Sprint work now lives on branch `max`, in `.claude/worktrees/max`.
- **S2.1 committed** on its own branch; `max` cut from it. `main` is unchanged.
- **Sprint files and tools**: tracker, ledger, checklist, common brief, card template, map; an "Awzan Agents" simulator
  and the scripts that share it.
- **Four prep units built in parallel**, each written, checked with deliberate breaks, fixed and rechecked: the engines'
  shared test helpers and verb-ending classes, the app's link to `SarfQuiz` and test fixtures, shadow tokens and gallery
  benches, and the **Question and Answer skeleton** — your first read.
- **Fixed a hang** in every agent's app tests (build output under `~/Desktop`).
- **Merged into `max`**: all gates pass (SarfCore 250, SarfQuiz 86, app 110, JS 502).

## 2026-11-04

- **Wrote [MAX_UTILISATION_PLAN.md](MAX_UTILISATION_PLAN.md)**: a two-week sprint in which parallel agents build the rest of
  the iOS app, with skeletons, cards, walkthroughs, a ledger and a map to keep you on top of the code.
- **Measured the remaining work** with four read-only agents: true dependencies of every unit left (S2.2–S8.3, R2–R7),
  the files they would collide on, the missing design components, and the build and test mechanics. Findings are in
  the plan's *What measuring found*.
- **Had the plan reviewed** by three independent agents (plain language, parallel safety, whether you can keep up), and
  rewrote it from what they found: deliberate-break testing, a reading budget, a path for your own changes, and wiring
  commits that let agents test.
