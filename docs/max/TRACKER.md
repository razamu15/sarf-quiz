# Tracker

Every unit and where it stands. I update it at each merge. The plan is `docs/MAX_UTILISATION_PLAN.md`.

## Waiting on you

| # | What | Holds up |
|---|---|---|
| 1 | **Read the Question and Answer skeleton**: `docs/max/skeletons/question-and-answer.md`. Start with section b (the picture) and section f (the decisions). Sections a and d are the proof that each field is needed. | S2.2–2.3 |
| 2 | **Read ledger rows 1–5, 7 and 9–16.** Wave 1 builds on rows 9–16 from tonight, so a veto of one of those costs a rename. | nothing yet |
| 3 | **Pick the two daily merge times.** Until you do, merges run at about 12:30 and 6:30. | nothing |
| 4 | **The R2 calibration read**, when R2's card lands: its grammar file and the start of its conjugator, about 45 minutes. | R4, R6 |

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

| Unit | Slug | What | Waits for | State |
|---|---|---|---|---|
| D3-0 | `d3-0` | shared component pieces | — | starting |
| D3a | `d3a` | answer components | D3-0 | waits |
| D3b | `d3b` | quiz components | D3-0 | waits |
| D3c | `d3c` | Practice and Home components | D3-0, D3a | waits |
| R3a | `r3a` | hamza seating | — | starting |
| R3 | `r3` | mahmūz | R3a | waits |
| R2 | `r2` | muḍāʿaf | — | starting |
| R5 | `r5` | ajwaf | — | starting |
| S2.2–2.3 | `s2-2-2-3` | Question, Answer and grading | your skeleton read | waits on you |
| S4.1 | `s4-1` | the glossary and the English meanings | — | starting |
| S8a | `s8a` | the More tab: settings rows and About | — | starting |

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
| Pool, axes and rules | end of Wave 1 | S3.1–3.3 | I write it during Wave 1 |
| Saved records | end of Wave 1 | S7.1 + 7.3 | I write it during Wave 1 |
| Question-builder shape | end of Wave 2 | S4.2–4.5 | — |
| Quiz run | end of Wave 2 | S4.6–4.7 | — |
| Live recount | end of Wave 2 | S5.2–5.3 | — |
| Quiz cover | end of Wave 3 | S4.12–4.13, S5.6, S6.2–6.3, S7.4–7.5 | — |

## Walkthroughs

| Wave | When | State |
|---|---|---|
| 1 | when Wave 1 has merged | — |
| 2–5 | at the end of each wave | — |
