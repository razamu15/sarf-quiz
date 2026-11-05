# prep-sprint · the sprint's own working files and tools

*Written by me (the orchestrator) on `max`, commits `ea31643` to the Wave 0 merge · kind: Prep · checked by a checker
agent that read every file and ran the scripts on a copy of the repo*

## What it is

The files every agent works from, the record you read, and the tools that let many agents build and test at once
without touching each other or your simulator.

## Picture

```
 docs/MAX_UTILISATION_PLAN.md ─ the plan
 docs/max/
   BRIEF.md ──────── how every writer and checker works (names, worktrees, commands, hand-back)
   CHECKLIST.md ──── the 31 rules every diff is checked against
   cards/TEMPLATE.md the card every unit fills
   TRACKER.md ────── where everything stands, "Waiting on you" first
   LEDGER.md ─────── your decisions (D1–D3), and the choices agents made
   MAP.md ─────────── every Swift file, one line each   ◀── ios/tools/map.mjs
 ios/tools/
   agent-simulator.sh  the agents' simulator and its lock   ◀── sourced by the two below
   agent-app-test.sh   one worktree's app tests, one run at a time
   agent-gallery-shot.sh (prep-design) a gallery screenshot, under the same lock
   unit-files.sh       every file a unit changed, own commits vs wiring commits
```

## Files

| file | owns |
|---|---|
| `docs/max/BRIEF.md` | slugs, worktrees, scratch folders, the commands, what a unit hands back, the checker's job |
| `docs/max/CHECKLIST.md` | the rules, from `CLAUDE.md` and your reviews; it wins where they differ |
| `docs/max/cards/TEMPLATE.md` | the card's headings, with a block per kind of unit |
| `docs/max/TRACKER.md`, `LEDGER.md` | the record |
| `ios/tools/map.mjs` | `docs/max/MAP.md`, from each Swift file's opening comment; marks files over 400 lines |
| `ios/tools/agent-simulator.sh` | the simulator's UDID, the lock's fixed path, how long a run waits |
| `ios/tools/agent-app-test.sh` | waits for the lock, checks the token files, boots the simulator, runs `xcodebuild test` |
| `ios/tools/unit-files.sh` | the scope check's file list |
| `.gitignore` | ignores `.claude/worktrees/` |

## Choices to veto

| the choice | instead it could | built on? | where |
|---|---|---|---|
| One simulator for every agent's app tests, behind a lock | one simulator per agent: faster, but eight cold boots and eight installs | yes — every unit | `agent-simulator.sh` |
| Builds go to Xcode's usual DerivedData, one folder per worktree | a folder inside each worktree, which hung (see Proof) | yes — every unit | `agent-app-test.sh` |
| The lock is held for the build as well as the test | build outside the lock, test inside: faster under load, but the gallery script's tests would need rewriting | no | `agent-app-test.sh` |
| A choice nothing builds on stays on its card; the ledger gets a count | every choice copied into the ledger | no | `LEDGER.md` |
| The checklist wins where `CLAUDE.md` differs (the web preview, comment density) | `CLAUDE.md` wins | yes — every unit | `CHECKLIST.md` |

## Proof

- **The test runner hung twice**, about 9 minutes each, with "The test runner hung before establishing connection".
  First, the new simulator had never booted. Second, `sample` on the stuck app showed it blocked in `open()` on a
  library under `~/Desktop`: simulator processes can't read the Desktop folder without a macOS permission prompt. The
  scripts now boot the simulator first and build outside `~/Desktop`. Agents' hung runs were killed and retried.
- **After the fix**, a cold build and test took 78 s (prep-engines' worktree), and `max`'s full run took 29 s.
- **The merged `max`:** SarfCore 250 tests, SarfQuiz 86, the app 110 (run as `bash agent-app-test.sh` from `/tmp`,
  which the first version could not do), JS smoke 502 / 502, `export-content.mjs --check` up to date.
- `map.mjs` maps 139 files; none lacks an opening comment and none is over 400 lines.
- `unit-files.sh` run on prep-design split its files correctly: 26 by its own commits, 2 by its wiring commit.

**Not checked:** `agent-gallery-shot.test.sh` after its lock moved to the shared settings file. The change is two lines,
both read by eye; the next component unit runs the script for real.

## Checker found

A checker read every file and ran the scripts on a copy. It found four high issues and twenty-odd smaller ones, and I
fixed these: unit slugs and the diff base were undefined; `BRIEF.md` let a `wiring:` commit touch any file; the lock
had no timeout, a path that depended on `TMPDIR`, and broke when the script was run through `bash`; the template had
no *Needs the owner* heading and gave the deliberate breaks to the writer; there was no scope script; the map counted
one line too many and could not run from a path with a space; the checklist clashed with how engines are keyed and
with tests that cite the JS; the ledger stated merge times you had not picked; and the plan, tracker and work log
were stale.

Left open: `.gitignore` still names `ios/DerivedData/` (harmless); one DerivedData folder piles up per worktree, which
I clear when a worktree is removed.

## Leaves for later

- The merge-window jobs expire on 2026-11-11; renew them then.
- `IOS_PORT_PLAN.md` says the parse card reads `MOOD_DISTINCT_SLOTS`; it doesn't (found by prep-engines). For the doc pass.
