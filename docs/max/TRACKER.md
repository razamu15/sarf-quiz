# Tracker

Every unit and where it stands. I update it at each merge. The plan is `docs/MAX_UTILISATION_PLAN.md`.

## Waiting on you

Nothing. You answered every question so far here (ledger D1–D77). Nothing is running.

**`main` moved to `max` on 2026-11-11** (D78), so the Desktop folder's `ios/Awzan.xcodeproj` is the full app.

**Next is Wave 5**, which starts with you playing the app on your phone: the fixes come from what you find.
Walkthroughs 1 and 2 happen when you have time.

## Wave 0 · Set up — merged 2026-11-04

| Unit | Slug | What | Card |
|---|---|---|---|
| S2.1 | — | WordSpec and QuizPlan | `docs/notes/02-quiz-vocabulary.md` |
| Prep: sprint | `prep-sprint` | the plan, tracker, ledger, checklist, brief, card template, map, the agents' simulator and scripts | `docs/max/cards/prep-sprint.md` |
| Prep: engines | `prep-engines` | the shared corpus comparison, `withEngine`, the verb-ending classes, the mood-bearing slots | `docs/max/cards/prep-engines.md` |
| Prep: app | `prep-app` | the app's tests link `SarfQuiz`; `SarfQuiz` test fixtures | `docs/max/cards/prep-app.md` |
| Prep: design | `prep-design` | shadow tokens, one gallery bench per family, the gallery screenshot script | `docs/max/cards/prep-design.md` |
| Skeleton: Question and Answer | `skeleton-qa` | the types S2.2–2.3 fill | `docs/max/cards/skeleton-qa.md` |

Gates on `max` after the merge: SarfCore 250 tests, SarfQuiz 86, the app 110, JS smoke 502 / 502, the corpus up to date.

## Wave 1 · The leaves — merged 2026-11-07

All ten units and both skeletons are on `max`. You read the three skeletons and the R2 files, and decided D5–D7.

| Unit | Slug | What | Card |
|---|---|---|---|
| D3-0 | `d3-0` | shared component pieces | `docs/max/cards/d3-0.md` |
| D3a | `d3a` | answer components | `docs/max/cards/d3a.md` |
| D3b | `d3b` | quiz components | `docs/max/cards/d3b.md` |
| D3c | `d3c` | Practice and Home components | `docs/max/cards/d3c.md` |
| R3a | `r3a` | hamza seating | `docs/max/cards/r3a.md` |
| R3 | `r3` | mahmūz, on its engine | `docs/max/cards/r3.md` |
| R2 | `r2` | muḍāʿaf, on its engine | `docs/max/cards/r2.md` |
| R5 | `r5` | ajwaf, on its engine | `docs/max/cards/r5.md` |
| S4.1 | `s4-1` | the glossary and the English meanings | `docs/max/cards/s4-1.md` |
| S8a | `s8a` | the More tab: settings rows and About | `docs/max/cards/s8a.md` |
| Skeleton: pool | `skeleton-pool` | the types S3.1–3.3 fill | `docs/max/cards/skeleton-pool.md` |
| Skeleton: records | `skeleton-records` | the types S7.1 + 7.3 fill | `docs/max/cards/skeleton-records.md` |

Gates on `max` (2026-11-07): SarfCore 362 tests, SarfQuiz 176, the app 437, JS smoke 502 / 502, the corpus up to
date. Sālim, mahmūz, muḍāʿaf and ajwaf come from their engines; mithāl and nāqiṣ still come from the corpus.

## Wave 2 · The quiz core — merged 2026-11-07

Each unit has a worktree `.claude/worktrees/u-<slug>` on branch `u/<slug>`, cut from `max` at `7266046`. The three
marked "after" make theirs from the unit they wait for.

| Unit | Slug | What | Waits for | State |
|---|---|---|---|---|
| Skeleton: builders | `skeleton-builders` | the question-builder shape (S4.2–4.5), and "this root's noun as if it had form F" | — | merged 2026-11-07 |
| Skeleton: quiz run | `skeleton-run` | dispatch and the quiz run (S4.6–4.7) | — | merged 2026-11-07 |
| R6 | `r6` | nāqiṣ, on its engine; no group left on the corpus | — | merged 2026-11-07 |
| R4 | `r4` | mithāl, on its engine | — | merged 2026-11-07 |
| S3.1 | `s3-1` | the random sources, the word pool, the pool-parity fixture | — | merged 2026-11-07 |
| S3.2 | `s3-2` | the parse axes | S3.1 | merged 2026-11-07 |
| S3.3 | `s3-3` | relevance | S3.2 | merged 2026-11-07 |
| S2.2–2.3 | `s2-2-2-3` | Question, Answer and grading | — | merged 2026-11-07 |
| S5.1 | `s5-1` | the Practice draft | — | merged 2026-11-07 |
| Skeleton: recount | `skeleton-recount` | the live recount (S5.2) | S5.1 | merged 2026-11-07 |
| S7.1 + 7.3 | `s7-1-7-3` | saved records, stats | — | merged 2026-11-07 |
| S4.8 | `s4-8` | tips | — | merged 2026-11-07 |
| S4.11 | `s4-11` | the prompt-card sections | — | merged 2026-11-07 |
| R2 fix | `r2-d5` | muḍāʿaf names sālim's stems (D5) | — | merged 2026-11-07 |
| Names | `names-1` | every Wave 1 name side by side, before Walkthrough 1 | — | merged 2026-11-07 |

