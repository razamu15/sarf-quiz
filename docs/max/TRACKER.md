# Tracker

Every unit and where it stands. I update it at each merge. The plan is `docs/MAX_UTILISATION_PLAN.md`.

## Waiting on you

Two skeleton pages are written. Their checkers found things, and the fix rounds haven't run yet, so a page may still
shift a little. The decisions sit in section f of each page, and those are what to read first.

| Read | Where | First |
|---|---|---|
| Question builders | `.claude/worktrees/u-skeleton-builders/docs/max/skeletons/question-builders.md` | Decisions 6–8. Decision 7 keeps Form I as a wrong form for a root with no Form I, which goes against `IOS_PORT_PLAN.md:447`. Decision 8 asks how many readings a parse sheet lists: up to six (twelve at most), or only the doer's (three at most). |
| Quiz run | `.claude/worktrees/u-skeleton-run/docs/max/skeletons/quiz-run.md` | Decisions 1, 3, 6 and 7. Decision 1 needs `.macOS(.v14)` in SarfQuiz's `Package.swift`. Decision 6 asks what counts as a repeat: the same category and word spec, or (c) the same word shown. |

The live-recount skeleton comes after S5.1.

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

## Wave 2 · The quiz core — running since 2026-11-07

It stopped partway through the first fix rounds, when the five-hour usage limit ran out. It picks up from there.

Each unit has a worktree `.claude/worktrees/u-<slug>` on branch `u/<slug>`, cut from `max` at `7266046`. The three
marked "after" make theirs from the unit they wait for.

| Unit | Slug | What | Waits for | State |
|---|---|---|---|---|
| Skeleton: builders | `skeleton-builders` | the question-builder shape (S4.2–4.5), and "this root's noun as if it had form F" | — | page written and checked; fix round 1 next |
| Skeleton: quiz run | `skeleton-run` | dispatch and the quiz run (S4.6–4.7) | — | page written and checked; fix round 1 next |
| R6 | `r6` | nāqiṣ, on its engine; no group left on the corpus | — | written and checked; fix round 1 next |
| R4 | `r4` | mithāl, on its engine | — | written and checked; fix round 1 half done |
| S3.1 | `s3-1` | the random sources, the word pool, the pool-parity fixture | — | written and checked; fix round 1 half done |
| S3.2 | `s3-2` | the parse axes | S3.1 | after S3.1 |
| S3.3 | `s3-3` | relevance | S3.2 | after S3.2 |
| S2.2–2.3 | `s2-2-2-3` | Question, Answer and grading | — | fix round 1 done; recheck next |
| S5.1 | `s5-1` | the Practice draft | — | recheck 1 done; fix round 2 next |
| Skeleton: recount | `skeleton-recount` | the live recount (S5.2) | S5.1 | after S5.1 |
| S7.1 + 7.3 | `s7-1-7-3` | saved records, stats | — | written; check next |
| S4.8 | `s4-8` | tips | — | written and checked; fix round 1 next |
| S4.11 | `s4-11` | the prompt-card sections | — | written; check next |
| R2 fix | `r2-d5` | muḍāʿaf names sālim's stems (D5) | — | written and checked; fix round 1 next |
| Names | `names-1` | every Wave 1 name side by side, before Walkthrough 1 | — | merged 2026-11-07 |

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
| Question-builder shape | end of Wave 2 | S4.2–4.5 | `skeleton-builders`, written: read section f |
| Quiz run | end of Wave 2 | S4.6–4.7 | `skeleton-run`, written: read section f |
| Live recount | end of Wave 2 | S5.2–5.3 | `skeleton-recount`, after S5.1 |
| Quiz cover | end of Wave 3 | S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5 | — |

## Walkthroughs

| Wave | When | State |
|---|---|---|
| 1 | once S2.2–2.3 lands: it traces one Question through grading. The names check (`names-1`) opens it. | — |
| 2–5 | at the end of each wave | — |
