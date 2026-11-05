# Work log

One entry per working session, newest first. High level only: what was done, and where it is. The detail lives in
the commits, the cards and the plans.

Before 2026-11-04 there is no log. `git log --oneline` is the record up to S0.8 (`7736838`).

---

## 2026-11-04

- **Wrote [MAX_UTILISATION_PLAN.md](MAX_UTILISATION_PLAN.md)**: a two-week sprint in which parallel agents build the rest of
  the iOS app, with skeletons, cards, walkthroughs, a ledger and a map to keep you on top of the code. Waiting for your
  go-ahead and three decisions.
- **Measured the remaining work** with four read-only agents: true dependencies of every unit left (S2.2–S8.3, R2–R7),
  the files they would collide on, the missing design components, and the build and test mechanics. Findings are in
  the plan's *What measuring found*.
- **Had the plan reviewed** by three independent agents (plain language, parallel safety, whether you can keep up), and
  rewrote it from what they found: deliberate-break testing, a reading budget, a path for your own changes, and wiring
  commits that let agents test.
- **Nothing in the app changed.** S2.1 is still uncommitted in `.claude/worktrees/s2-1-wordspec-quizplan`.