Gates on `max` (2026-11-07): SarfCore 460 tests, SarfQuiz 451, the app 523, JS smoke 502 / 502, the corpus and
every generated fixture up to date. Every verb type but lafīf comes from its own engine.

## Wave 3 · Builders and the run — merged 2026-11-10

The usage limit stopped it three times. Resuming the workflow ran some finished units' checks again, so the builders
and the run got extra rounds; those merged too.

Each unit has a worktree `.claude/worktrees/u-<slug>` on branch `u/<slug>`, cut from `max` at `5e54cc3`. Units marked
"after" make theirs from the unit they wait for; dispatch and the run merge all four builders into theirs.

| Unit | Slug | What | Waits for | State |
|---|---|---|---|---|
| Skeleton: quiz cover | `skeleton-cover` | the app's first full-screen cover (S4.13): who opens it, what it holds, how it closes | — | merged 2026-11-10 |
| S4.2 | `s4-2` | the produce builder | — | merged 2026-11-10 |
| S4.3 | `s4-3` | the from-meaning builder | — | merged 2026-11-10 |
| S4.4 | `s4-4` | the derived builder | — | merged 2026-11-10 |
| S4.5 | `s4-5` | the parse builder (D9) | — | merged 2026-11-10 |
| S4.6–4.7 | `s4-6-4-7` | dispatch and the quiz run; the repeat key on the word shown (D10) | S4.2–4.5 | merged 2026-11-10 |
| S4.9 | `s4-9` | the drills behind Home | S4.6–4.7 | merged 2026-11-10 |
| S4.10 | `s4-10` | the Quiz model | S4.6–4.7 | merged 2026-11-10 |
| S7.2 | `s7-2` | the history service, hooked to the run | S4.6–4.7 | merged 2026-11-10 |
| S6.1 | `s6-1` | the Results model | S7.2 | merged 2026-11-10 |
| S5.2–5.3 | `s5-2-5-3` | the live recount and the Practice model (D12) | — | merged 2026-11-10 |
| S5.4–5.5 | `s5-4-5-5` | the Practice sections and the setup bar (D15) | S5.2–5.3 | merged 2026-11-10 |
| R3b | `r3b` | the yāʾ-seat hamza, in the JS and Swift (D17) | — | merged 2026-11-10 |
| S2 fix | `s2-d13` | grading stops on an answer the screen can't make (D13) | — | merged 2026-11-10 |
| Tidy | `tidy-2` | the comment and test-helper lows left on the Wave 1 and 2 cards | — | merged 2026-11-10 |

Gates on `max` with all fifteen and the three fixes (2026-11-10): SarfCore 463 tests, SarfQuiz 756, the app 708, JS
smoke 544 / 544, the corpus and every generated fixture up to date. SarfQuiz's 8 known issues are the cover's stop messages, until S4.13
writes the bodies.

## Wave 3 fixes · your Wave 3 answers — merged 2026-11-10

Each unit has a worktree `.claude/worktrees/u-<slug>` on branch `u/<slug>`, cut from `max` at `8992601`.

| Unit | Slug | What | State |
|---|---|---|---|
| Parse card | `parse-fixes` | a mabnī sheet lists every mood (D30); either form right where two spell a word alike (D32) | merged 2026-11-10 |
| Derived | `derived-fixes` | either participle right in which-derivative (D33); the twin replays the JS (D39) | merged 2026-11-10 |
| Tips | `tip-fix` | a tip for a part-right iʿrāb row (D34) | merged 2026-11-10 |

`parse-fixes` and `derived-fixes` both changed `grade()` outside their briefs, because D32 and D33 can't hold without
it: a one-pick choice or row is right when its pick is any right option. At the merge the JS's two tables became one,
`PICK_JUDGES`.

## Wave 4 · The screens — merged 2026-11-10

Lighter testing (D55): each writer builds its unit and runs only its own tests; no checker or fix rounds. Each stage
merges onto `merge-1` with every gate run once. Thorough testing comes once, after the last stage: every gate, a
simulator pass over every screen's acceptance checklist, a code review, then one fix round. Worktrees were cut from
`merge-1`: stage 1 at `6ac41a8` and the D55 commit, stage 2 at `13f740a`, once stage 1 had merged.

