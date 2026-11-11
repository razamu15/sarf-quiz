# The common brief

Every writer and checker gets this page, plus its own unit's brief. This page says how to work in the sprint. The
unit brief says what to build.

**Your unit brief wins** over every other doc, including the "Builds on" column of `IOS_PORT_PLAN.md`, which is wrong
in places. Read the docs your brief names, and no others.

## Names

- A unit's **slug** is its name in lower case, with every run of dots, spaces, plus signs and dashes turned into one
  hyphen. S7.1 + 7.3 → `s7-1-7-3`. S2.2–2.3 → `s2-2-2-3`. D3-0 → `d3-0`. R3a → `r3a`.
- **Branch** `u/<slug>`. **Worktree** `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-<slug>`. **Card**
  `docs/max/cards/<slug>.md`.
- Your unit brief names your **base**: the commit your branch was cut from. Every diff of the unit is
  `<base>..u/<slug>`.

## Where you work

- Only in your worktree. Use absolute paths, and `git -C <worktree>` for git. Never `cd` into another worktree or the
  main checkout. Never `git stash`.
- Your **scratch folder** is `$TMPDIR/sprint-<slug>/`: parity dumps, screenshots, logs. Nothing scratch goes in the repo.
- Commit to your branch in reading order, one idea per commit, files staged by name. Every commit message ends with
  a blank line and `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **Your files** are the ones your brief lists, plus new files in the folders it names. A change to a **shared file**
  (`MAX_UTILISATION_PLAN.md`, Appendix A) goes in one separate commit titled `wiring: <slug>`. Leave every other file
  alone. If you need a change to one, say so on your card under *Needs the owner*.

## How you check your work

| What | Command |
|---|---|
| SarfCore tests | `swift test --package-path <worktree>/ios/Packages/SarfCore` |
| SarfQuiz tests | `swift test --package-path <worktree>/ios/Packages/SarfQuiz` |
| App tests | `<worktree>/ios/tools/agent-app-test.sh <worktree>`. **Run it in the background** and wait for it: it waits its turn for the agents' simulator, up to 25 minutes. A cold build and test takes about 80 s. |
| A chart audit | `AWZAN_WRITE_AUDIT=1 swift test --package-path <worktree>/ios/Packages/SarfCore --filter ChartAuditTests` |
| A gallery screenshot | `<worktree>/ios/tools/agent-gallery-shot.sh <worktree> <out.png> [light\|dark] [page]`, in the background like the app tests |
| JS smoke | `node <worktree>/web-prototype/test/smoke.mjs`: 0 failed (566 today) |
| Corpus up to date | `node <worktree>/web-prototype/tools/export-content.mjs --check`: "up to date" |
| Parity snapshot | the recipe in `docs/ARCHITECTURE.md` §10, with the script and both dumps in your scratch folder |

- The agents' simulator is **Awzan Agents** (`0BEF86C1-E8E7-444C-85EF-6E11E0066962`). The scripts use it. Any other
  simulator call you make names it by that UDID. Never use the booted iPhone 17 Pro, and never start the web preview.
- Never run `ios/tools/map.mjs`. `docs/max/MAP.md` is rebuilt when your unit merges.

## What you hand back

1. **Commits**: the code and its tests in reading order, then the `wiring:` commit if there is one, then the card.
2. **A card** from `docs/max/cards/TEMPLATE.md`. Fill every heading except *Checker found*. Use the block for your
   kind of unit.
3. **Your choices** go on the card under *Choices to veto*, never into `LEDGER.md`. I copy them across when I merge.

## The rules

- `docs/max/CHECKLIST.md`, all of it. Where `CLAUDE.md` and the checklist differ, the checklist wins.
- Every **Decided** row in `docs/max/LEDGER.md`. These are the owner's decisions.
- A **skeleton** is fixed. If you need to change one, stop that part, finish the rest, and say so under *Needs the owner*.

## For the checker

- You did not write this unit. Read the unit brief, the card, the commits (`git -C <worktree> log --oneline
  <base>..u/<slug>`) and the diff.
- **You work in the writer's worktree.** Note `git -C <worktree> status --short` before your first break. Put each
  break back exactly. At the end the status must match what you noted. Never stash, never commit a break.
- **Gate 2:** at least ten deliberate breaks where the unit has logic, tables or stored names: a wrong row, a swapped
  case, a dropped condition, a renamed stored key. One at a time: run the tests, then put it back. List each break and
  the test that caught it. A break nothing catches is a missing test: say so.
- **Gate 6:** run `ios/tools/unit-files.sh <worktree> <base>`. It lists every file the unit changed, outside and inside
  its `wiring:` commit. Compare that with the brief's list. Then check the diff against `CHECKLIST.md` item by item,
  against the spec, and against the JS for a literal port, and check that the card matches the diff.
- Re-run the gates yourself. Never trust the card's numbers.
- Write *Checker found* yourself, then commit only the card, titled `checker: <slug>`. Fix nothing in the code.
- On a second pass, give each earlier finding a final state (fixed, answered, or open) and commit the card as
  `checker: <slug> (final)`.
- A unit gets at most three fix rounds (ledger D4). After the third, a break still uncaught is named under *Not
  checked* on the card, with the reason, and the unit merges. It does not get a fourth round.
