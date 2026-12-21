# Unit `practice`: only what is covered, and one closed line

Worktree `/Users/saad/Desktop/sarf-quiz-app/.claude/worktrees/u-nsf-practice`, branch `u/nsf-practice`.
Read `docs/max/NSF_BRIEF.md` first, then look at `docs/max/nsf/mocks/y4400.png` and `y5500.png`. The model and the
design-system parts are already in your worktree; the addendum at the foot of this brief gives their exact
signatures. `PracticeModel` already makes its plans with `draft.plan(playableTypes:covered:)`.

## The rule

With no coverage (`nil`), or a coverage that covers everything, Practice is exactly as it is today. Otherwise each
card holds only the choices that are covered, and ends with one closed line naming what is not.

| Card | Shows | Closed line |
|---|---|---|
| What kind of question | every quiz type; Derived nouns only when `derivedNouns` is covered | none |
| Which verbs | on common verbs: one pill, Common verbs, with three of them, and no chips. Otherwise a chip per covered group that is playable, and a chip per covered form | "Not covered yet · more verbs, 8 forms ›" · "Not covered yet · 3 kinds of verb, 8 forms ›" |
| Which charts | Tense, Iʿrāb and Voice chips for the covered values | "Not covered yet · 6 tables ›" · "Not covered yet · the command, the passive, derived nouns ›" |

- **A row with one covered value is not drawn**; there is nothing to choose. The plan still holds that value.
- **One chart table covered:** the charts card shows that table as a `TopicCard` (its name, its first three words)
  in place of the three rows.
- **The closed line's words** are a function in the wording file: name the missing things when three or fewer names
  say it (both passives missing read "the passive"), otherwise count them. Nothing missing on a card, no line.
- **The line opens the sheet**: `NotCoveredYetSheet` on `.verbs` or `.tables`, its `seeWholeList` wired to
  `openCoverageList`. The sheet's inside is another unit's; you present it.
- **The draft follows the coverage.** At first open and whenever the coverage changes (the sheet's Add, the list's
  Done), call `draft.follow(_:after:)` through one model intent and recount, so a topic just added is ticked and
  asked straight away, and a hidden row can never leave the plan empty.
- The cards' closed answers (`PracticeCardAnswers`), the "what this setup asks" pop-up and the empty-setup rows
  read the same narrowed draft, so none names something that is not covered.
- The Practice tour points at the three cards and the row; check each step still lands with a beginner's shorter
  cards.
- Practice never builds a plan: every change goes through the model, which makes the one `plan` call.

Decide what is drawn in functions that take the draft and the coverage and return plain values, as the sections'
`chips(…)` and `scope(of:)` do today, so the tests read them without a view.

## Tests and proof

For the beginner and intermediate starting points and for `nil`: which chips each card offers, each closed line's
words, the single-table card, the plan Start would play, and the draft after a table, a kind of verb and a form
are added. Update the tests whose expectations move. Screenshots: Practice for the beginner (cards closed, then
verbs and charts open), the intermediate (charts open), advanced and `nil` unchanged, light and dark, and the
beginner at the largest text size.

## Done when

A beginner's Practice shows two short cards with a closed line each, the line opens the sheet, adding a table shows
it ticked on return, an advanced student's Practice is pixel-for-pixel today's, and your suites pass.
