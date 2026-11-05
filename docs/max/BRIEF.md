# The common brief

Every writer and checker gets this page, plus its own unit's brief. It says how to work in this sprint. What to build
is in the unit's brief.

## Where you work

- **Your worktree** is the absolute path in your unit's brief. Work only there. Use absolute paths, and `git -C
  <worktree>` for git. Never `cd` into another worktree or the main checkout.
- **Your branch** is `u/<unit>`. It was cut from the tip of `max` (or from the unit you wait for). Commit to it, in
  reading order, one idea per commit. Stage files by name.
- **Your files** are the ones your brief lists, plus new files in your own folder. A change to any other file goes in
  one separate commit titled `wiring: <unit>`. Shared files are listed in `MAX_UTILISATION_PLAN.md`, Appendix A.

## How you check your work

| What | Command |
|---|---|
| SarfCore tests | `swift test --package-path <worktree>/ios/Packages/SarfCore` |
| SarfQuiz tests | `swift test --package-path <worktree>/ios/Packages/SarfQuiz` |
| App tests | `<worktree>/ios/tools/agent-app-test.sh <worktree>` — waits its turn for the agents' simulator |
| JS smoke | `node <worktree>/web-prototype/test/smoke.mjs` — must stay 502 / 502 |
| Corpus up to date | `node <worktree>/web-prototype/tools/export-content.mjs --check` — run from `<worktree>/web-prototype` |

- The agents' simulator is **Awzan Agents** (`0BEF86C1-E8E7-444C-85EF-6E11E0066962`). The test script uses it. Never
  use the booted iPhone 17 Pro, and never start the web preview.
- Parity dumps and scratch files go in your own scratch folder, never in the repo or `/tmp`.

## What you hand back

1. **Commits** on your branch: the unit's code and tests, then any `wiring:` commit last.
2. **A card** at `<worktree>/docs/max/cards/<unit>.md`, from `docs/max/cards/TEMPLATE.md`. Leave *Checker found*
   empty; the checker writes it.
3. **Your choices** go on the card under *Choices to veto*, never into `LEDGER.md` — I copy them there.

## The rules

- `docs/max/CHECKLIST.md`, all of it.
- Every **Decided** row in `docs/max/LEDGER.md`. These are the owner's decisions; follow them.
- A **skeleton** is fixed. If you need to change one, stop that part, finish the rest, and say so at the top of your
  card under **Needs the owner**.

## For the checker

- You did not write this unit. Read the diff (`git -C <worktree> diff <base>..u/<unit>`) and the card.
- **Gate 2:** make at least ten deliberate breaks to the unit's code (a wrong row, a swapped case, a dropped
  condition), one at a time. Run the tests after each and put the code back. List each break and the test that caught
  it. A break nothing catches is a missing test: say so.
- **Gate 6:** check the diff against `CHECKLIST.md` item by item, against the spec, and against the JS for a literal
  port. Check the card matches the diff. Check no file outside the brief's list changed, except in the `wiring:` commit.
- Write the card's *Checker found* section yourself. Fix nothing in the code; report it.
