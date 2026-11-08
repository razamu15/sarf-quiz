# Tracker

Every unit and where it stands. I update it at each merge. The plan is `docs/MAX_UTILISATION_PLAN.md`.

## Waiting on you

**Three skeletons to read**; two are on `max`. Read section f of each first. The units that build on them start in Wave 3.

| Read | Where | First |
|---|---|---|
| Question builders | `docs/max/skeletons/question-builders.md` | Decisions 6–8. Decision 7 keeps Form I as a wrong form for a root with no Form I, which goes against `IOS_PORT_PLAN.md:447`. Decision 8 lets a parse sheet list every reading the card grades right: up to six, twelve at most. The alternative is only the doer's, three at most. |
| Quiz run | `docs/max/skeletons/quiz-run.md` | Decisions 1, 3, 6 and 7. **Decision 7 replaces a default you approved (D6):** a parse row is dropped only where the JS gives up, not at the first failed draw. Decision 6 makes a repeat the same kind about the same cell. Decision 1 adds `.macOS(.v14)` to SarfQuiz's `Package.swift` (merged as its wiring). |
| Live recount | `.claude/worktrees/u-skeleton-recount/docs/max/skeletons/live-recount.md` (on `max` at the next merge) | Decisions 2, 5, 6 and 11. **Decision 11 changes a default you approved (D6):** the "Nothing — widen the selection" line follows the count being empty, not the live kinds. Decision 7 runs the first count on the main thread at launch, about 3 ms. |

**Walkthrough 1 can start.** Grading is in. The names check opens it: `docs/max/walkthroughs/wave-1-names.md`.

**Questions on the cards.** Each is under *Needs the owner* on its card. Nothing is blocked on them yet.

| Card | The question |
|---|---|
| `s2-2-2-3` | A blank parse row, two picks on a one-pick row, or a word of only spaces: grade it wrong (built, as the JS does), or stop the app? The writer recommends the stop. Choosing it reopens D6 for one skeleton line. |
| `s3-2` | `02-quiz.md:98` says chips in a row are shuffled. D6 keeps them in case order, except the doer row. The spec line needs your edit. |
| `s3-3` | Section e's line on dropped rows, against the two stops the unit added. The stops are built. |
| `r2-d5` | Does D5 cover the noun tables too? Muḍāʿaf still writes out 11 noun templates that are sālim's (a FUTURE FIX). |
| `r4` | Eight يءس cells may be misspelled, all with a bare hamza after a long ī. One is اِيءَسْ, where handouts write اِيئَسْ. The JS writes them the same way. Also, `KNOWN_CONJUGATION_ERRORS.md` says 28 Form V cells; the count is 42. |
| `s5-1` | Once lafīf is released, does it get one chip or two? |

**Mine, at the next merge:** the eleven *Used by* lines S4.11 left without a caller; `tips.json`, `plan-pools.json`
and their dump scripts in Appendix A's *Generated* row; `Rig.stub` force-unwrapping in `ServiceFixtures.swift`; the
made-up root in `Root.init`'s *Used by*; the app's model container, when the first screen reads history.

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

## Wave 2 · The quiz core — merged 2026-11-07, but for the live recount

The live-recount skeleton passed its last check after the merge. It goes onto `max` at the next window.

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
| Skeleton: recount | `skeleton-recount` | the live recount (S5.2) | S5.1 | passed; merges at the next window |
| S7.1 + 7.3 | `s7-1-7-3` | saved records, stats | — | merged 2026-11-07 |
| S4.8 | `s4-8` | tips | — | merged 2026-11-07 |
| S4.11 | `s4-11` | the prompt-card sections | — | merged 2026-11-07 |
| R2 fix | `r2-d5` | muḍāʿaf names sālim's stems (D5) | — | merged 2026-11-07 |
| Names | `names-1` | every Wave 1 name side by side, before Walkthrough 1 | — | merged 2026-11-07 |

Gates on `max` (2026-11-07): SarfCore 460 tests, SarfQuiz 437, the app 523, JS smoke 502 / 502, the corpus and
every generated fixture up to date. Every verb type but lafīf comes from its own engine.

## Waves 3–5


| Unit | Wave | What |
|---|---|---|
| S4.2 · S4.3 · S4.4 · S4.5 | 3 | the four question builders |
| S5.2–5.3 · S5.4–5.5 | 3 | live recount, the Practice model, its sections |
| S4.6–4.7 · S4.9 · S4.10 | 3 | dispatch and the quiz run, drills, the Quiz model |
| S7.2 · S6.1 | 3 | the history service, the Results model |
| S4.12–4.13 · S6.2–6.3 · S5.6 · S7.4–7.5 · S8b | 4 | the screens |
| Fixes · R7-JS · R7-Swift · the doc pass | 5 | play it, fix it; lafīf if there is time and you type the charts |

## Skeletons

| Skeleton | Read it by | Units that wait on it | State |
|---|---|---|---|
| Question and Answer | before S2.2–2.3 starts | S2.2–2.3 | read and approved (D6) |
| Pool, axes and rules | end of Wave 1 | S3.1–3.3 | read and approved (D6) |
| Saved records | end of Wave 1 | S7.1 + 7.3 | read and approved (D6) |
| Question-builder shape | end of Wave 2 | S4.2–4.5 | written: `docs/max/skeletons/question-builders.md` |
| Quiz run | end of Wave 2 | S4.6–4.7 | written: `docs/max/skeletons/quiz-run.md` |
| Live recount | end of Wave 2 | S5.2–5.3 | `skeleton-recount`, passed; read it on its branch |
| Quiz cover | end of Wave 3 | S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5 | — |

## Walkthroughs

| Wave | When | State |
|---|---|---|
| 1 | now: it traces one Question through grading. The names check (`names-1`) opens it. | ready to start |
| 2–5 | at the end of each wave | — |
