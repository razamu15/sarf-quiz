# Tracker

Every unit and where it stands. I update it at each merge. The plan is `docs/MAX_UTILISATION_PLAN.md`.

## Waiting on you

In this order. Tell me in chat when one is done: the units it holds start then.

| # | What | Best by | Holds up |
|---|---|---|---|
| 1 | **Read the Question and Answer skeleton**: `docs/max/skeletons/question-and-answer.md`. Start with section b (the picture) and section f (the decisions). | today | S2.2–2.3 |
| 2 | **The R2 calibration read**: `MudaafGrammar.swift`, the start of `MudaafConjugator.swift`, and the opening of `docs/audit/mudaaf-charts.md`. The card `docs/max/cards/r2.md` lists what to read first. Then **pick where the tables every engine shares with sālim live**: named from sālim, written out in each engine, or a shared home. | tonight, so R4 and R6 run overnight | R4, R6 |
| 3 | **Read the pool skeleton**: `docs/max/skeletons/pool-axes-and-rules.md`, sections b and f, decisions 3, 4 and 9 first. Answer its three questions: do drills ask Voice; how many chips the Form row shows; does mabnī count on the iʿrāb row. | Fri 11-06 noon | S3.1–3.3 |
| 4 | **Read the saved-records skeleton**: `docs/max/skeletons/saved-records.md`, sections b and f, decisions 4 and 20 first. | Fri 11-06 noon | S7.1 + 7.3 |
| 5 | **Skim ledger rows 9–16 and 18–35.** Later units build on them, so a veto costs more the longer it waits. | Fri 11-06 noon | nothing yet |
| 6 | **Say when to restart the merge windows, and at what times.** They are stopped. Until then `max` stays at Wave 0, and Wave 1 waits on the staging branch `merge-1`. | when you are ready | `max` |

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

## Wave 1 · The leaves

Each unit lands on the staging branch `merge-1` once its checker passes it. `merge-1` moves into `max` at the next
merge window.

| Unit | Slug | What | Card | State |
|---|---|---|---|---|
| D3-0 | `d3-0` | shared component pieces | `docs/max/cards/d3-0.md` | on `merge-1` |
| D3a | `d3a` | answer components | `docs/max/cards/d3a.md` | on `merge-1` |
| D3b | `d3b` | quiz components | `docs/max/cards/d3b.md` | a third fix round: one test that misses a break |
| D3c | `d3c` | Practice and Home components | `docs/max/cards/d3c.md` | a third fix round: two tests that miss a break |
| R3a | `r3a` | hamza seating | `docs/max/cards/r3a.md` | on `merge-1` |
| R3 | `r3` | mahmūz, on its engine | `docs/max/cards/r3.md` | on `merge-1` |
| R2 | `r2` | muḍāʿaf, on its engine | `docs/max/cards/r2.md` | on `merge-1` |
| R5 | `r5` | ajwaf, on its engine | `docs/max/cards/r5.md` | on `merge-1` |
| S4.1 | `s4-1` | the glossary and the English meanings | `docs/max/cards/s4-1.md` | on `merge-1` |
| S8a | `s8a` | the More tab: settings rows and About | `docs/max/cards/s8a.md` | on `merge-1` |
| Skeleton: pool | `skeleton-pool` | the types S3.1–3.3 fill | `docs/max/cards/skeleton-pool.md` | on `merge-1`, waiting on you |
| Skeleton: records | `skeleton-records` | the types S7.1 + 7.3 fill | `docs/max/cards/skeleton-records.md` | on `merge-1`, waiting on you |
| S2.2–2.3 | `s2-2-2-3` | Question, Answer and grading | — | waits on you |

Gates on `merge-1` (2026-11-05): SarfCore 361 tests, SarfQuiz 176, the app 302, JS smoke 502 / 502, the corpus up to
date. Sālim, mahmūz, muḍāʿaf and ajwaf now come from their engines; mithāl and nāqiṣ still come from the corpus.

## Waves 2–5

| Unit | Wave | What |
|---|---|---|
| S3.1 · S3.2 · S3.3 | 2 | the pool, the parse axes, relevance |
| S4.8 | 2 | tips |
| S5.1 | 2 | the Practice draft |
| S7.1 + 7.3 | 2 | saved records, stats |
| S4.11 | 2 | prompt-card sections |
| R4 · R6 | 2 | mithāl, nāqiṣ |
| S4.2 · S4.3 · S4.4 · S4.5 | 3 | the four question builders |
| S5.2–5.3 · S5.4–5.5 | 3 | live recount, the Practice model, its sections |
| S4.6–4.7 · S4.9 · S4.10 | 3 | dispatch and the quiz run, drills, the Quiz model |
| S7.2 · S6.1 | 3 | the history service, the Results model |
| S4.12–4.13 · S6.2–6.3 · S5.6 · S7.4–7.5 · S8b | 4 | the screens |
| Fixes · R7-JS · R7-Swift · the doc pass | 5 | play it, fix it; lafīf if there is time and you type the charts |

## Skeletons

| Skeleton | Read it by | Units that wait on it | State |
|---|---|---|---|
| Question and Answer | before S2.2–2.3 starts | S2.2–2.3 | **written, waiting on you** |
| Pool, axes and rules | end of Wave 1 | S3.1–3.3 | **written and checked, waiting on you** |
| Saved records | end of Wave 1 | S7.1 + 7.3 | **written and checked, waiting on you** |
| Question-builder shape | end of Wave 2 | S4.2–4.5 | — |
| Quiz run | end of Wave 2 | S4.6–4.7 | — |
| Live recount | end of Wave 2 | S5.2–5.3 | — |
| Quiz cover | end of Wave 3 | S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5 | — |

## Walkthroughs

| Wave | When | State |
|---|---|---|
| 1 | when Wave 1 has merged | — |
| 2–5 | at the end of each wave | — |