| Unit | Slug | What | Stage | State |
|---|---|---|---|---|
| S4.12–4.13 | `s4-12-4-13` | the answer sheets, the Quiz screen in the cover, the cover's intents, the peek model (D47) | 1 | merged 2026-11-10 |
| S8b | `s8b` | More: delete my history, and each verb type's engine and read state | 1 | merged 2026-11-10 |
| Tense row | `tense-row` | either tense right where two spell a word alike (D43), Swift and the JS | 1 | merged 2026-11-10 |
| S6.2–6.3 | `s6-2-6-3` | Results as the cover's last page; the vocabulary key (D48) and the streak (D49) | 2 | merged 2026-11-10 |
| S5.6 | `s5-6` | the Practice screen, the Arabic keyboard check; the *applies* rules into SarfQuiz (D46) | 2 | merged 2026-11-10 |
| S7.4–7.5 | `s7-4-7-5` | the Home screen | 2 | merged 2026-11-10 |
| Tidy | `tidy-3` | *Used by* lines, the skeleton lines (D54), the low findings left for merge | 2 | merged 2026-11-10 |
| Fix round | — | the end-of-wave pass's findings: the answer sheet covered the card, the scroll after Check, a cut-off explanation, the peek's cells, the keyboard check on a replay, a stale or second tap stopping the app, a failed delete reading as no history | — | merged 2026-11-10 |

**The end-of-wave pass** drove every screen on the agents' simulator, in Paper and Night, and a code review read the
whole wave. It found 22 things: 3 high, 7 medium, 12 low. The fix round fixed fifteen and re-drove the app. What it
left is either for you (the questions above) or already logged: the empty-pool reasons in Practice, the Privacy
policy and Arabic text size rows (no privacy address yet; Q-15), and the licence text's line breaks (an accepted
trade-off). Not seen by anyone: a typed answer (the simulator has no Arabic keyboard), the smallest phone, the largest
text sizes, VoiceOver, a Release build.

Gates on `merge-1` at `35f9d9f`: SarfCore 463 tests (2 known issues), SarfQuiz 779 (1 known), the app 802, JS smoke
558 / 558, the corpus and every generated fixture up to date. The cover's seven stop messages are written, so their
known issues are gone.

## Wave 4 fixes · your Wave 4 answers — merged 2026-11-11

Each unit has a worktree `.claude/worktrees/u-<slug>` on branch `u/<slug>`, cut from `merge-1` at `ac2715d`, after the
answers were recorded. They merged with no conflict and every gate run once; then the agents' simulator checked the
answer sheet, the parse card and the Delete row. It found one medium (five passives in the lexicon read wrong in English) and two lows; one fix
commit corrected a doc line.

| Unit | Slug | What | State |
|---|---|---|---|
| Two tenses | `two-tense-rows` | Voice and Iʿrāb name every reading's value, as the doer row does (D56), Swift and the JS, with the parse dumps | merged 2026-11-11 |
| Answer sheet | `sheet-heights` | two heights (D65), the note and readings in the design's column (D66), bold axis names (D64), the parse gallery pieces retired (D60) | merged 2026-11-11 |
| Small things | `tidy-4` | the Delete row in the sign red (D67), the build warning in `HomeModelDrillTests`, and tidy-3's two notes | merged 2026-11-11 |
| Tips | `tips-2` | a two-tense row's own tip (D69); the prefix tip kept to Forms I and V–X, with a II–IV tip (D70); then the 4 cells named (D72), the II–IV tip both ways (D73), and the past tip kept to Forms I–VI, with a VII–X tip (D74); then the two past voice tips kept to words that carry their marks, with a hollow and a doubled tip (D75–D77) | merged 2026-11-11 |

Gates on `merge-1` at `55615a4`: SarfCore 463 tests (2 known issues), SarfQuiz 787 (1 known), the app 804, JS smoke
566 / 566, the corpus and every generated fixture up to date.

`tips-2` was cut from `386cbb8`, once these three had merged. Gates on `merge-1` with it and both follow-ups, at `07aa932`: SarfCore 463, SarfQuiz 810 (1 known), the app 804, JS
smoke 583 / 583, every fixture up to date. 41 tips.

## Wave 5

| Unit | Wave | What |
|---|---|---|
| Fixes · R7-JS · R7-Swift · the doc pass | 5 | play it, fix it; a stative verb's command glosses (D35); `DECISIONS.md`'s D-60 to the one-pick rule (D32, D33); lafīf (one chip, D19) if there is time and you type the charts |

## Skeletons

| Skeleton | Read it by | Units that wait on it | State |
|---|---|---|---|
| Question and Answer | before S2.2–2.3 starts | S2.2–2.3 | read and approved (D6) |
| Pool, axes and rules | end of Wave 1 | S3.1–3.3 | read and approved (D6) |
| Saved records | end of Wave 1 | S7.1 + 7.3 | read and approved (D6) |
| Question-builder shape | end of Wave 2 | S4.2–4.5 | answered (D8–D12) |
| Quiz run | end of Wave 2 | S4.6–4.7 | answered (D8–D12) |
| Live recount | end of Wave 2 | S5.2–5.3 | answered (D8–D12) |
| Quiz cover | end of Wave 3 | S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5 | answered (D21–D27, D41) |

## Walkthroughs

| Wave | When | State |
|---|---|---|
| 1 | when you have time: it traces one Question through grading. The names check (`names-1`) opens it. | ready (D18) |
| 2–5 | at the end of each wave | — |
