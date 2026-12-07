You are merging two agents' work on the Awzan iOS app's Practice tab and wiring the two halves together. **Start only when both of these branches exist and each has its finished commit:** `u/pr-page` (the Practice page: floating Start, the line under the title, the sub-headings) and `u/pr-asks` (the "This setup asks" block and the value each not-asked kind always takes). If either branch is missing or has no commit past `main`, stop and say so.

## Set up

The repo is `/Users/saad/Desktop/sarf-quiz-app`. Work only in a new worktree:

```bash
cd /Users/saad/Desktop/sarf-quiz-app
git worktree add .claude/worktrees/u-pr-merge -b u/pr-merge main
cd .claude/worktrees/u-pr-merge
git merge --no-ff --no-edit u/pr-page
git merge --no-ff --no-edit u/pr-asks
git reset --soft main
```

- The two merges happen on `u/pr-merge` only. `reset --soft` then moves that branch back to `main` and keeps the merged result, so both agents' changes end up staged and uncommitted against `main`, which is how the owner reviews a merge. `git diff --cached main --stat` should list both agents' files.
- The two agents were given files that don't overlap, so there should be **no conflicts**. If there is one, stop and report which files and hunks. Don't resolve a conflict by guessing.
- Never edit the main folder, never switch its branch, never push, and **don't commit**. The owner commits after reviewing.

Read `CLAUDE.md` and `~/.claude/CLAUDE.md` first: naming, `Used by:` doc lines, no invented defaults, files under ~400 lines. Read both agents' commit messages and the diffs: `git show --stat u/pr-page`, `git show --stat u/pr-asks`.

## What was decided (the owner's calls, from a reviewed mockup)

The mockups are in `/Users/saad/Desktop/sarf-quiz-app/.lavish/practice-feedback/practice-feedback.html` (section 1 option A, section 3, section 5, and section R2 version M1).

1. **Floating Start (option A).** The opaque setup bar is gone. The length capsule (`5 | 15 | ∞`) and a gold **Start** capsule float above the tab bar. Start no longer carries the count.
2. **"This setup asks" sits below the three cards (M1 · chips).**
   - The header holds the count.
   - The Asked row lists each live kind with a ✓.
   - The Not asked row lists each retired kind with the value it always takes, e.g. `Iʿrāb · always marfūʿ`.
   - It shows only while More's "Show what a setup asks" is on. With it off, **no count shows anywhere** on Practice; the owner accepted that.
3. **Sub-headings in the open cards** are 17 pt semibold ink, each with one sentence under it:
   - Verb type: "Select verb types you want to include."
   - Form: "Select which forms you want to include."
   - Tense: "Select the tenses you want to practice."
   - Iʿrāb: "Select which endings of the muḍāriʿ you want to include."
   - Voice: "Select which voices you want."
   - What kind of question: "Choose one kind of question for the quiz."
4. **"Hamzated and lafīf verbs arrive in a later version." is removed.**
5. **A line under the Practice title:** "Build a quiz on exactly the ṣarf you want to practise."
6. **Closed cards still hide their helper line while another card is open.** The owner considered changing this and kept today's behaviour.

## The wiring (your code change)

1. In `ios/Awzan/Features/Practice/PracticeScreen.swift`, replace the comment that starts `// WIRING: the "This setup asks" block` with the block, shown only while the setting is on:
   ```swift
   if showsWhatASetupAsks() {
       PracticeSetupAsksSection(model: model)
   }
   ```
   It goes directly after the last card, inside the scrolling `VStack`. Update `PracticeScreen`'s doc comment (its sketch and `Used by:`), and `PracticeSetupAsksSection`'s `Used by:`, to say where it's drawn.
2. Make sure the page's bottom inset still lets the block scroll clear of the floating Start row. Check with the `PracticeScreen` previews (add one with the setting on) and a screenshot.
3. **Dead code left by the parallel split.** Each agent had to keep things the other might use, and the asks agent had to keep the old `Relevance.retired` path whole. Now delete what nothing calls:
   - leftover `PracticeWording` entries: `setupBarHeading`, `notAsked`, `setupBarDisclosure`, `widenTheSelection` if unused, and any other;
   - `SetupBar*` / `RetiredQuestionKind` files, if the page agent didn't already;
   - their tests.
   Use `grep` to prove each one has no caller before deleting it. Keep `Relevance.retired` and `RetirementReason`: the quiz bar and Stats still read them.
4. If either agent's report lists a "named future fix", or a "built on, not confirmed" choice that touches the other's half, note it. Don't fix anything off-scope.

## Checks (this is the end of a feature, so run everything once)

- SarfQuiz: `cd ios/Packages/SarfQuiz && swift test`. Every test must pass, the parity tests included.
- App: `ios/tools/agent-app-test.sh /Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-merge`, the whole suite once.
- Screens:
  - `ios/tools/agent-screen-shot.sh /Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-pr-merge /Users/saad/Desktop/sarf-quiz-app/.lavish/practice-feedback/after/practice-light.png light practice`, and the same with `dark` into `practice-dark.png`.
  - The tool opens the tab as on first launch (setting off, all cards closed). For the block, the open cards and the empty-setup line, render the SwiftUI previews to PNG with `ios/tools/agent-gallery-shot.sh` if it covers them. Otherwise say which states you couldn't capture.
  - Known limit: the agents' simulator may draw Night as light. Say so in your report if it does.

## Docs (only you touch these, so the two agents never collided on them)

- `product-spec/screens/03-practice.md`. Rewrite what changed:
  - the pinned setup bar becomes the floating row;
  - the count leaves Start;
  - the "This setup asks" panel becomes the block below the cards;
  - the sub-headings and sentences;
  - the removed hamzated / lafīf line;
  - the line under the title.
  Mark each new decision with its ledger number, in the file's existing style (🔒 **D…**). Remove anything the change makes false: the setup bar's two layouts, the count on Start, "the bar docks directly above the tab bar".
- `docs/max/LEDGER.md`:
  - Check the last number used; it should be D100. Then add one row per owner decision above, dated 2026-12-05.
  - Add one "Built on, not yet confirmed by you" row that gathers both agents' unconfirmed choices (e.g. the "widen the selection" line by Start, the scoped `muḍāriʿ always marfūʿ` wording, the no-value chip wording, type sizes).
  - Follow the existing rows' style.
- `docs/WORK_LOG.md`. Add a new entry at the top, `## 2026-12-05 — Practice: floating Start, the setup-asks block, clearer cards`, as a few high-level bullets, like the entries below it:
  - what changed;
  - that it was reviewed in Lavish (`.lavish/practice-feedback/`);
  - that it was built by two agents in worktrees and merged in `.claude/worktrees/u-pr-merge`, uncommitted;
  - the test counts;
  - what wasn't seen.

## Report

Keep it short:
- Where the merge is, and that it's uncommitted.
- Conflicts: there should be none.
- The wiring diff, in one or two lines.
- What you deleted as dead, with the grep proof in a sentence.
- Test counts: SarfQuiz and app.
- The screenshot paths, and which states you couldn't capture.
- The new ledger rows, by number and title.
- Every "built on, not confirmed" item, gathered in one list for the owner to sign off.
