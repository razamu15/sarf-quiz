# Unit `finish`: join, test, fix

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-finish`, branch `u/nsf-finish`, cut from `nsf`
with all eight units merged. Read `docs/max/NSF_BRIEF.md`, `docs/max/nsf/ADDENDUM.md`, then every card
`docs/max/cards/nsf-*.md` (their *Not checked* and *Needs the owner* sections are your list). You own every file
the eight units touched. Nothing here is new design: you make the pieces work together and prove it.

## 1. Every gate, once

SarfCore's whole suite, SarfQuiz's whole suite, the whole app suite (`agent-app-test.sh` with no filter),
`node web-prototype/test/smoke.mjs`, `export-content.mjs --check`, `export-app-lexicon.mjs --check`. Fix what
fails. A test that fails because behaviour deliberately changed is updated; say which on your card.

## 2. The flow, end to end, in the running app

No unit could tap through another unit's screen. Drive these with tests that press through the real `RootView`
(the units' cards say how they did it) and take a screenshot at each step:

- A fresh install (`AWZAN_COVERAGE=none`, `AWZAN_GUIDES=show`): Welcome → Start → the level question → Beginner →
  Continue → the list → Start → Home with the one-table card.
- Home's Start plays a quiz: the word is a common verb's past, and the card asks Gender, Person, Number.
- Practice as a beginner: the closed line → the sheet → Add the present → the sheet moves on → Done → Practice shows
  the present, ticked, and the count has changed.
- The sheet's "See the whole list": the sheet goes down, then the list comes up, once.
- Home's "Add ›" and "Covering everything ›"; More's "What you've covered" → untick something → Done → Home and
  Practice follow.
- Intermediate and advanced starting points: Home, Practice, one quiz each. Advanced and never-asked look the same.
- A relaunch keeps the coverage (a store on disk in a test, not the simulator's own).

## 3. Fixes already decided

- **Practice's first open.** The approved mock-up wins over the addendum: with a coverage that does not cover
  everything, Practice opens with everything covered ticked (an intermediate sees Sound and Doubled, and all three
  iʿrāb states, ticked). With everything covered, or no coverage, it opens on today's first-open choices. A topic
  added later is ticked. Put the rule in one place in `PlanDraft.follow` or its caller, with a comment saying why
  the two cases differ, and update the tests.
- **Back** from the list to the level question on a first launch, as it already exists when the question is
  reached from the list.
- **Two quick taps on Add** add one topic.
- **The closed line above Start**: on the beginner's Practice the last line must be fully readable above the
  floating row, not under its fade.
- **`Used by:` lines** the cards list as stale (`TopicCard`, `ExampleWordsRow`, `Coverage.coversEverything`, …).
- **The screenshot scripts' `dark` argument** gives light pictures. Find why and fix the script if the cause is in
  it; otherwise document the working launch in the script's header.

Leave alone, and list for the owner: the wording drafts, the largest-text mid-word break in the side-by-side
component, the table order, and every question the cards ask.

## 4. One review of the whole change

Read `git diff main..HEAD -- ios web-prototype` once against `CLAUDE.md` and `docs/max/CHECKLIST.md`: a `nil`
coverage never turned into a full one; no screen deciding what is covered or building a plan; data mirrored, not
walked; no file over 400 lines; comments with a `Used by:` line and no unit names, decision ids or mock-up
references. Fix what you find and list it on your card.

## 5. Hand back

`docs/max/walkthroughs/nsf.md`: the flow as the owner will see it, one screenshot per step for each of the three
students, in `docs/max/walkthroughs/nsf-shots/`. Your card `docs/max/cards/nsf-finish.md` with the gate counts,
what you fixed, what you could not, and one merged list of every open question from all nine cards.
