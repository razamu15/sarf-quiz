# AI Explain model comparison

Tries cheap language models on the planned **AI Explain** feature before it is built. It makes 20 test cases from the web prototype's own engine (a word, the right answer, a realistic wrong answer, and every fact the engine knows), asks each model to write the three-part explanation (**Breakdown**, **How to tell**, **Watch out**), and writes one HTML page to read the answers side by side. Node 18 or newer, no install step.

## Five steps

1. **Create an OpenRouter account and key.** Sign up at https://openrouter.ai, add a few dollars of credit, and create an API key under Keys.
2. **Put the key in `.env`.** Copy `.env.example` to `.env` (in this folder) and replace the placeholder. `.env` is ignored by git. (Or set the `OPENROUTER_API_KEY` environment variable.) The key is only ever sent to OpenRouter; it is never printed or saved in a report.
3. **See current models:** `node run.mjs --list-models deepseek` (any word works as the filter, or none for all). It prints each id, context length and price per million tokens.
4. **Edit `models.json`.** An array of `{ "id": "...", "note": "..." }`. Ids must match `--list-models` exactly. Optional per-model fields: `maxTokens` (default 700) and `body` (extra request settings; the seeded reasoning models use `{"reasoning":{"enabled":false}}`, remove it if OpenRouter rejects it for a model).
5. **Run it:** `node run.mjs`, then open the newest `out/report-<timestamp>.html` in a browser. The raw data is beside it in `out/results-<timestamp>.json`.

Run from this folder or from the repo root (`node tools/explain-eval/run.mjs`). Check the whole pipeline without a key using `node run.mjs --dry-run`: it prints the first two prompts and writes a report with placeholder cells.

Options: `--cases N` (first N cases), `--models a/b,c/d` (only these ids, even ones not in `models.json`), `--concurrency N` (default 4), `--out-dir DIR`.

## What it costs

Each request is about 1,000 to 1,300 tokens in (the prompt is mostly vowelled Arabic) and 300 to 500 tokens out. At the seeded prices that is up to about **a tenth of a cent per explanation for the cheap models**, and about 1.5 to 2 cents for the frontier model. A full run (20 cases x 7 models, 140 answers) is **well under one dollar**, most of it the frontier model; add `--models` to leave it out. The report records the real cost of every answer from the token counts OpenRouter returns, and says "missing" (never 0) if a price or count is absent.

## Changing the prompt

Edit **`prompt.mjs`**: `SYSTEM_PROMPT` is the instructions every model gets, and `caseMessage()` lays out the facts for each case. Re-run and compare the new report with the old one. The sanity hints in the report (does the answer contain the exact right word, does it contain Arabic words outside the supplied facts) are rough heuristics for skimming, not verdicts; read the Arabic yourself.

## The cases

`case-specs.mjs` lists which cells to test (root, form, tense, voice, mood, pronoun, and the wrong pick). `cases.mjs` and `case-facts.mjs` resolve each one through the prototype's engine, lexicon, glossary and quiz code, so every word and fact is produced by the engine and none is typed by hand. A fact the engine cannot supply for a case is left out of it.

## Tests

`cd tools/explain-eval && node --test` (no network, no key). They cover case building, the prompt, cost arithmetic, HTML escaping, retry and timeout handling, and the dry run.
